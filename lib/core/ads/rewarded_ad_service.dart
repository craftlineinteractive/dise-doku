/// Where a rewarded ad was offered.
enum RewardPlacement { hint, boosterRefill, heartRefill, extraMoves }

/// Rewarded ads: the player chooses to watch one and earns a reward only
/// when the ad reports a completed view.
abstract interface class RewardedAdService {
  /// Shows one rewarded ad for [placement]. True only when the reward was
  /// earned. Any error, close, cancel or missing consent gives false.
  Future<bool> showRewarded(RewardPlacement placement);

  /// When the last rewarded ad ended (dismissed or failed), for the
  /// interstitial spacing rule.
  DateTime? get lastEndedUtc;

  /// Starts loading the next ad. Safe to call more than once.
  Future<void> preload();

  /// Stops retries while in the background and resumes on return.
  void handleLifecycle(bool foreground);

  void dispose();
}
