import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// MOCK - replace in logic phase. The real reward service will own the calendar.

enum RewardDayState { claimed, today, locked }

class DailyRewardDay extends Equatable {
  const DailyRewardDay({
    required this.day,
    required this.amount,
    required this.state,
    this.isChest = false,
  });

  final int day;

  /// Coins granted on this day.
  final int amount;
  final RewardDayState state;
  final bool isChest;

  bool get isToday => state == RewardDayState.today;

  DailyRewardDay copyWith({RewardDayState? state}) => DailyRewardDay(
        day: day,
        amount: amount,
        state: state ?? this.state,
        isChest: isChest,
      );

  @override
  List<Object?> get props => [day, amount, state, isChest];
}

class DailyRewardState extends Equatable {
  const DailyRewardState(this.days);

  /// MOCK: two days claimed, day 3 is today, the rest locked, day 7 is a chest.
  factory DailyRewardState.mock() => const DailyRewardState([
        DailyRewardDay(
          day: 1,
          amount: 20,
          state: RewardDayState.claimed,
        ),
        DailyRewardDay(
          day: 2,
          amount: 30,
          state: RewardDayState.claimed,
        ),
        DailyRewardDay(day: 3, amount: 40, state: RewardDayState.today),
        DailyRewardDay(day: 4, amount: 60, state: RewardDayState.locked),
        DailyRewardDay(day: 5, amount: 80, state: RewardDayState.locked),
        DailyRewardDay(day: 6, amount: 100, state: RewardDayState.locked),
        DailyRewardDay(
          day: 7,
          amount: 250,
          state: RewardDayState.locked,
          isChest: true,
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

  /// Marks today claimed and returns the amount, or 0 when nothing is claimable.
  int claimToday() {
    final claimed = state.today;
    if (claimed == null) return 0;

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
    return claimed.amount;
  }

  void reset() => state = DailyRewardState.mock();
}

final NotifierProvider<DailyRewardMock, DailyRewardState>
    dailyRewardMockProvider =
    NotifierProvider<DailyRewardMock, DailyRewardState>(DailyRewardMock.new);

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
