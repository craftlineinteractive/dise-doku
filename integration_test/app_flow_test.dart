import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/game/presentation/widgets/clear_decoys_tutorial.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/home/presentation/pages/home_page.dart';
import 'dart:io';

import 'app_harness.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';

/// Real taps and drags on the emulator. Run with:
/// flutter test integration_test -d emulator-5554
/// --dart-define=INITIAL_ROUTE=/home
///
/// The start route skips the splash, so the daily reward does not open by
/// itself and no dialog covers the screen.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpFor(WidgetTester tester, Duration total) async {
    const step = Duration(milliseconds: 100);
    var elapsed = Duration.zero;
    while (elapsed < total) {
      await tester.pump(step);
      elapsed += step;
    }
  }

  late Directory saveDir;

  setUp(() async {
    saveDir = await Directory.systemTemp.createTemp('dicedoku_flow_');
  });

  tearDown(() async {
    if (await saveDir.exists()) await saveDir.delete(recursive: true);
  });

  Future<void> start(WidgetTester tester) async {
    await pumpApp(tester, directory: saveDir);
  }

  Future<void> go(WidgetTester tester, String location) async {
    final router = GoRouter.of(tester.element(find.byType(HomePage)));
    router.go(location);
    await pumpFor(tester, const Duration(seconds: 2));
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(GameHud)));

  /// The first launch of level 1 shows the two-step tutorial. It must be
  /// finished before the board takes taps.
  Future<void> dismissTutorial(WidgetTester tester) async {
    if (find.text('Next').evaluate().isNotEmpty) {
      await tester.tap(find.text('Next').first);
      await pumpFor(tester, const Duration(milliseconds: 400));
    }
    if (find.text('Got it').evaluate().isNotEmpty) {
      await tester.tap(find.text('Got it').first);
      await pumpFor(tester, const Duration(milliseconds: 400));
    }
  }

  testWidgets('a: place every solution die and reach the completed screen', (
    tester,
  ) async {
    await start(tester);
    await go(tester, AppRoutes.gameFor(1));
    await dismissTutorial(tester);

    final container = containerOf(tester);
    final game = container.read(gameControllerProvider).game!;
    final tray = game.tray;

    for (final entry in game.level.solution.entries) {
      final value = entry.value;
      final index = tray.indexWhere(
        (stack) => stack.value.value == value && stack.hasLeft,
      );
      expect(index, isNonNegative, reason: 'a tray die of $value');
      // Tapping the same face twice clears the selection, so select only when
      // another face is chosen.
      if (container.read(gameControllerProvider).selectedValue?.value !=
          value) {
        await tester.tap(find.byKey(ValueKey<String>('tray-slot-$index')));
        await tester.pump(const Duration(milliseconds: 120));
      }
      await tester.tap(
        find.byKey(
          ValueKey<String>('cell-${entry.key.row}-${entry.key.col}'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 180));
    }

    await pumpFor(tester, const Duration(milliseconds: 2600));
    final after = container.read(gameControllerProvider).game!;
    expect(
      after.status,
      GameStatus.won,
      reason:
          'empty ${after.level.emptyPositions.length}, '
          'moves ${after.movesUsed}, limit ${after.level.moveLimit}, '
          'solution ${after.level.solution.length}',
    );
    expect(find.text('Completed'), findsOne);

    await tester.tap(find.text('Continue').first);
    await pumpFor(tester, const Duration(seconds: 2));
    expect(find.text('Level 2'), findsWidgets);
    expect(container.read(gameControllerProvider).levelNumber, 2);
  });

  testWidgets('b: drag a tray die to a cell and back to the tray', (
    tester,
  ) async {
    await start(tester);
    await go(tester, AppRoutes.gameFor(1));
    await dismissTutorial(tester);

    final container = containerOf(tester);
    final game = container.read(gameControllerProvider).game!;
    final target = game.level.solution.keys.first;
    final value = game.level.solution[target]!;
    final index = game.tray.indexWhere(
      (stack) => stack.value.value == value && stack.hasLeft,
    );
    final trayCenter = tester.getCenter(
      find.byKey(ValueKey<String>('tray-slot-$index')),
    );
    final cellCenter = tester.getCenter(
      find.byKey(ValueKey<String>('cell-${target.row}-${target.col}')),
    );

    final drag = await tester.startGesture(trayCenter);
    await tester.pump(const Duration(milliseconds: 60));
    await drag.moveTo(cellCenter);
    await tester.pump(const Duration(milliseconds: 180));
    await drag.up();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      container.read(gameControllerProvider).game!.dieAt(target),
      isNotNull,
      reason: 'the die landed on the cell',
    );

    final back = await tester.startGesture(cellCenter);
    await tester.pump(const Duration(milliseconds: 60));
    await back.moveTo(trayCenter);
    await tester.pump(const Duration(milliseconds: 180));
    await back.up();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      container.read(gameControllerProvider).game!.dieAt(target),
      isNull,
      reason: 'the die went back to the tray',
    );
  });

  testWidgets('c: dropping a tray die on an occupied cell replaces it', (
    tester,
  ) async {
    await start(tester);
    await go(tester, AppRoutes.gameFor(1));
    await dismissTutorial(tester);

    final container = containerOf(tester);
    final game = container.read(gameControllerProvider).game!;
    final target = game.level.solution.keys.first;
    final firstValue = game.level.solution[target]!;
    final firstIndex = game.tray.indexWhere(
      (stack) => stack.value.value == firstValue && stack.hasLeft,
    );
    final cellCenter = tester.getCenter(
      find.byKey(ValueKey<String>('cell-${target.row}-${target.col}')),
    );

    // Put one die there with real taps.
    await tester.tap(find.byKey(ValueKey<String>('tray-slot-$firstIndex')));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tap(
      find.byKey(ValueKey<String>('cell-${target.row}-${target.col}')),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      container.read(gameControllerProvider).game!.dieAt(target)!.value.value,
      firstValue,
    );

    // Drop a different tray die on the same cell.
    final second = game.tray.firstWhere(
      (stack) => stack.value.value != firstValue && stack.hasLeft,
    );
    final secondIndex = game.tray.indexOf(second);
    final trayCenter = tester.getCenter(
      find.byKey(ValueKey<String>('tray-slot-$secondIndex')),
    );
    final drag = await tester.startGesture(trayCenter);
    await tester.pump(const Duration(milliseconds: 60));
    await drag.moveTo(cellCenter);
    await tester.pump(const Duration(milliseconds: 180));
    await drag.up();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      container.read(gameControllerProvider).game!.dieAt(target)!.value.value,
      second.value.value,
      reason: 'the die was replaced',
    );
  });

  testWidgets('d: the level 12 tutorial blocks other buttons until use', (
    tester,
  ) async {
    await start(tester);
    await go(tester, AppRoutes.gameFor(12));
    await pumpFor(tester, const Duration(milliseconds: 800));

    expect(find.byType(ClearDecoysTutorial), findsOne);
    final container = containerOf(tester);
    final hintsBefore = container.read(gameControllerProvider).hintsUsed;

    await tester.tap(find.text('Hint').last, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      container.read(gameControllerProvider).hintsUsed,
      hintsBefore,
      reason: 'the dim layer blocks the other buttons',
    );
    expect(find.byType(ClearDecoysTutorial), findsOne);

    await tester.tap(
      find.byKey(const ValueKey<String>('clear-decoys-tutorial-target')),
    );
    await pumpFor(tester, const Duration(milliseconds: 500));

    expect(find.byType(ClearDecoysTutorial), findsNothing);
    expect(container.read(gameControllerProvider).clearUsedFree, isTrue);
  });
}
