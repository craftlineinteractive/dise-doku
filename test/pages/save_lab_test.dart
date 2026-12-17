import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/rewards/application/daily_reward_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 15, 12);

  Future<ProviderContainer> pumpLab(
    WidgetTester tester, {
    DateTime? now,
  }) async {
    await pumpRoute(
      tester,
      AppRoutes.saveLabPath,
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(now ?? t0).clock),
      ],
    );
    return ProviderScope.containerOf(
      tester.element(find.text('+100 coins')),
    );
  }

  testWidgets('save lab adds coins and sets hearts', (tester) async {
    final container = await pumpLab(tester);
    await tester.tap(find.text('+100 coins'));
    await tester.pump();
    expect(container.read(profileProvider).coins, 200);

    await tester.tap(find.text('Hearts 0'));
    await tester.pump();
    expect(container.read(profileProvider).hearts.count, 0);

    await tester.tap(find.text('Hearts 3'));
    await tester.pump();
    expect(container.read(profileProvider).hearts.count, 3);

    await tester.tap(find.text('Hearts 5'));
    await tester.pump();
    expect(container.read(profileProvider).hearts.count, 5);
    expect(container.read(profileProvider).hearts.nextRefillAtUtc, isNull);
  });

  testWidgets('last seen back 31 minutes grants exactly one heart', (
    tester,
  ) async {
    final container = await pumpLab(tester);
    await tester.tap(find.text('Hearts 0'));
    await tester.pump();
    final nextBefore = container.read(profileProvider).hearts.nextRefillAtUtc;

    await tester.tap(find.text('Last seen -31 min (refill 1)'));
    await tester.pump();
    final hearts = container.read(profileProvider).hearts;
    expect(hearts.count, 1);
    expect(hearts.lastSeenUtc, lessThan(nextBefore!));
  });

  testWidgets('daily reward claimable clears the last claim', (tester) async {
    final container = await pumpLab(tester);
    container.read(profileProvider.notifier).commit(
      container.read(profileProvider).copyWith(
        lastClaimLocalDate: '2026-12-15',
        streakDay: 4,
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Daily reward claimable'));
    await tester.pump();
    expect(container.read(profileProvider).lastClaimLocalDate, isNull);
    container.invalidate(dailyRewardProvider);
    expect(container.read(dailyRewardProvider).canClaim, isTrue);
  });

  testWidgets('jump to level, reset and the JSON preview work', (
    tester,
  ) async {
    final container = await pumpLab(tester);
    await tester.enterText(find.byKey(const ValueKey('save-lab-level')), '42');
    await tester.tap(find.text('Jump to level'));
    await tester.pump();
    expect(container.read(profileProvider).currentLevel, 42);

    await tester.ensureVisible(find.text('Reset profile'));
    await tester.tap(find.text('Reset profile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(container.read(profileProvider).currentLevel, 1);

    await tester.ensureVisible(find.text('profile.json'));
    await tester.pump();
    expect(find.textContaining('"coins": 100'), findsOneWidget);
    expect(find.textContaining('"schemaVersion": 2'), findsOneWidget);
  });
}
