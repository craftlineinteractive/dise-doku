import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/storage/memory_json_store.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/data/in_progress_store.dart';
import 'package:disedoku/features/game/presentation/pages/game_page.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/shared_widgets/panels/game_bottom_sheet.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/level_fixtures.dart';
import '../pages/pages_test_helpers.dart';

Future<void> _openMap(
  WidgetTester tester, {
  required int currentLevel,
  int? seen,
  int hearts = 5,
  int highestCompleted = 0,
  Size size = const Size(420, 900),
}) async {
  await pumpRoute(
    tester,
    AppRoutes.levelsPath,
    size: size,
    frames: 1,
    overrides: [
      initialProfileProvider.overrideWithValue(
        testProfile(
          currentLevel: currentLevel,
          highestCompleted: highestCompleted,
          mapSeenLevel: seen ?? currentLevel,
          hearts: hearts,
        ),
      ),
    ],
  );
  await tester.pump(const Duration(milliseconds: 60));
}

void main() {
  testWidgets('tapping the current node opens the sheet and Play starts it', (
    tester,
  ) async {
    await _openMap(tester, currentLevel: 1);
    await tester.tap(find.byKey(const ValueKey<String>('map-node-1')));
    await pumpDialog(tester);
    expect(find.byType(GameBottomSheet), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('map-sheet-level')),
      findsOneWidget,
    );
    expect(find.text('Level 1'), findsWidgets);
    expect(
      find.byKey(const ValueKey<String>('map-sheet-play')),
      findsOneWidget,
    );
    // No chest note on a non-chest level.
    expect(find.byKey(const ValueKey<String>('map-sheet-chest')), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('map-sheet-play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(GamePage), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 800));
  });

  testWidgets('chest levels show the chest note in the sheet', (tester) async {
    await _openMap(
      tester,
      currentLevel: 20,
      highestCompleted: 19,
      size: const Size(430, 932),
    );
    // Level 20 is the current node; scroll it into view if needed.
    final node = find.byKey(const ValueKey<String>('map-node-20'));
    await tester.ensureVisible(node);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(node);
    await pumpDialog(tester);
    expect(
      find.byKey(const ValueKey<String>('map-sheet-chest')),
      findsOneWidget,
    );
    expect(find.text('Chest reward'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('map-sheet-play')),
      findsOneWidget,
    );
  });

  testWidgets('a completed node can be replayed', (tester) async {
    await _openMap(tester, currentLevel: 3, highestCompleted: 2);
    await tester.tap(find.byKey(const ValueKey<String>('map-node-1')));
    await pumpDialog(tester);
    expect(
      find.byKey(const ValueKey<String>('map-sheet-play')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey<String>('map-sheet-play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(GamePage), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 800));
  });

  testWidgets('a locked node shows a toast and no sheet', (tester) async {
    await _openMap(tester, currentLevel: 1);
    await tester.tap(find.byKey(const ValueKey<String>('map-node-3')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Complete level 1 first'), findsOneWidget);
    expect(find.byType(GameBottomSheet), findsNothing);
    await flushToasts(tester);
  });

  testWidgets('Play on level 11 with 0 hearts opens NoHeartsDialog', (
    tester,
  ) async {
    await _openMap(tester, currentLevel: 11, hearts: 0);
    await tester.tap(find.byKey(const ValueKey<String>('map-node-11')));
    await pumpDialog(tester);
    await tester.tap(find.byKey(const ValueKey<String>('map-sheet-play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Out of hearts'), findsOneWidget);
    expect(find.byType(GamePage), findsNothing);
    await pumpDialog(tester);
  });

  testWidgets('a save on another level asks before it is left', (tester) async {
    final saved = InProgressGame(
      level: 5,
      game: GameController.engine.newGame(simple2()),
    );
    final store = MemoryJsonStore({InProgressStore.name: saved.toJson()});
    await pumpRoute(
      tester,
      AppRoutes.levelsPath,
      frames: 1,
      overrides: [
        storeProvider.overrideWithValue(store),
        initialProfileProvider.overrideWithValue(testProfile()),
      ],
    );
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(find.byKey(const ValueKey<String>('map-node-1')));
    await pumpDialog(tester);
    await tester.tap(find.byKey(const ValueKey<String>('map-sheet-play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await pumpDialog(tester);
    expect(find.text('Leave your current level progress?'), findsOneWidget);
    expect(
      find.text('Your saved progress on level 5 will be lost.'),
      findsOneWidget,
    );
    // Cancel stays on the map and keeps the save.
    await tester.tap(find.text('Cancel'));
    await pumpDialog(tester);
    expect(find.byType(GamePage), findsNothing);
    expect(await store.read(InProgressStore.name), isNotNull);

    await tester.tap(find.byKey(const ValueKey<String>('map-node-1')));
    await pumpDialog(tester);
    await tester.tap(find.byKey(const ValueKey<String>('map-sheet-play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await pumpDialog(tester);
    await tester.tap(find.text('Yes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(GamePage), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 800));
  });

  testWidgets('levels 1 to 10 start with 0 hearts', (tester) async {
    await _openMap(tester, currentLevel: 10, hearts: 0);
    await tester.tap(find.byKey(const ValueKey<String>('map-node-10')));
    await pumpDialog(tester);
    await tester.tap(find.byKey(const ValueKey<String>('map-sheet-play')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(GamePage), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 800));
  });
}
