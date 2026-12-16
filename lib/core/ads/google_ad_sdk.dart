import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_sdk.dart';

/// The only non-banner file that imports `google_mobile_ads`.
class GoogleAdSdk implements AdSdk {
  @override
  Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }

  @override
  Future<void> applyRequestSettings(AdRequestSettings settings) async {
    final treatment = switch (settings.ageRestrictedTreatment) {
      'child' => AgeRestrictedTreatment.child,
      'teen' => AgeRestrictedTreatment.teen,
      _ => AgeRestrictedTreatment.unspecified,
    };
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(
        maxAdContentRating: settings.maxAdContentRating,
        ageRestrictedTreatment: treatment,
        testDeviceIds: settings.testDeviceIds.isEmpty
            ? null
            : settings.testDeviceIds,
      ),
    );
  }

  @override
  Future<AdSizeInfo?> adaptiveBannerSize(int widthDp) async {
    // Current API in google_mobile_ads 9.3.0; the old
    // getCurrentOrientationAnchoredAdaptiveBannerAdSize is deprecated.
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(widthDp);
    if (size == null) return null;
    return AdSizeInfo(width: size.width, height: size.height);
  }

  @override
  BannerAdHandle createBanner({
    required String adUnitId,
    required AdSizeInfo size,
  }) {
    return _GoogleBannerHandle(
      adUnitId: adUnitId,
      size: AdSize(width: size.width, height: size.height),
    );
  }

  @override
  Future<InterstitialAdHandle?> loadInterstitial(String adUnitId) {
    final done = Completer<InterstitialAdHandle?>();
    InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          if (!done.isCompleted) done.complete(_GoogleInterstitialHandle(ad));
        },
        onAdFailedToLoad: (error) {
          if (!done.isCompleted) done.complete(null);
        },
      ),
    ).catchError((Object _) {
      if (!done.isCompleted) done.complete(null);
    });
    return done.future;
  }

  @override
  Future<RewardedAdHandle?> loadRewarded(String adUnitId) {
    final done = Completer<RewardedAdHandle?>();
    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          if (!done.isCompleted) done.complete(_GoogleRewardedHandle(ad));
        },
        onAdFailedToLoad: (error) {
          if (!done.isCompleted) done.complete(null);
        },
      ),
    ).catchError((Object _) {
      if (!done.isCompleted) done.complete(null);
    });
    return done.future;
  }
}

class _GoogleBannerHandle implements BannerAdHandle {
  _GoogleBannerHandle({required String adUnitId, required AdSize size}) {
    _ad = BannerAd(
      adUnitId: adUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (!_loaded.isCompleted) _loaded.complete();
        },
        onAdFailedToLoad: (_, error) {
          if (!_loaded.isCompleted) _loaded.completeError(error);
        },
      ),
    );
  }

  late final BannerAd _ad;
  final Completer<void> _loaded = Completer<void>();

  @override
  Widget buildView() => AdWidget(key: ObjectKey(_ad), ad: _ad);

  @override
  Future<void> load() async {
    await _ad.load();
    await _loaded.future;
  }

  @override
  Future<void> dispose() => _ad.dispose();
}

class _GoogleInterstitialHandle implements InterstitialAdHandle {
  _GoogleInterstitialHandle(this._ad);

  final InterstitialAd _ad;
  var _done = false;

  @override
  Future<void> show({
    required VoidCallback onDismissed,
    required VoidCallback onFailed,
  }) async {
    void finish(VoidCallback callback) {
      if (_done) return;
      _done = true;
      callback();
    }

    _ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdDismissedFullScreenContent: (ad) => finish(onDismissed),
      onAdFailedToShowFullScreenContent: (ad, _) => finish(onFailed),
    );
    try {
      await _ad.show();
    } catch (_) {
      finish(onFailed);
    }
  }

  @override
  Future<void> dispose() => _ad.dispose();
}

class _GoogleRewardedHandle implements RewardedAdHandle {
  _GoogleRewardedHandle(this._ad);

  final RewardedAd _ad;
  var _done = false;
  var _earned = false;

  @override
  Future<void> show({
    required VoidCallback onEarned,
    required VoidCallback onDismissed,
    required VoidCallback onFailed,
  }) async {
    void finish(VoidCallback callback) {
      if (_done) return;
      _done = true;
      callback();
    }

    _ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: (ad) => finish(onDismissed),
      onAdFailedToShowFullScreenContent: (ad, _) => finish(onFailed),
    );
    try {
      await _ad.show(
        onUserEarnedReward: (ad, reward) {
          if (_earned) return;
          _earned = true;
          onEarned();
        },
      );
    } catch (_) {
      finish(onFailed);
    }
  }

  @override
  Future<void> dispose() => _ad.dispose();
}
