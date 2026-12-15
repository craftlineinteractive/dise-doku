import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/hearts/application/hearts_controller.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 15, 12);

  testWidgets('losing deducts exactly one heart before the dialog', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.gameFor(13),
      overrides: [clockProvider.overrideWithValue(TestClockSource(t0).clock)],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    expect(container.read(profileProvider).hearts.count, 5);

    container.read(gameControllerProvider.notifier).debugExpendMoves();
    // The heart is already gone before the dialog is fully drawn.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(container.read(profileProvider).hearts.count, 4);

    await pumpDialog(tester);
    expect(find.text('Out of moves'), findsOneWidget);
    // Rebuilds and extra frames do not take a second heart.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(container.read(profileProvider).hearts.count, 4);
    expect(container.read(heartsProvider).count, 4);
    // The timer started at now + 30 minutes.
    expect(
      container.read(profileProvider).hearts.nextRefillAtUtc,
      t0.millisecondsSinceEpoch + 30 * 60 * 1000,
    );
  });

  testWidgets('Retry after a loss costs no second heart', (tester) async {
    await pumpRoute(
      tester,
      AppRoutes.gameFor(13),
      overrides: [clockProvider.overrideWithValue(TestClockSource(t0).clock)],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    container.read(gameControllerProvider.notifier).debugExpendMoves();
    await pumpDialog(tester);
    expect(container.read(profileProvider).hearts.count, 4);

    await tester.tap(find.text('Retry · 1 heart').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(container.read(profileProvider).hearts.count, 4);
    expect(container.read(gameControllerProvider).game!.status.name, 'playing');
    expect(find.text('Out of moves'), findsNothing);
  });

  testWidgets('Retry at 0 hearts opens NoHeartsDialog instead of starting', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.gameFor(13),
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(t0).clock),
        initialProfileProvider.overrideWithValue(
          testProfile(hearts: 1, heartState: heartsWithTimer(1, t0)),
        ),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    container.read(gameControllerProvider.notifier).debugExpendMoves();
    await pumpDialog(tester);
    expect(container.read(profileProvider).hearts.count, 0);

    await tester.tap(find.text('Retry · 1 heart').last);
    await pumpDialog(tester);
    expect(find.text('Out of hearts'), findsOneWidget);
  });

  testWidgets('Continue on the completed screen opens the dialog at 0 hearts', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.levelCompleteFor(12),
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(t0).clock),
        initialProfileProvider.overrideWithValue(
          testProfile(
            currentLevel: 13,
            hearts: 0,
            heartState: heartsWithTimer(0, t0),
          ),
        ),
      ],
    );

    await tester.tap(find.text('Continue').first);
    await pumpDialog(tester);
    expect(find.text('Out of hearts'), findsOneWidget);
    expect(find.text('Next heart in 30:00'), findsOneWidget);
  });

  testWidgets('the dialog countdown ticks while it is open', (tester) async {
    final time = TestClockSource(t0);
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [
        clockProvider.overrideWithValue(time.clock),
        initialProfileProvider.overrideWithValue(
          testProfile(
            currentLevel: 11,
            hearts: 0,
            heartState: heartsWithTimer(0, t0),
          ),
        ),
      ],
    );
    await tester.tap(find.text('PLAY').first);
    await pumpDialog(tester);
    expect(find.text('Next heart in 30:00'), findsOneWidget);

    time.elapse(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Next heart in 29:59'), findsOneWidget);
  });
}
