import '../../../core/config/game_economy_config.dart';
import '../../profile/domain/player_profile.dart';
import '../../rewards/data/chest_rewards.dart';

enum MapNodeStatus { completed, current, locked }

/// Pure view state of one map node.
class MapNodeState {
  const MapNodeState({
    required this.level,
    required this.status,
    required this.stars,
    required this.hasChest,
    required this.isSectionStart,
    required this.isCurrent,
  });

  final int level;
  final MapNodeStatus status;
  final int stars;
  final bool hasChest;
  final bool isSectionStart;
  final bool isCurrent;

  bool get isLocked => status == MapNodeStatus.locked;
  bool get isPlayable => status != MapNodeStatus.locked;
}

/// Node state for level 1..10000. Level 10001 means all levels are done.
MapNodeState nodeStateFor(int level, PlayerProfile profile) {
  final l = level.clamp(1, GameEconomyConfig.totalLevels);
  final playableUpTo = profile.currentLevel > GameEconomyConfig.totalLevels
      ? GameEconomyConfig.totalLevels
      : profile.currentLevel;
  final current = playableUpTo.clamp(1, GameEconomyConfig.totalLevels);
  final MapNodeStatus status;
  if (l < current) {
    status = MapNodeStatus.completed;
  } else if (l == current) {
    status = MapNodeStatus.current;
  } else {
    status = MapNodeStatus.locked;
  }
  // A level that was completed is always shown as completed, even if a save
  // somehow has currentLevel below highestCompleted.
  final completed = profile.highestCompleted;
  final effective = l <= completed && status == MapNodeStatus.locked
      ? MapNodeStatus.completed
      : status;
  final isCurrent = l == current && effective == MapNodeStatus.current;
  return MapNodeState(
    level: l,
    status: effective,
    stars: l <= completed || effective == MapNodeStatus.completed
        ? profile.starsFor(l).clamp(0, GameEconomyConfig.maxStarsPerLevel)
        : 0,
    hasChest: ChestRewards.isChestLevel(l),
    isSectionStart: l > 1 && (l - 1) % 100 == 0,
    isCurrent: isCurrent,
  );
}

/// True when all 10000 levels are completed.
bool allLevelsDone(PlayerProfile profile) =>
    profile.currentLevel > GameEconomyConfig.totalLevels;
