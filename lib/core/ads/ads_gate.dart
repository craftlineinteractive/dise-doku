import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ad_sdk.dart';
import 'ads_mode.dart';
import 'consent_service.dart';

/// Single source of truth for "may this ad type be requested?".
class AdsGate {
  const AdsGate({
    required this.mode,
    required this.consent,
    required this.sdkInitialized,
    required this.adsRemoved,
  });

  final AdsMode mode;
  final ConsentState consent;
  final bool sdkInitialized;
  final bool adsRemoved;

  /// Banner and interstitial ads: consent, init, mode and no "remove ads".
  bool get adsAllowed =>
      mode != AdsMode.fake &&
      consent.canRequestAds &&
      sdkInitialized &&
      !adsRemoved;

  /// Rewarded ads ignore `adsRemoved` (the player chooses to watch) but
  /// still need consent and SDK init.
  bool get rewardedAllowed =>
      mode != AdsMode.fake &&
      consent.canRequestAds &&
      sdkInitialized;
}

/// Runtime state filled by consent gathering and SDK init.
class AdsRuntimeState {
  const AdsRuntimeState({
    this.consent = const ConsentState.unknown(),
    this.sdkInitialized = false,
    this.bannerSize,
  });

  final ConsentState consent;
  final bool sdkInitialized;
  final AdSizeInfo? bannerSize;

  AdsRuntimeState copyWith({
    ConsentState? consent,
    bool? sdkInitialized,
    AdSizeInfo? bannerSize,
  }) => AdsRuntimeState(
    consent: consent ?? this.consent,
    sdkInitialized: sdkInitialized ?? this.sdkInitialized,
    bannerSize: bannerSize ?? this.bannerSize,
  );
}

class AdsRuntimeController extends Notifier<AdsRuntimeState> {
  @override
  AdsRuntimeState build() => const AdsRuntimeState();

  void setConsent(ConsentState consent) {
    state = state.copyWith(consent: consent);
  }

  void setSdkInitialized(bool value) {
    if (state.sdkInitialized == value) return;
    state = state.copyWith(sdkInitialized: value);
  }

  void setBannerSize(AdSizeInfo size) {
    if (state.bannerSize == size) return;
    state = state.copyWith(bannerSize: size);
  }
}

final NotifierProvider<AdsRuntimeController, AdsRuntimeState> adsRuntimeProvider =
    NotifierProvider<AdsRuntimeController, AdsRuntimeState>(
      AdsRuntimeController.new,
    );
