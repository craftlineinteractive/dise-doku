import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/profile/application/profile_controller.dart';
import '../audio/audio_providers.dart';
import '../time/clock_provider.dart';
import 'ad_sdk.dart';
import 'ads_config.dart';
import 'ads_gate.dart';
import 'ads_mode.dart';
import 'admob_rewarded_ad_service.dart';
import 'consent_service.dart';
import 'google_ad_sdk.dart';
import 'interstitial_ad_service.dart';
import 'rewarded_ad_service.dart';
import 'umps_consent_service.dart';

/// Is the rewarded loading overlay visible? Cancellable by the player.
class AdLoadingController extends ChangeNotifier {
  bool _visible = false;
  void Function()? _onCancel;

  bool get visible => _visible;

  void show({required void Function() onCancel}) {
    _visible = true;
    _onCancel = onCancel;
    notifyListeners();
  }

  void cancel() {
    final callback = _onCancel;
    _onCancel = null;
    _visible = false;
    notifyListeners();
    callback?.call();
  }

  void hide() {
    if (!_visible) return;
    _visible = false;
    _onCancel = null;
    notifyListeners();
  }
}

/// Mode from `--dart-define=ADS_MODE=...`; debug -> test, release -> live.
final Provider<AdsMode> adsModeProvider = Provider<AdsMode>((ref) {
  return AdsMode.fromDefine(
    const String.fromEnvironment('ADS_MODE'),
    release: kReleaseMode,
  );
});

/// Platform the app runs on; tests override this to check both platforms.
final Provider<AdPlatform> adPlatformProvider = Provider<AdPlatform>((ref) {
  return isIosPlatform ? AdPlatform.ios : AdPlatform.android;
});

final Provider<AdUnitIds> adUnitIdsProvider = Provider<AdUnitIds>((ref) {
  final mode = ref.watch(adsModeProvider);
  final platform = ref.watch(adPlatformProvider);
  final ids = AdsIds.resolve(mode: mode, platform: platform);
  for (final format in AdsIds.missingLiveIds(mode, ids)) {
    debugPrint(
      'Ads: live ${format.name} ad unit ID is missing; that ad type is unavailable.',
    );
  }
  return ids;
});

final Provider<AdRequestSettings> adRequestSettingsProvider =
    Provider<AdRequestSettings>((ref) {
      return AdRequestSettings(
        testDeviceIds: parseTestDevices(
          const String.fromEnvironment('ADMOB_TEST_DEVICES'),
        ),
      );
    });

final Provider<ConsentService> consentServiceProvider =
    Provider<ConsentService>((ref) {
      if (ref.watch(adsModeProvider) == AdsMode.fake) {
        return const DisabledConsentService();
      }
      final testDevices = ref.watch(adRequestSettingsProvider).testDeviceIds;
      return UmpConsentService(
        testDeviceIds: testDevices,
        onWarning: debugPrint,
      );
    });

/// The only SDK instance. Fake mode never constructs the Google SDK.
final Provider<AdSdk> adSdkProvider = Provider<AdSdk>((ref) {
  if (ref.watch(adsModeProvider) == AdsMode.fake) {
    return const UnavailableAdSdk();
  }
  return GoogleAdSdk();
});

/// Saved profile flag. Rewarded ads ignore it; banner and interstitial read it
/// through [AdsGate].
final Provider<bool> adsRemovedProvider = Provider<bool>(
  (ref) => ref.watch(profileProvider.select((profile) => profile.adsRemoved)),
);

final Provider<AdsGate> adsGateProvider = Provider<AdsGate>((ref) {
  final runtime = ref.watch(adsRuntimeProvider);
  return AdsGate(
    mode: ref.watch(adsModeProvider),
    consent: runtime.consent,
    sdkInitialized: runtime.sdkInitialized,
    adsRemoved: ref.watch(adsRemovedProvider),
  );
});

final Provider<AdLoadingController> adLoadingProvider =
    Provider<AdLoadingController>((ref) {
      final controller = AdLoadingController();
      ref.onDispose(controller.dispose);
      return controller;
    });

final Provider<RewardedAdService> rewardedAdServiceProvider =
    Provider<RewardedAdService>((ref) {
      final mode = ref.watch(adsModeProvider);
      final service = AdmobRewardedAdService(
        mode: mode,
        ids: ref.watch(adUnitIdsProvider),
        sdk: ref.watch(adSdkProvider),
        canShow: () => ref.read(adsGateProvider).rewardedAllowed,
        audio: ref.watch(audioServiceProvider),
        clock: ref.watch(clockProvider),
        loading: ref.watch(adLoadingProvider),
        onWarning: debugPrint,
      );
      ref.onDispose(service.dispose);
      return service;
    });

final Provider<InterstitialService> interstitialServiceProvider =
    Provider<InterstitialService>((ref) {
      final mode = ref.watch(adsModeProvider);
      if (mode == AdsMode.fake) return const NoopInterstitialService();
      final service = AdmobInterstitialService(
        mode: mode,
        ids: ref.watch(adUnitIdsProvider),
        sdk: ref.watch(adSdkProvider),
        canShow: () => ref.read(adsGateProvider).adsAllowed,
        audio: ref.watch(audioServiceProvider),
        clock: ref.watch(clockProvider),
        onWarning: debugPrint,
      );
      ref.onDispose(service.dispose);
      return service;
    });

/// Startup order: consent -> (iOS ATT) -> init -> config -> preload.
class AdsStartup {
  AdsStartup({
    required this.mode,
    required this.platform,
    required this.consent,
    required this.sdk,
    required this.settings,
    required this.onConsent,
    required this.onInitialized,
    required this.onBannerSize,
    required this.onPreload,
    this.requestTracking,
    this.onWarning,
    this.stepTimeout = AdsConfig.startupStepTimeout,
  });

  final AdsMode mode;
  final AdPlatform platform;
  final ConsentService consent;
  final AdSdk sdk;
  final AdRequestSettings settings;
  final void Function(ConsentState state) onConsent;
  final void Function(bool initialized) onInitialized;
  final void Function(AdSizeInfo size) onBannerSize;
  final Future<void> Function() onPreload;
  final Future<void> Function()? requestTracking;
  final void Function(String message)? onWarning;
  final Duration stepTimeout;

  bool _running = false;
  bool _failed = false;
  bool _retriedOnResume = false;
  int _lastWidth = 0;

  bool get failed => _failed;
  bool get running => _running;

  Future<void> start({required int widthDp}) async {
    _lastWidth = widthDp;
    if (mode == AdsMode.fake || _running) return;
    _running = true;
    try {
      ConsentState state;
      try {
        state = await consent.gather().timeout(stepTimeout);
      } on TimeoutException {
        state = const ConsentState.timeout();
      } catch (error) {
        state = ConsentState.error(error.toString());
      }
      onConsent(state);

      if (!state.canRequestAds) {
        _failed =
            state.status == ConsentStatus.error ||
            state.status == ConsentStatus.timeout;
        return;
      }

      if (platform == AdPlatform.ios && requestTracking != null) {
        try {
          await requestTracking!().timeout(stepTimeout);
        } catch (_) {}
      }

      try {
        await sdk.initialize().timeout(stepTimeout);
        await sdk.applyRequestSettings(settings).timeout(stepTimeout);
      } catch (error) {
        _failed = true;
        _warn('Ads init failed: $error');
        return;
      }
      onInitialized(true);

      try {
        final size = await sdk.adaptiveBannerSize(widthDp).timeout(
          stepTimeout,
        );
        if (size != null) onBannerSize(size);
      } catch (error) {
        _warn('Adaptive banner size failed: $error');
      }

      unawaited(onPreload());
      _failed = false;
    } finally {
      _running = false;
    }
  }

  /// Retries once after a failure or timeout on the next app resume.
  void handleLifecycle(bool foreground) {
    if (!foreground || !_failed || _retriedOnResume || _running) return;
    _retriedOnResume = true;
    unawaited(start(widthDp: _lastWidth));
  }

  void _warn(String message) {
    onWarning?.call(message);
    debugPrint(message);
  }
}

final Provider<AdsStartup> adsStartupProvider = Provider<AdsStartup>((ref) {
  final startup = AdsStartup(
    mode: ref.watch(adsModeProvider),
    platform: ref.watch(adPlatformProvider),
    consent: ref.watch(consentServiceProvider),
    sdk: ref.watch(adSdkProvider),
    settings: ref.watch(adRequestSettingsProvider),
    requestTracking: requestIosTrackingIfNeeded,
    onConsent: (state) => ref.read(adsRuntimeProvider.notifier).setConsent(state),
    onInitialized: (value) =>
        ref.read(adsRuntimeProvider.notifier).setSdkInitialized(value),
    onBannerSize: (size) =>
        ref.read(adsRuntimeProvider.notifier).setBannerSize(size),
    onPreload: () async {
      final rewarded = ref.read(rewardedAdServiceProvider);
      final interstitial = ref.read(interstitialServiceProvider);
      await Future.wait([rewarded.preload(), interstitial.preload()]);
    },
    onWarning: debugPrint,
  );
  return startup;
});
