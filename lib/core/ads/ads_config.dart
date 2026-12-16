/// Every ads number and policy flag in one place.
abstract final class AdsConfig {
  // Startup: never block the first frame or the splash for more than this.
  static const Duration startupStepTimeout = Duration(seconds: 2);

  // Rewarded ads.
  static const Duration rewardedLoadTimeout = Duration(seconds: 10);
  static const Duration rewardedStaleAfter = Duration(minutes: 55);
  static const Duration rewardedShowWait = Duration(seconds: 10);

  // Backoff: 2 s, 4 s, 8 s ... capped at 60 s; reset on success.
  static const Duration retryBase = Duration(seconds: 2);
  static const Duration retryMax = Duration(seconds: 60);

  // Interstitial frequency rules.
  static const int interstitialMinLevel = 5;
  static const int interstitialMinCompletedSince = 3;
  static const Duration interstitialMinGap = Duration(seconds: 180);
  static const Duration interstitialInstallGrace = Duration(minutes: 5);
  static const int interstitialDailyCap = 8;

  // Interstitial stays presentation: "Loading ad..." wait for rewarded.
  static const Duration adLoadingMessageMin = Duration(milliseconds: 150);
}
