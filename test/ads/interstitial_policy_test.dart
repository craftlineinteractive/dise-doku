import 'package:disedoku/core/ads/interstitial_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 16, 12);
  final oldInstall = now.subtract(const Duration(days: 1));

  bool policy({
    bool adsAllowed = true,
    bool adReady = true,
    int level = 5,
    int completed = 3,
    DateTime? lastInterstitial,
    DateTime? lastRewarded,
    DateTime? firstLaunch,
    bool noFirstLaunch = false,
    int today = 0,
    String? date = '2026-12-16',
  }) => shouldShowInterstitial(
    adsAllowed: adsAllowed,
    level: level,
    completedSinceLast: completed,
    nowUtc: now,
    lastInterstitialUtc: lastInterstitial,
    lastRewardedEndedUtc: lastRewarded,
    firstLaunchUtc: noFirstLaunch ? null : (firstLaunch ?? oldInstall),
    interstitialsToday: today,
    interstitialsDate: date,
    adReady: adReady,
  );

  test('shows when every condition is met', () => expect(policy(), isTrue));
  test('not when ads are not allowed', () => expect(policy(adsAllowed: false), isFalse));
  test('not when the ad is not ready', () => expect(policy(adReady: false), isFalse));
  test('not below level 5', () => expect(policy(level: 4), isFalse));
  test('shows at level 5', () => expect(policy(level: 5), isTrue));
  test('not with fewer than 3 completed levels', () => expect(policy(completed: 2), isFalse));
  test('shows with 3 completed levels', () => expect(policy(completed: 3), isTrue));
  test('not 179 s after the last interstitial', () {
    expect(policy(lastInterstitial: now.subtract(const Duration(seconds: 179))), isFalse);
  });
  test('shows 180 s after the last interstitial', () {
    expect(policy(lastInterstitial: now.subtract(const Duration(seconds: 180))), isTrue);
  });
  test('not 179 s after a rewarded ad ended', () {
    expect(policy(lastRewarded: now.subtract(const Duration(seconds: 179))), isFalse);
  });
  test('shows 180 s after a rewarded ad ended', () {
    expect(policy(lastRewarded: now.subtract(const Duration(seconds: 180))), isTrue);
  });
  test('not in the first 5 minutes after install', () {
    expect(policy(firstLaunch: now.subtract(const Duration(minutes: 4, seconds: 59))), isFalse);
  });
  test('shows 5 minutes after install', () {
    expect(policy(firstLaunch: now.subtract(const Duration(minutes: 5))), isTrue);
  });
  test('not when first launch is unknown', () => expect(policy(noFirstLaunch: true), isFalse));
  test('not over the daily cap of 8', () => expect(policy(today: 8), isFalse));
  test('shows under the daily cap', () => expect(policy(today: 7), isTrue));
  test('a new local date resets the daily cap', () {
    expect(policy(today: 8, date: '2026-12-15'), isTrue);
  });
  test('utcFromMillis handles null, zero and valid values', () {
    expect(utcFromMillis(null), isNull);
    expect(utcFromMillis(0), isNull);
    expect(utcFromMillis(1000), DateTime.fromMillisecondsSinceEpoch(1000, isUtc: true));
  });
  test('localDateKey formats a local date', () {
    final key = localDateKey(now);
    expect(key, matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
  });
}
