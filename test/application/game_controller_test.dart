import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/data/level_repository.dart';
import 'package:disedoku/features/game/data/sample_levels.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/level_fixtures.dart';

/// A container on the hand-made samples, so these tests do not depend on the
/// generator. The real app uses the generated repository.
ProviderContainer containerFor([LevelDefinition? level]) {
  return ProviderContainer(
    overrides: [
      levelRepositoryProvider.overrideWithValue(
        SampleLevelRepository(level == null ? null : [level]),
      ),
    ],
  );
}

void main() {
  test('nothing is loaded before start', () async {
    final container = containerFor();
    addTearDown(container.dispose);

    final session = container.read(gameControllerProvider);
    expect(session.isReady, isFalse);
    expect(session.game, isNull);
  });

  test('start loads the level from the repository', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);

    await controller.start(1);

    final session = container.read(gameControllerProvider);
    expect(session.levelNumber, 1);
    expect(session.game?.level.id, SampleLevels.all.first.id);
    expect(session.clues, hasLength(session.game!.level.clues.length));
    expect(session.game!.movesUsed, 0);
  });

  test('tap a tray stack, then an empty cell', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.selectTray(DieValue.two);
    expect(container.read(gameControllerProvider).selectedValue, DieValue.two);

    controller.tapCell(0, 0);

    final session = container.read(gameControllerProvider);
    expect(session.game!.dieAt(const Position(0, 0))?.value, DieValue.two);
    expect(session.game!.movesUsed, 1);
    expect(session.placedCell, const Position(0, 0));
    expect(session.landTrigger, 1);
    // Two 2s are still in the tray, so the stack stays selected.
    expect(session.selectedValue, DieValue.two);
  });

  test('selecting the same stack twice clears the selection', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.selectTray(DieValue.two);
    controller.selectTray(DieValue.two);

    expect(container.read(gameControllerProvider).selectedValue, isNull);
  });

  test('an empty cell without a selection does nothing', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.tapCell(0, 0);

    final session = container.read(gameControllerProvider);
    expect(session.game!.dice, isEmpty);
    expect(session.game!.movesUsed, 0);
    expect(session.rejectionTrigger, 0);
  });

  test('tapping a placed die picks it up, not removes it', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.selectTray(DieValue.two);
    controller.tapCell(0, 0);
    // Tap the stack again to drop the selection, then the die to pick it up.
    controller.selectTray(DieValue.two);
    controller.tapCell(0, 0);

    final session = container.read(gameControllerProvider);
    expect(session.heldCell, const Position(0, 0));
    expect(session.selectedValue, isNull);
    expect(session.game!.dieAt(const Position(0, 0)), isNotNull);
    expect(session.game!.movesUsed, 1);
  });

  test('a picked up die moves to the next empty cell', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.selectTray(DieValue.two);
    controller.tapCell(0, 0);
    controller.selectTray(DieValue.two);
    controller.tapCell(0, 0);
    controller.tapCell(0, 2);

    final session = container.read(gameControllerProvider);
    expect(session.heldCell, isNull);
    expect(session.game!.dieAt(const Position(0, 0)), isNull);
    expect(session.game!.dieAt(const Position(0, 2))?.value, DieValue.two);
    expect(session.placedCell, const Position(0, 2));
    expect(session.landTrigger, 2);
    expect(session.game!.movesUsed, 2);
  });

  test('tapping a picked up die again returns it to the tray', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.selectTray(DieValue.two);
    controller.tapCell(0, 0);
    controller.selectTray(DieValue.two);
    controller.tapCell(0, 0);
    controller.tapCell(0, 0);

    final session = container.read(gameControllerProvider);
    expect(session.heldCell, isNull);
    expect(session.game!.dice, isEmpty);
    expect(session.game!.trayCount(DieValue.two), 3);
    expect(session.game!.movesUsed, 2);
  });

  test('undo puts a lifted die down', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.selectTray(DieValue.two);
    controller.tapCell(0, 0);
    controller.selectTray(DieValue.two);
    controller.tapCell(0, 0);
    expect(container.read(gameControllerProvider).heldCell, isNotNull);

    expect(controller.useUndo(), isTrue);
    expect(container.read(gameControllerProvider).heldCell, isNull);
  });

  test('a cleared lift leaves the die in its cell', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.selectTray(DieValue.two);
    controller.tapCell(0, 0);
    controller.selectTray(DieValue.two);
    controller.tapCell(0, 0);
    controller.clearLift();

    final session = container.read(gameControllerProvider);
    expect(session.heldCell, isNull);
    expect(session.game!.dieAt(const Position(0, 0)), isNotNull);
    expect(session.game!.movesUsed, 1);
  });

  test('restart clears a lifted die', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.selectTray(DieValue.two);
    controller.tapCell(0, 0);
    controller.selectTray(DieValue.two);
    controller.tapCell(0, 0);
    await controller.restart();

    expect(container.read(gameControllerProvider).heldCell, isNull);
  });

  test('a locked die refuses with a shake', () async {
    final container = containerFor(SampleLevels.all[2]);
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.tapCell(0, 0);

    final session = container.read(gameControllerProvider);
    expect(session.rejection, RejectReason.lockedDie);
    expect(session.invalidCell, const Position(0, 0));
    expect(session.shakeTrigger, 1);
  });

  test('the first hint places a hint die and waits for an ad after it', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);
    expect(container.read(gameControllerProvider).canUseFreeHint, isTrue);

    expect(controller.useHint(), isTrue);

    final session = container.read(gameControllerProvider);
    expect(session.hintsUsed, 1);
    expect(session.canUseFreeHint, isFalse);
    expect(session.game!.movesUsed, 0);
    expect(
      session.game!.dice.values.where((die) => die.isHint),
      hasLength(1),
    );

    expect(controller.useHint(), isFalse);
    expect(controller.useHintAfterReward(), isTrue);
    expect(container.read(gameControllerProvider).hintsUsed, 2);
  });

  test('a hint blocks undo until the next player move', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.selectTray(DieValue.two);
    controller.tapCell(0, 0);
    expect(container.read(gameControllerProvider).game!.canUndo, isTrue);

    expect(controller.useHint(), isTrue);
    expect(container.read(gameControllerProvider).game!.canUndo, isFalse);
    expect(controller.useUndo(), isFalse);
  });

  test('a tray die replaces a placed die in one move', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.selectTray(DieValue.two);
    controller.tapCell(0, 0);
    controller.selectTray(DieValue.one);
    controller.tapCell(0, 0);

    final session = container.read(gameControllerProvider);
    expect(session.game!.dieAt(const Position(0, 0))?.value, DieValue.one);
    expect(session.game!.movesUsed, 2);
    expect(controller.useUndo(), isTrue);
    expect(
      container.read(gameControllerProvider).game!.dieAt(
        const Position(0, 0),
      )?.value,
      DieValue.two,
    );
  });

  test('undo takes the last die back', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.selectTray(DieValue.two);
    controller.tapCell(0, 0);
    expect(controller.useUndo(), isTrue);

    final session = container.read(gameControllerProvider);
    expect(session.game!.dice, isEmpty);
    expect(session.game!.movesUsed, 0);
    expect(session.game!.trayCount(DieValue.two), 3);
  });

  test('undo at the start is refused', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    expect(controller.useUndo(), isFalse);
    expect(
      container.read(gameControllerProvider).rejection,
      RejectReason.nothingToUndo,
    );
  });

  test('reveal flips a hidden clue and bumps the trigger', () async {
    final container = containerFor(SampleLevels.all[3]);
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    expect(controller.useReveal(), isTrue);

    final session = container.read(gameControllerProvider);
    expect(session.game!.revealedClueIds, hasLength(1));
    expect(session.revealTrigger, 1);
  });

  test('clear decoys empties the tray and the board', () async {
    final container = containerFor(SampleLevels.all[4]);
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.selectTray(DieValue.six, isDecoy: true);
    controller.tapCell(0, 0);
    expect(container.read(gameControllerProvider).game!.hasDecoys, isTrue);

    expect(controller.useClearDecoys(), isTrue);

    final session = container.read(gameControllerProvider);
    expect(session.game!.hasDecoys, isFalse);
    expect(session.game!.dice, isEmpty);
  });

  test('a win ends the level and the caller can read the stars', () async {
    final container = containerFor(tinyWin());
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.selectTray(DieValue.three);
    controller.tapCell(0, 1);

    final session = container.read(gameControllerProvider);
    expect(session.game!.isWon, isTrue);
    expect(session.game!.movesUsed, 1);
    expect(
      LevelScore.stars(
        movesUsed: session.game!.movesUsed,
        parMoves: session.game!.level.parMoves,
      ),
      3,
    );
  });

  test('the debug solve ends a sample level', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.debugSolve();

    final session = container.read(gameControllerProvider);
    expect(session.game!.isWon, isTrue);
    expect(session.clues.every((clue) => clue.isSatisfied), isTrue);
  });

  test('the debug move spender loses the level', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.debugExpendMoves();

    final session = container.read(gameControllerProvider);
    expect(session.game!.movesLeft, 0);
    expect(session.game!.isLost, isTrue);
  });

  test('a hint puts a fixed die on a free cell', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    expect(controller.useHint(), isTrue);

    final session = container.read(gameControllerProvider);
    final hints = [
      for (final entry in session.game!.dice.entries)
        if (entry.value.isHint) entry.key,
    ];
    expect(hints, hasLength(1));
    final cell = hints.single;
    expect(session.game!.level.lockedDice.containsKey(cell), isFalse);
    expect(session.game!.level.isHole(cell), isFalse);
    expect(session.game!.movesUsed, 0);
  });

  test('a hint works from a board that has a wrong die on it', () async {
    final container = containerFor(
      levelFrom(
        id: 'dead',
        rows: const ['11', '33'],
        clues: const [(ClueSide.left, 0)],
      ),
    );
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.selectTray(DieValue.three);
    controller.tapCell(0, 0);
    expect(controller.useHint(), isTrue);

    final session = container.read(gameControllerProvider);
    expect(
      session.game!.dice.values.where((die) => die.isHint),
      hasLength(1),
    );
    expect(session.game!.movesUsed, 1);
  });

  test('a hint is refused after the level is over', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);
    controller.debugSolve();

    expect(controller.useHint(), isFalse);
    expect(
      container.read(gameControllerProvider).rejection,
      RejectReason.noHintAvailable,
    );
  });

  test('the hint clears when the player taps', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);
    controller.useHint();

    controller.selectTray(DieValue.one);
    expect(container.read(gameControllerProvider).hintCell, isNull);
  });

  test('restart returns to a fresh board of the same level', () async {
    final container = containerFor();
    addTearDown(container.dispose);
    final controller = container.read(gameControllerProvider.notifier);
    await controller.start(1);

    controller.selectTray(DieValue.two);
    controller.tapCell(0, 0);
    await controller.restart();

    final session = container.read(gameControllerProvider);
    expect(session.game!.dice, isEmpty);
    expect(session.game!.movesUsed, 0);
    expect(session.levelNumber, 1);
    expect(session.game!.status, GameStatus.playing);
  });
}
