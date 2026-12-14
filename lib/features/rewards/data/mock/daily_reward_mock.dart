import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// MOCK - replace in logic phase. The real reward service will own the calendar.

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

class DailyRewardDay extends Equatable {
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

  DailyRewardDay copyWith({RewardDayState? state}) =>
      DailyRewardDay(day: day, reward: reward, state: state ?? this.state);

  @override
  List<Object?> get props => [day, reward, state];
}

class DailyRewardState extends Equatable {
  const DailyRewardState(this.days);

  /// MOCK: two days claimed, day 3 is today, the rest locked.
  factory DailyRewardState.mock() => DailyRewardState([
    for (var i = 0; i < DailyRewardTable.days.length; i++)
      DailyRewardDay(
        day: i + 1,
        reward: DailyRewardTable.days[i],
        state: i < 2
            ? RewardDayState.claimed
            : i == 2
            ? RewardDayState.today
            : RewardDayState.locked,
      ),
  ]);

  final List<DailyRewardDay> days;

  DailyRewardDay? get today {
    for (final day in days) {
      if (day.isToday) return day;
    }
    return null;
  }

  bool get canClaim => today != null;

  @override
  List<Object?> get props => [days];
}

/// MOCK - replace in logic phase.
class DailyRewardMock extends Notifier<DailyRewardState> {
  @override
  DailyRewardState build() => DailyRewardState.mock();

  /// Marks today claimed and returns the claimed day, or null.
  DailyRewardDay? claimToday() {
    final claimed = state.today;
    if (claimed == null) return null;

    final nextIndex = claimed.day; // 0-based index of the following day
    state = DailyRewardState([
      for (final day in state.days)
        if (day.day == claimed.day)
          day.copyWith(state: RewardDayState.claimed)
        else if (day.day == nextIndex + 1)
          day.copyWith(state: RewardDayState.today)
        else
          day,
    ]);
    return claimed;
  }

  void reset() => state = DailyRewardState.mock();
}

final NotifierProvider<DailyRewardMock, DailyRewardState>
dailyRewardMockProvider = NotifierProvider<DailyRewardMock, DailyRewardState>(
  DailyRewardMock.new,
);

/// True once the calendar was offered by itself in this app run.
class DailyRewardPrompt extends Notifier<bool> {
  @override
  bool build() => false;

  void markShown() => state = true;
}

final NotifierProvider<DailyRewardPrompt, bool> dailyRewardPromptProvider =
    NotifierProvider<DailyRewardPrompt, bool>(DailyRewardPrompt.new);

/// Set by the splash when the app really starts, and read once by home.
///
/// A test that opens a page directly never sets it, so no reward dialog covers
/// the screen under test.
class DailyRewardOffer extends Notifier<bool> {
  @override
  bool build() => false;

  void request() => state = true;

  void consume() => state = false;
}

final NotifierProvider<DailyRewardOffer, bool> dailyRewardOfferProvider =
    NotifierProvider<DailyRewardOffer, bool>(DailyRewardOffer.new);
