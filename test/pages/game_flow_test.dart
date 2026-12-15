import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/profile/domain/booster_kind.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

/// Taps the first text layer of an OutlinedText button label.
Future<void> tapLabel(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).first);
}

void main() {
  testWidgets('solving the level shows the level completed screen',
      (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(7));

    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    final level = container.read(gameControllerProvider).game!.level;
    container.read(gameControllerProvider.notifier).debugSolve();
    await pumpDialog(tester);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);

    await tapLabel(tester, 'Continue');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('Level 8'), findsWidgets);
    expect(find.text('MOVES'), findsOneWidget);

    // The next level really loads: fresh moves, its own board.
    final next = ProviderScope.containerOf(
      tester.element(find.text('Level 8').first),
    );
    final session = next.read(gameControllerProvider);
    expect(session.levelNumber, 8);
    expect(session.game!.level.id, isNot(level.id));
    expect(session.game!.movesUsed, 0);
  });

  testWidgets('spending every move shows the out-of-moves dialog',
      (tester) async {
    // Level 13 is the first level with a move budget.
    await pumpRoute(tester, AppRoutes.gameFor(13));

    ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    ).read(gameControllerProvider.notifier).debugExpendMoves();
    await pumpDialog(tester);

    expect(find.text('Out of moves'), findsOneWidget);
    expect(find.text('Retry · 1 heart'), findsWidgets);
    expect(find.text('+3 moves · Watch ad'), findsWidgets);
  });

  testWidgets('home button asks before leaving the level', (tester) async {
    // Start at home so the level is pushed on top and can be popped again.
    // Level 7 has no tutorial overlay in the way.
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [
        initialProfileProvider.overrideWithValue(testProfile(currentLevel: 7)),
      ],
    );
    await tapLabel(tester, 'PLAY');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    await tester.tap(iconButton('Home'));
    await pumpDialog(tester);

    expect(find.text('Leave level?'), findsOneWidget);

    await tapLabel(tester, 'Leave');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('MOVES'), findsNothing);
  });

  testWidgets('system back asks before leaving the level', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(7));

    await tester.binding.handlePopRoute();
    await pumpDialog(tester);

    expect(find.text('Leave level?'), findsOneWidget);
  });

  testWidgets('a hint costs no inventory and asks for an ad after it', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.gameFor(7));
    final container = ProviderScope.containerOf(
      tester.element(find.text('Hint')),
    );
    final hintsBefore = container
        .read(profileProvider)
        .boosterCount(BoosterKind.hint);

    // The first hint of a level is free: it places a die and spends nothing.
    await tapLabel(tester, 'Hint');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Hint placed'), findsOneWidget);
    expect(container.read(gameControllerProvider).hintsUsed, 1);
    expect(
      container.read(profileProvider).boosterCount(BoosterKind.hint),
      hintsBefore,
    );
    await flushToasts(tester);

    // The second hint offers the rewarded ad, and the ad hands one over.
    await tapLabel(tester, 'Hint');
    await pumpDialog(tester);
    expect(find.text('Free hint used'), findsOneWidget);
    expect(container.read(gameControllerProvider).hintsUsed, 1);

    await tapLabel(tester, 'Watch ad');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(container.read(gameControllerProvider).hintsUsed, 2);
    await flushToasts(tester);
  });

  testWidgets('a locked booster is not spent and explains the lock', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.gameFor(7));
    final container = ProviderScope.containerOf(
      tester.element(find.text('Reveal')),
    );

    // Reveal unlocks at level 16, so on level 7 it only explains itself. The
    // lock toast itself is checked in booster_lock_test.dart, where no toast
    // from an earlier test can still be queued.
    await tapLabel(tester, 'Reveal');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Lv16'), findsOneWidget);
    expect(container.read(gameControllerProvider).rejection, isNull);
    expect(
      container.read(profileProvider).boosterCount(BoosterKind.reveal),
      1,
    );
    await flushToasts(tester);
  });

  testWidgets('a booster that cannot work is not spent', (tester) async {
    // Level 17 has reveal unlocked (level 16) and no hidden clue, so the
    // engine refuses the move and the count stays.
    await pumpRoute(tester, AppRoutes.gameFor(17));
    // Level 17 also shows the NEW Reveal chip, so the booster label is last.
    final container = ProviderScope.containerOf(
      tester.element(find.text('Reveal').last),
    );

    await tester.tap(find.text('Reveal').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    final session = container.read(gameControllerProvider);
    expect(session.rejection, RejectReason.nothingHidden);
    expect(
      container.read(profileProvider).boosterCount(BoosterKind.reveal),
      1,
    );
    await flushToasts(tester);
  });

  testWidgets('level 1 shows the tutorial once', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(1));
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text('Tap a die, then an empty cell to place it.'),
      findsOneWidget,
    );

    await tapLabel(tester, 'Next');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.text('Stuck? Boosters help you out of a corner.'),
      findsOneWidget,
    );

    await tapLabel(tester, 'Got it');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Got it'), findsNothing);
  });
}
