import 'package:flutter/widgets.dart';

/// Logical size of the adaptive banner, in dp.
class AdSizeInfo {
  const AdSizeInfo({required this.width, required this.height});

  final int width;
  final int height;

  @override
  bool operator ==(Object other) =>
      other is AdSizeInfo && other.width == width && other.height == height;

  @override
  int get hashCode => Object.hash(width, height);
}

/// Targeting values applied before any ad request.
class AdRequestSettings {
  const AdRequestSettings({
    this.maxAdContentRating = 'G',
    this.ageRestrictedTreatment = 'unspecified',
    this.testDeviceIds = const [],
  });

  final String maxAdContentRating;

  /// `unspecified`, `child` or `teen`.
  final String ageRestrictedTreatment;
  final List<String> testDeviceIds;
}

/// One loaded or loading banner ad.
abstract interface class BannerAdHandle {
  /// The native ad view. Only call after [load] completed.
  Widget buildView();

  /// Completes when loaded; throws on a load error.
  Future<void> load();

  Future<void> dispose();
}

/// One loaded interstitial. Show once, then dispose.
abstract interface class InterstitialAdHandle {
  Future<void> show({
    required VoidCallback onDismissed,
    required VoidCallback onFailed,
  });

  Future<void> dispose();
}

/// One loaded rewarded ad. Show once, then dispose.
abstract interface class RewardedAdHandle {
  /// [onEarned] fires at most once, only in the SDK's earned-reward callback.
  Future<void> show({
    required VoidCallback onEarned,
    required VoidCallback onDismissed,
    required VoidCallback onFailed,
  });

  Future<void> dispose();
}

/// The plugin boundary. Everything above it can be faked in tests.
abstract interface class AdSdk {
  Future<void> initialize();
  Future<void> applyRequestSettings(AdRequestSettings settings);
  Future<AdSizeInfo?> adaptiveBannerSize(int widthDp);
  BannerAdHandle createBanner({required String adUnitId, required AdSizeInfo size});
  Future<InterstitialAdHandle?> loadInterstitial(String adUnitId);
  Future<RewardedAdHandle?> loadRewarded(String adUnitId);
}

/// No-op SDK for fake mode and tests.
class UnavailableAdSdk implements AdSdk {
  const UnavailableAdSdk();

  @override
  Future<void> initialize() async {}

  @override
  Future<void> applyRequestSettings(AdRequestSettings settings) async {}

  @override
  Future<AdSizeInfo?> adaptiveBannerSize(int widthDp) async => null;

  @override
  BannerAdHandle createBanner({
    required String adUnitId,
    required AdSizeInfo size,
  }) => _NoBanner();

  @override
  Future<InterstitialAdHandle?> loadInterstitial(String adUnitId) async => null;

  @override
  Future<RewardedAdHandle?> loadRewarded(String adUnitId) async => null;
}

class _NoBanner implements BannerAdHandle {
  @override
  Widget buildView() => const SizedBox.shrink();

  @override
  Future<void> load() async {
    throw StateError('ads unavailable');
  }

  @override
  Future<void> dispose() async {}
}
