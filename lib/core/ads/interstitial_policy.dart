import 'package:clock/clock.dart';

import 'ads_config.dart';

/// Pure interstitial decision. Every input is passed in, so it is easy to
/// test at each boundary with a fake clock.
bool shouldShowInterstitial({
  required bool adsAllowed,
  required int level,
  required int completedSinceLast,
  required DateTime nowUtc,
  required DateTime? lastInterstitialUtc,
  required DateTime? lastRewardedEndedUtc,
  required DateTime? firstLaunchUtc,
  required int interstitialsToday,
  required String? interstitialsDate,
  required bool adReady,
}) {
  if (!adsAllowed || !adReady) return false;
  if (level < AdsConfig.interstitialMinLevel) return false;
  if (completedSinceLast < AdsConfig.interstitialMinCompletedSince) {
    return false;
  }

  // First 5 minutes after install never show one.
  if (firstLaunchUtc == null ||
      nowUtc.difference(firstLaunchUtc) < AdsConfig.interstitialInstallGrace) {
    return false;
  }

  final today = localDateKey(nowUtc);
  final count = interstitialsDate == today ? interstitialsToday : 0;
  if (count >= AdsConfig.interstitialDailyCap) return false;

  if (lastInterstitialUtc != null &&
      nowUtc.difference(lastInterstitialUtc) < AdsConfig.interstitialMinGap) {
    return false;
  }
  if (lastRewardedEndedUtc != null &&
      nowUtc.difference(lastRewardedEndedUtc) <
          AdsConfig.interstitialMinGap) {
    return false;
  }
  return true;
}

/// Local calendar day key, for the daily cap.
String localDateKey(DateTime utc) {
  final local = utc.toLocal();
  final y = local.year.toString().padLeft(4, '0');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Convenience for tests and callers that hold millis.
DateTime? utcFromMillis(int? millis) => millis == null || millis <= 0
    ? null
    : DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);

/// The current local day key from a clock.
String todayLocalDateKey(Clock clock) => localDateKey(clock.now().toUtc());
