import 'package:flutter/foundation.dart';

/// How the ad layer runs.
///
/// [fake] never touches the SDK (tests and the old debug behaviour).
/// [test] uses the real SDK with Google's sample IDs.
/// [live] uses real IDs from `--dart-define` and never falls back to samples.
enum AdsMode {
  fake,
  test,
  live;

  static AdsMode fromDefine(String raw, {required bool release}) {
    switch (raw.trim().toLowerCase()) {
      case 'fake':
        return AdsMode.fake;
      case 'test':
        return AdsMode.test;
      case 'live':
        return AdsMode.live;
      default:
        return release ? AdsMode.live : AdsMode.test;
    }
  }
}

enum AdPlatform { android, ios }

enum AdFormat { banner, interstitial, rewarded }

/// The resolved unit IDs for one platform. Null means unavailable.
class AdUnitIds {
  const AdUnitIds({this.banner, this.interstitial, this.rewarded});

  final String? banner;
  final String? interstitial;
  final String? rewarded;

  String? forFormat(AdFormat format) => switch (format) {
    AdFormat.banner => banner,
    AdFormat.interstitial => interstitial,
    AdFormat.rewarded => rewarded,
  };
}

/// Sample IDs come from the official AdMob test-ads docs (read December 2026).
/// Real IDs come only from `--dart-define`; they are never written in source.
abstract final class AdsIds {
  static const String androidSampleAppId =
      'ca-app-pub-3940256099942544~3347511713';
  static const String iosSampleAppId =
      'ca-app-pub-3940256099942544~1458002511';

  static const AdUnitIds androidSample = AdUnitIds(
    banner: 'ca-app-pub-3940256099942544/9214589741',
    interstitial: 'ca-app-pub-3940256099942544/1033173712',
    rewarded: 'ca-app-pub-3940256099942544/5224354917',
  );

  static const AdUnitIds iosSample = AdUnitIds(
    banner: 'ca-app-pub-3940256099942544/2435281174',
    interstitial: 'ca-app-pub-3940256099942544/4411468910',
    rewarded: 'ca-app-pub-3940256099942544/1712485313',
  );

  static const String _envAndroidBanner = String.fromEnvironment(
    'ADMOB_ANDROID_BANNER',
  );
  static const String _envAndroidInterstitial = String.fromEnvironment(
    'ADMOB_ANDROID_INTERSTITIAL',
  );
  static const String _envAndroidRewarded = String.fromEnvironment(
    'ADMOB_ANDROID_REWARDED',
  );
  static const String _envIosBanner = String.fromEnvironment('ADMOB_IOS_BANNER');
  static const String _envIosInterstitial = String.fromEnvironment(
    'ADMOB_IOS_INTERSTITIAL',
  );
  static const String _envIosRewarded = String.fromEnvironment(
    'ADMOB_IOS_REWARDED',
  );

  static AdUnitIds sampleFor(AdPlatform platform) =>
      platform == AdPlatform.android ? androidSample : iosSample;

  /// Resolves IDs for [mode]. In live mode an empty define becomes null.
  static AdUnitIds resolve({
    required AdsMode mode,
    required AdPlatform platform,
    String? androidBanner,
    String? androidInterstitial,
    String? androidRewarded,
    String? iosBanner,
    String? iosInterstitial,
    String? iosRewarded,
  }) {
    switch (mode) {
      case AdsMode.fake:
        return const AdUnitIds();
      case AdsMode.test:
        return sampleFor(platform);
      case AdsMode.live:
        if (platform == AdPlatform.android) {
          return AdUnitIds(
            banner: _id(androidBanner ?? _envAndroidBanner),
            interstitial: _id(androidInterstitial ?? _envAndroidInterstitial),
            rewarded: _id(androidRewarded ?? _envAndroidRewarded),
          );
        }
        return AdUnitIds(
          banner: _id(iosBanner ?? _envIosBanner),
          interstitial: _id(iosInterstitial ?? _envIosInterstitial),
          rewarded: _id(iosRewarded ?? _envIosRewarded),
        );
    }
  }

  static String? _id(String raw) {
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Live formats whose ID is missing, so the caller can warn once each.
  static List<AdFormat> missingLiveIds(AdsMode mode, AdUnitIds ids) {
    if (mode != AdsMode.live) return const [];
    return [
      for (final format in AdFormat.values)
        if (ids.forFormat(format) == null) format,
    ];
  }
}

/// Comma-separated hashed test device IDs from `--dart-define`.
List<String> parseTestDevices(String raw) => [
  for (final part in raw.split(','))
    if (part.trim().isNotEmpty) part.trim(),
];

/// True on an Apple phone/tablet build.
bool get isIosPlatform => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

/// True on an Android build.
bool get isAndroidPlatform =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
