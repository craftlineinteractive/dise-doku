/// What a day of the calendar gives.
enum DailyRewardKind { coins, undo, clearDecoys, reveal, chest }

/// One day of the fixed reward table.
class DailyRewardEntry {
  const DailyRewardEntry(this.kind, this.amount, {this.bonusCoins = 0});

  final DailyRewardKind kind;

  /// Coins on a coin day, or how many boosters or chests.
  final int amount;

  /// Coins that come with a non-coin day (day 7 has 300 coins and a chest).
  final int bonusCoins;

  int get coins => kind == DailyRewardKind.coins ? amount : bonusCoins;

  bool get isChest => kind == DailyRewardKind.chest;
}

/// The one fixed 7-day table.
abstract final class DailyRewardTable {
  static const List<DailyRewardEntry> days = [
    DailyRewardEntry(DailyRewardKind.coins, 50),
    DailyRewardEntry(DailyRewardKind.undo, 1),
    DailyRewardEntry(DailyRewardKind.coins, 100),
    DailyRewardEntry(DailyRewardKind.clearDecoys, 1),
    DailyRewardEntry(DailyRewardKind.coins, 150),
    DailyRewardEntry(DailyRewardKind.reveal, 1),
    DailyRewardEntry(DailyRewardKind.chest, 1, bonusCoins: 300),
  ];
}

enum RewardDayState { claimed, today, locked }

class DailyRewardDay {
  const DailyRewardDay({
    required this.day,
    required this.reward,
    required this.state,
  });

  final int day;
  final DailyRewardEntry reward;
  final RewardDayState state;

  bool get isChest => reward.isChest;

  /// Coins this day gives, for the existing cell label and semantics.
  int get amount => reward.coins > 0 ? reward.coins : reward.amount;

  bool get isToday => state == RewardDayState.today;
}
