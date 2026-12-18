import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/storage/memory_json_store.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/data/in_progress_store.dart';
import 'package:disedoku/features/game/presentation/pages/game_page.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/level_fixtures.dart';
import '../pages/pages_test_helpers.dart';

Future<void> _openMap(
  WidgetTester tester, {
  required int level,
  int hearts = 5,
  MemoryJsonStore? store,
  int seen = 0,
}) async {
  await pumpRoute(
    tester,
    AppRoutes.levelsPath,
    size: const Size(420, 900),
    frames: 1,
    overrides: [
      if (store != null) storeProvider.overrideWithValue(store),
      initialProfileProvider.overrideWithValue(
        testProfile(
          currentLevel: level,
          highestCompleted: level - 1,
          mapSeenLevel: seen == 0 ? level : seen,
          hearts: hearts,
        ),
      ),
    ],
  );
  await tester.pump(const Duration(milliseconds: 60));
}

Future<void> _playFromSheet(WidgetTester tester, int level) async {
  final node = find.byKey(ValueKey<String>('map-node-$level'));
  await tester.ensureVisible(node);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(node);
  await pumpDialog(tester);
  await tester.tap(find.byKey(const ValueKey<String>('map-sheet-play')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
}

void main() {
  testWidgets('starting level 11 from the map opens the game with a heart', (
    tester,
  ) async {
    await _openMap(tester, level: 11, hearts: 5);
    await _playFromSheet(tester, 11);
    expect(find.byType(GamePage), findsOneWidget);
    final c = ProviderScope.containerOf(tester.element(find.byType(GamePage)));
    expect(c.read(profileProvider).hearts.count, 5);
    await tester.pump(const Duration(milliseconds: 800));
  });

  testWidgets('losing a level started from the map spends one heart', (
    tester,
  ) async {
    // Level 13 is the first level with a move limit.
    await _openMap(tester, level: 13, hearts: 5);
    await _playFromSheet(tester, 13);
    expect(find.byType(GamePage), findsOneWidget);
    final c = ProviderScope.containerOf(tester.element(find.byType(GamePage)));
    c.read(gameControllerProvider.notifier).debugExpendMoves();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(c.read(profileProvider).hearts.count, 4);
    expect(find.text('Out of moves'), findsOneWidget);
    await pumpDialog(tester);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a saved game on the same level resumes without a heart', (
    tester,
  ) async {
    // Zero hearts, but a saved game on level 11 exists: resume is free.
    final saved = InProgressGame(
      level: 11,
      game: GameController.engine.newGame(simple2()),
    );
    final store = MemoryJsonStore({InProgressStore.name: saved.toJson()});
    await _openMap(tester, level: 11, hearts: 0, store: store);
    await _playFromSheet(tester, 11);
    expect(find.byType(GamePage), findsOneWidget);
    expect(find.text('Out of hearts'), findsNothing);
    expect(find.text('Leave your current level progress?'), findsNothing);
    final c = ProviderScope.containerOf(tester.element(find.byType(GamePage)));
    expect(c.read(profileProvider).hearts.count, 0);
    await tester.pump(const Duration(milliseconds: 800));
  });

  testWidgets('a saved game on the same level keeps a full heart count', (
    tester,
  ) async {
    final saved = InProgressGame(
      level: 11,
      game: GameController.engine.newGame(simple2()),
    );
    final store = MemoryJsonStore({InProgressStore.name: saved.toJson()});
    await _openMap(tester, level: 11, hearts: 4, store: store);
    await _playFromSheet(tester, 11);
    expect(find.byType(GamePage), findsOneWidget);
    expect(find.text('Leave your current level progress?'), findsNothing);
    final c = ProviderScope.containerOf(tester.element(find.byType(GamePage)));
    expect(c.read(profileProvider).hearts.count, 4);
    await tester.pump(const Duration(milliseconds: 800));
  });
}
