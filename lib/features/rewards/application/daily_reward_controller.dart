import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock_provider.dart';
import '../../profile/application/economy_service.dart';
import '../../profile/application/profile_controller.dart';
import '../../profile/domain/booster_kind.dart';
import '../domain/daily_reward_rules.dart';
import '../domain/daily_reward_table.dart';

/// The calendar state built from the real profile and the clock.
class DailyRewardState extends Equatable {
  const DailyRewardState(this.days);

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

class DailyRewardController extends Notifier<DailyRewardState> {
  @override
  DailyRewardState build() {
    final profile = ref.watch(profileProvider);
    final now = ref.read(clockProvider).now();
    return DailyRewardState(
      DailyRewardRules.calendar(
        lastClaimLocalDate: profile.lastClaimLocalDate,
        streakDay: profile.streakDay,
        now: now,
      ),
    );
  }

  /// Claims today's reward once. Returns the claimed day, or null when today
  /// is not claimable or was already claimed.
  DailyRewardDay? claim() {
    final today = state.today;
    if (today == null) return null;
    final now = ref.read(clockProvider).now();
    final local = now.toLocal();
    final date = DailyRewardRules.localDate(local);
    final profile = ref.read(profileProvider);
    final nextStreak = DailyRewardRules.nextStreakDay(
      lastClaimLocalDate: profile.lastClaimLocalDate,
      streakDay: profile.streakDay,
      now: local,
    );
    if (nextStreak == null) return null;

    final entry = DailyRewardTable.days[today.day - 1];
    final boosters = <BoosterKind, int>{
      if (entry.kind == DailyRewardKind.undo) BoosterKind.undo: entry.amount,
      if (entry.kind == DailyRewardKind.clearDecoys)
        BoosterKind.clearDecoys: entry.amount,
      if (entry.kind == DailyRewardKind.reveal)
        BoosterKind.reveal: entry.amount,
    };
    final result = ref
        .read(economyServiceProvider)
        .applyGrant(
          grantId: DailyRewardRules.grantId(date),
          coins: entry.coins,
          boosters: boosters,
          pendingChests: entry.isChest ? entry.amount : 0,
          also: (p) => p.copyWith(
            lastClaimLocalDate: date,
            lastClaimUtcMillis: local.toUtc().millisecondsSinceEpoch,
            streakDay: nextStreak,
          ),
        );
    if (result is! Success) return null;
    final claimed = DailyRewardDay(
      day: today.day,
      reward: entry,
      state: RewardDayState.claimed,
    );
    return claimed;
  }
}

final NotifierProvider<DailyRewardController, DailyRewardState>
dailyRewardProvider =
    NotifierProvider<DailyRewardController, DailyRewardState>(
      DailyRewardController.new,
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
