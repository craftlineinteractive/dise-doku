/// The chest reward of one chest number, and the one place that says when a
/// chest is ready.
///
/// The first chest comes with level 20 and then every 10 levels. Chest number
/// 1 is the level 20 chest.
class ChestReward {
  const ChestReward({
    required this.coins,
    this.undo = 1,
    this.clearDecoys = 0,
    this.reveal = 0,
  });

  final int coins;
  final int undo;
  final int clearDecoys;
  final int reveal;
}

abstract final class ChestRewards {
  /// The first level that can give a chest.
  static const int firstChestLevel = 20;

  /// One chest every this many levels.
  static const int levelsPerChest = 10;

  /// The feature starts at this level: the bar shows from here.
  static const int featureLevel = 11;

  /// True when finishing [level] gives a chest.
  static bool isChestLevel(int level) =>
      level >= firstChestLevel && level % levelsPerChest == 0;

  /// 1 for level 20, 2 for level 30, and so on.
  static int numberFor(int level) => level ~/ levelsPerChest - 1;

  /// Coins 100 + 20 per chest number, 1 Undo every time, 1 Clear Decoys from
  /// the second chest and 1 Reveal from the third.
  static ChestReward forChest(int number) => ChestReward(
    coins: 100 + 20 * number,
    undo: 1,
    clearDecoys: number >= 2 ? 1 : 0,
    reveal: number >= 3 ? 1 : 0,
  );

  /// True before level 11: the chest is dimmed and explains its unlock level.
  static bool isLocked(int level) => level < featureLevel;

  /// How full the bar is at the completed screen of [level]: 0 to 1.
  ///
  /// Levels 11 to 20 fill the first bar; a ready chest shows a full bar until
  /// it is opened, then the bar starts again.
  static double fillFor(int level, {bool opened = false}) {
    if (isLocked(level)) return 0;
    if (isChestLevel(level)) return opened ? 0 : 1;
    return (level % levelsPerChest) / levelsPerChest;
  }

  /// The number of levels still needed for the next chest.
  static int levelsToChest(int level) {
    if (isChestLevel(level)) return 0;
    return levelsPerChest - (level % levelsPerChest);
  }
}
