import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/home/presentation/widgets/home_round_action.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/rewards/domain/daily_reward_rules.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

bool _rewardDot(WidgetTester tester) {
  final actions = tester.widgetList<HomeRoundAction>(
    find.byType(HomeRoundAction),
  );
  return actions.firstWhere((a) => a.label == 'Reward').showDot;
}

void main() {
  final now = DateTime.utc(2026, 12, 15, 12);
  final today = DailyRewardRules.localDate(now.toLocal());

  testWidgets('the red dot shows only when a reward is claimable', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [clockProvider.overrideWithValue(TestClockSource(now).clock)],
    );
    expect(_rewardDot(tester), isTrue);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeRoundAction).first),
    );
    await tester.tap(find.text('Reward'));
    await pumpDialog(tester);
    await tester.tap(find.text('Claim 50').first);
    await pumpDialog(tester);
    // Close the reward dialog.
    await tester.tap(find.text('Claim').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(container.read(profileProvider).lastClaimLocalDate, today);
    expect(_rewardDot(tester), isFalse);
    await flushToasts(tester);
  });

  testWidgets('splash auto-opens the calendar when a reward is claimable', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.splashPath,
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(now).clock),
        initialProfileProvider.overrideWithValue(testProfile()),
      ],
    );
    await tester.pump(const Duration(seconds: 2));
    await pumpDialog(tester);
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Daily reward'), findsOneWidget);
    expect(find.text('Claim 50'), findsWidgets);
    await flushToasts(tester);
  });

  testWidgets('splash does not auto-open after today was claimed', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.splashPath,
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(now).clock),
        initialProfileProvider.overrideWithValue(
          testProfile(lastClaimLocalDate: today, streakDay: 1),
        ),
      ],
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('PLAY'), findsWidgets);
    expect(find.text('Daily reward'), findsNothing);
    expect(_rewardDot(tester), isFalse);
  });

  testWidgets('the calendar shows the real streak from the profile', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(now).clock),
        initialProfileProvider.overrideWithValue(
          testProfile(
            lastClaimLocalDate: DailyRewardRules.localDate(
              now.toLocal().subtract(const Duration(days: 1)),
            ),
            streakDay: 3,
          ),
        ),
      ],
    );

    await tester.tap(find.text('Reward'));
    await pumpDialog(tester);

    // Day 4 is claimable (1 Undo), so the button asks to claim a reward.
    expect(find.text('Claim reward'), findsWidgets);
    await tester.tap(find.text('Claim reward').first);
    await pumpDialog(tester);
    expect(find.text('Day 4 reward'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.text('Day 4 reward')),
    );
    expect(container.read(profileProvider).streakDay, 4);
    expect(container.read(profileProvider).lastClaimLocalDate, today);
    await flushToasts(tester);
  });
}
