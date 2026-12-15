import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The rewarded ad seam. Placements: `hintRefill`, `boosterRefill`,
/// `heartRefill`.
///
/// MOCK - replace in ads phase: debug builds always return true; release
/// builds return false until the real ad layer exists.
abstract interface class RewardedAdSeam {
  /// Shows one rewarded ad. True only when the player earned the reward.
  Future<bool> show({required String placement});
}

class DebugRewardedAdSeam implements RewardedAdSeam {
  const DebugRewardedAdSeam();

  @override
  Future<bool> show({required String placement}) async => !kReleaseMode;
}

final Provider<RewardedAdSeam> rewardedAdProvider = Provider<RewardedAdSeam>(
  (ref) => const DebugRewardedAdSeam(),
);
