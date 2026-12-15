import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/profile/domain/booster_kind.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

void main() {
  testWidgets('level 5 shows the completed screen with a locked chest', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.levelCompleteFor(5));

    expect(find.text('5'), findsOne);
    expect(find.text('Completed'), findsOne);
    expect(find.text('A chest every 10 levels'), findsOne);
    expect(find.text('Chest unlocks at level 11'), findsOne);
    expect(find.text('Continue'), findsOne);
    expect(find.text('Home'), findsOne);
    expect(find.text('All levels completed'), findsNothing);
  });

  testWidgets('level 11 shows 9 levels to the chest', (tester) async {
    await pumpRoute(tester, AppRoutes.levelCompleteFor(11));
    expect(find.text('9 levels to the chest'), findsOne);
  });

  testWidgets('level 19 shows 1 level to the chest', (tester) async {
    await pumpRoute(tester, AppRoutes.levelCompleteFor(19));
    expect(find.text('1 level to the chest'), findsOne);
  });

  testWidgets('level 20 has a chest ready to open', (tester) async {
    await pumpRoute(
      tester,
      AppRoutes.levelCompleteFor(20),
      overrides: [
        initialProfileProvider.overrideWithValue(testProfile(pendingChests: 1)),
      ],
    );
    expect(find.text('Tap to open'), findsOne);
  });

  testWidgets('level 10000 says all levels are completed and has no Continue', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.levelCompleteFor(10000));
    expect(find.text('All levels completed'), findsOne);
    expect(find.text('Continue'), findsNothing);
    expect(find.text('Home'), findsOne);
  });

  testWidgets('Continue opens the next level', (tester) async {
    await pumpRoute(tester, AppRoutes.levelCompleteFor(5));

    await tester.tap(find.text('Continue').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Level 6'), findsWidgets);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    expect(container.read(gameControllerProvider).levelNumber, 6);
  });

  testWidgets('Home returns to the home screen', (tester) async {
    await pumpRoute(tester, AppRoutes.levelCompleteFor(5));

    await tester.tap(find.text('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('PLAY'), findsOne);
  });

  testWidgets('opening the level 20 chest credits the reward and resets the bar', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.levelCompleteFor(20),
      overrides: [
        initialProfileProvider.overrideWithValue(testProfile(pendingChests: 1)),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.text('Tap to open')),
    );
    final coinsBefore = container.read(profileProvider).coins;

    await tester.tap(find.byKey(const ValueKey('chest-tap')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await pumpDialog(tester);

    expect(find.text('Chest reward'), findsOne);
    expect(find.text('+120'), findsOne);

    await tester.tap(find.text('Got it'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final player = container.read(profileProvider);
    expect(player.coins, coinsBefore + 120);
    expect(player.pendingChests, 0);
    expect(player.chestsOpened, 1);
    expect(player.boosterCount(BoosterKind.undo), 4);
    expect(find.text('10 levels to the chest'), findsOne);
  });

  testWidgets('system back on the completed screen goes home', (tester) async {
    await pumpRoute(tester, AppRoutes.levelCompleteFor(5));

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('PLAY'), findsOne);
  });
}
