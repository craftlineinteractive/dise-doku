import 'package:clock/clock.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/profile/application/economy_service.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/profile/domain/booster_kind.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:disedoku/features/rewards/application/daily_reward_controller.dart';
import 'package:disedoku/features/rewards/domain/daily_reward_rules.dart';
import 'package:disedoku/features/rewards/domain/daily_reward_table.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final day1 = DateTime(2026, 12, 15, 12);

  group('pure rules', () {
    test('the first ever claim is day 1 and claimable', () {
      expect(DailyRewardRules.claimable(null, day1), isTrue);
      expect(
        DailyRewardRules.nextStreakDay(
          lastClaimLocalDate: null,
          streakDay: 0,
          now: day1,
        ),
        1,
      );
    });

    test('same day twice is rejected', () {
      const last = '2026-12-15';
      expect(DailyRewardRules.claimable(last, day1), isFalse);
      expect(
        DailyRewardRules.nextStreakDay(
          lastClaimLocalDate: last,
          streakDay: 1,
          now: day1,
        ),
        isNull,
      );
    });

    test('next day advances the streak', () {
      final tomorrow = DateTime(2026, 12, 16, 12);
      expect(DailyRewardRules.claimable('2026-12-15', tomorrow), isTrue);
      expect(
        DailyRewardRules.nextStreakDay(
          lastClaimLocalDate: '2026-12-15',
          streakDay: 3,
          now: tomorrow,
        ),
        4,
      );
    });

    test('missed day resets the streak to 1', () {
      final later = DateTime(2026, 12, 18, 12);
      expect(
        DailyRewardRules.nextStreakDay(
          lastClaimLocalDate: '2026-12-15',
          streakDay: 5,
          now: later,
        ),
        1,
      );
    });

    test('day 7 then day 1', () {
      final next = DateTime(2026, 12, 16, 12);
      expect(
        DailyRewardRules.nextStreakDay(
          lastClaimLocalDate: '2026-12-15',
          streakDay: 7,
          now: next,
        ),
        1,
      );
    });

    test('clock moved back: not claimable and streak kept', () {
      final earlier = DateTime(2026, 12, 14, 12);
      expect(DailyRewardRules.claimable('2026-12-15', earlier), isFalse);
      expect(
        DailyRewardRules.nextStreakDay(
          lastClaimLocalDate: '2026-12-15',
          streakDay: 4,
          now: earlier,
        ),
        isNull,
      );
      final calendar = DailyRewardRules.calendar(
        lastClaimLocalDate: '2026-12-15',
        streakDay: 4,
        now: earlier,
      );
      expect(calendar.any((d) => d.state == RewardDayState.today), isFalse);
      expect(calendar[3].state, RewardDayState.claimed);
    });

    test('time zone change across midnight changes the local date', () {
      // 23:30 UTC on the 15th is 00:30 on the 16th at UTC+1.
      final utc = DateTime.utc(2026, 12, 15, 23, 30);
      final local = utc.toLocal();
      expect(DailyRewardRules.localDate(local), DailyRewardRules.localDate(utc));
      // A date string from the local calendar is what blocks a second claim.
      final date = DailyRewardRules.localDate(local);
      expect(
        DailyRewardRules.claimable(date, local.add(const Duration(minutes: 10))),
        isFalse,
      );
      expect(
        DailyRewardRules.claimable(
          date,
          local.add(const Duration(hours: 24)),
        ),
        isTrue,
      );
    });

    test('calendar shows claimed, today and locked days', () {
      final days = DailyRewardRules.calendar(
        lastClaimLocalDate: '2026-12-15',
        streakDay: 3,
        now: DateTime(2026, 12, 16, 9),
      );
      expect(days[0].state, RewardDayState.claimed);
      expect(days[1].state, RewardDayState.claimed);
      expect(days[2].state, RewardDayState.claimed);
      expect(days[3].state, RewardDayState.today);
      expect(days[4].state, RewardDayState.locked);
      expect(days[6].state, RewardDayState.locked);
    });

    test('after claiming today no day is today', () {
      final days = DailyRewardRules.calendar(
        lastClaimLocalDate: '2026-12-16',
        streakDay: 4,
        now: DateTime(2026, 12, 16, 20),
      );
      expect(days.any((d) => d.state == RewardDayState.today), isFalse);
      expect(days[3].state, RewardDayState.claimed);
    });

    test('a new streak after a miss starts at day 1 today', () {
      final days = DailyRewardRules.calendar(
        lastClaimLocalDate: '2026-12-10',
        streakDay: 6,
        now: DateTime(2026, 12, 16, 9),
      );
      expect(days[0].state, RewardDayState.today);
      expect(days[1].state, RewardDayState.locked);
    });
  });

  group('controller', () {
    late DateTime now;
    late MemoryClockSource source;
    late ProviderContainer container;

    setUp(() {
      now = DateTime(2026, 12, 15, 12);
      source = MemoryClockSource(now.toUtc());
      container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(Clock(() => source.now)),
          initialProfileProvider.overrideWithValue(
            PlayerProfile.fresh(now.toUtc()),
          ),
        ],
      );
    });

    tearDown(() => container.dispose());

    test('claim credits the profile and sets the date and streak', () {
      final state = container.read(dailyRewardProvider);
      expect(state.canClaim, isTrue);
      expect(state.today!.day, 1);

      final claimed = container.read(dailyRewardProvider.notifier).claim();
      expect(claimed, isNotNull);
      expect(claimed!.day, 1);
      final profile = container.read(profileProvider);
      expect(profile.coins, 100 + 50);
      expect(profile.lastClaimLocalDate, '2026-12-15');
      expect(profile.streakDay, 1);
      expect(profile.hasGrant('daily-2026-12-15'), isTrue);
      expect(container.read(dailyRewardProvider).canClaim, isFalse);
    });

    test('same day twice is rejected and pays once', () {
      final controller = container.read(dailyRewardProvider.notifier);
      expect(controller.claim(), isNotNull);
      final coins = container.read(profileProvider).coins;
      expect(controller.claim(), isNull);
      expect(container.read(profileProvider).coins, coins);
    });

    test('idempotent grant: a repeated grant id pays nothing', () {
      final economy = container.read(economyServiceProvider);
      expect(economy.applyGrant(grantId: 'g1', coins: 10), isA<Success>());
      final after = container.read(profileProvider).coins;
      expect(economy.applyGrant(grantId: 'g1', coins: 10), isA<AlreadyClaimed>());
      expect(container.read(profileProvider).coins, after);
    });

    test('next day claims day 2 (undo booster)', () {
      container.read(dailyRewardProvider.notifier).claim();
      source.now = DateTime(2026, 12, 16, 9).toUtc();
      // Rebuild the controller state by invalidating the provider.
      container.invalidate(dailyRewardProvider);
      final state = container.read(dailyRewardProvider);
      expect(state.today!.day, 2);
      final undoBefore = container.read(profileProvider).boosterCount(
        BoosterKind.undo,
      );
      final claimed = container.read(dailyRewardProvider.notifier).claim();
      expect(claimed!.day, 2);
      expect(
        container.read(profileProvider).boosterCount(BoosterKind.undo),
        undoBefore + 1,
      );
      expect(container.read(profileProvider).streakDay, 2);
    });

    test('day 7 gives 300 coins and one pending chest', () {
      container.read(profileProvider.notifier).commit(
        PlayerProfile.fresh(now.toUtc()).copyWith(
          lastClaimLocalDate: '2026-12-15',
          streakDay: 6,
        ),
      );
      source.now = DateTime(2026, 12, 16, 9).toUtc();
      container.invalidate(dailyRewardProvider);
      final state = container.read(dailyRewardProvider);
      expect(state.today!.day, 7);
      container.read(dailyRewardProvider.notifier).claim();
      final profile = container.read(profileProvider);
      expect(profile.coins, 100 + 300);
      expect(profile.pendingChests, 1);
      expect(profile.streakDay, 7);
    });

    test('clock moved back hides the claim button', () {
      container.read(dailyRewardProvider.notifier).claim();
      source.now = DateTime(2026, 12, 14, 9).toUtc();
      container.invalidate(dailyRewardProvider);
      expect(container.read(dailyRewardProvider).canClaim, isFalse);
      expect(container.read(profileProvider).streakDay, 1);
    });
  });
}

/// A mutable clock source for provider tests.
class MemoryClockSource {
  MemoryClockSource(this.now);

  DateTime now;
}
