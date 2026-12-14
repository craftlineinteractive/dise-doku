import 'package:disedoku/features/game/application/game_state_mapper.dart';
import 'package:disedoku/features/game/data/sample_levels.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/game/presentation/models/clue_visual.dart'
    as ui;
import 'package:disedoku/features/game/presentation/models/die_visual.dart';
import 'package:flutter_test/flutter_test.dart';

const engine = GameEngine();

GameViewData mapOf(GameState game, {Position? hint}) =>
    GameStateMapper.map(game, engine.evaluate(game), hintCell: hint);

void main() {
  group('board', () {
    test('a fresh 3x3 has nine cells and no dice', () {
      final game = engine.newGame(SampleLevels.all[0]);
      final view = mapOf(game);

      expect(view.board.rows, 3);
      expect(view.board.cols, 3);
      expect(view.board.cells, hasLength(9));
      expect(view.board.cells.every((cell) => !cell.isHole), isTrue);
      expect(view.board.dice, isEmpty);
      expect(view.movesLeft, game.level.moveLimit);
      expect(view.canUndo, isFalse);
    });

    test('holes become hole cells in the grid slot', () {
      final game = engine.newGame(SampleLevels.all[1]);
      final view = mapOf(game);

      expect(view.board.cells, hasLength(9));
      expect(view.board.cellAt(0, 0).isHole, isTrue);
      expect(view.board.cellAt(2, 2).isHole, isTrue);
      expect(view.board.cellAt(0, 1).isHole, isFalse);
    });

    test('a placed die maps by value', () {
      var game = engine.newGame(SampleLevels.all[0]);
      game = engine.placeFromTray(game, DieValue.one, const Position(0, 0)).$1;
      final cell = mapOf(game).board.cellAt(0, 0);

      expect(cell.die?.value, 1);
      expect(cell.die?.kind, DieKind.normal);
      expect(cell.isEmpty, isFalse);
    });

    test('locked givens keep their kind and a decoy looks normal', () {
      final locked = mapOf(engine.newGame(SampleLevels.all[2]));
      expect(locked.board.cellAt(0, 0).die?.kind, DieKind.locked);

      var game = engine.newGame(SampleLevels.all[4]);
      game = engine
          .placeFromTray(game, DieValue.six, const Position(0, 0), isDecoy: true)
          .$1;
      // A decoy is a normal-looking die: only the sums reveal it.
      expect(mapOf(game).board.cellAt(0, 0).die?.kind, DieKind.normal);
    });

    test('a hint cell is marked and nothing else is', () {
      final game = engine.newGame(SampleLevels.all[0]);
      final hint = engine.hint(game).$2 as Hinted;
      final board = mapOf(game, hint: hint.position).board;

      expect(board.cellAt(hint.position.row, hint.position.col).isHint, isTrue);
      expect(board.cells.where((cell) => cell.isHint), hasLength(1));
    });

    test('moves left follows the engine and is null when unlimited', () {
      var game = engine.newGame(SampleLevels.all[0]);
      game = engine.placeFromTray(game, DieValue.one, const Position(0, 0)).$1;
      expect(mapOf(game).movesLeft, game.level.moveLimit! - 1);
      expect(mapOf(game).isUnlimitedMoves, isFalse);
    });
  });

  group('clues', () {
    test('pending, matched and mismatch reach the tiles', () {
      var game = engine.newGame(SampleLevels.all[0]);
      expect(
        mapOf(
          game,
        ).board.clues.every((clue) => clue.state == ui.ClueState.pending),
        isTrue,
      );

      game = engine.placeFromTray(game, DieValue.two, const Position(0, 1)).$1;
      final afterOne = mapOf(game).board.clues;
      expect(
        afterOne.any((clue) => clue.state == ui.ClueState.mismatch),
        isTrue,
      );
      expect(afterOne.first.target, isPositive);
    });

    test('a matched clue maps to matched', () {
      var game = engine.newGame(SampleLevels.all[0]);
      // Row 0 of sample 1 is 1 2 3, so the left clue targets 6.
      for (final (value, col) in [
        (DieValue.one, 0),
        (DieValue.two, 1),
        (DieValue.three, 2),
      ]) {
        game = engine.placeFromTray(game, value, Position(0, col)).$1;
      }
      final left = mapOf(game).board.clues.firstWhere(
        (clue) => clue.side == ui.ClueSide.left,
      );
      expect(left.state, ui.ClueState.matched);
      expect(left.current, 6);
      expect(left.target, 6);
    });

    test('hidden clues map to hidden', () {
      final game = engine.newGame(SampleLevels.all[3]);
      final clues = mapOf(game).board.clues;
      expect(
        clues.where((clue) => clue.state == ui.ClueState.hidden),
        hasLength(1),
      );
    });

    test('a revealed hidden clue shows its state', () {
      var game = engine.newGame(SampleLevels.all[3]);
      game = engine.reveal(game).$1;
      final clues = mapOf(game).board.clues;
      expect(
        clues.where((clue) => clue.state == ui.ClueState.hidden),
        hasLength(0),
      );
    });
  });

  group('tray', () {
    test('offers only the values the level needs', () {
      final view = mapOf(engine.newGame(SampleLevels.all[0]));
      expect(
        view.tray.slots.map((slot) => slot.value),
        [1, 2, 3],
      );
      expect(view.tray.slots.every((slot) => !slot.isUsedUp), isTrue);
    });

    test('a stack stays when the level no longer needs its face', () {
      var game = engine.newGame(SampleLevels.all[0]);
      // Sample 1 is the 3x3 123 / 231 / 312: fill every cell that wants a 1,
      // and the 1 stack has no work left.
      for (final position in const [
        Position(0, 0),
        Position(1, 2),
        Position(2, 1),
      ]) {
        game = engine.placeFromTray(game, DieValue.one, position).$1;
      }

      final slots = mapOf(game).tray.slots;
      expect(slots.map((slot) => slot.value), contains(1));
      expect(slots.firstWhere((slot) => slot.value == 1).isUsedUp, isTrue);
      expect(slots.map((slot) => slot.value), contains(2));
    });

    test('a used stack stays as a faded die', () {
      final level = LevelDefinition(
        id: 'dry',
        rows: 1,
        cols: 2,
        clues: const [
          Clue(
            id: 'left-0',
            side: ClueSide.left,
            lineIndex: 0,
            constraint: SumConstraint(3),
          ),
        ],
        tray: const [
          TrayStack(value: DieValue.one, count: 1),
          TrayStack(value: DieValue.two, count: 4),
        ],
        moveLimit: 4,
        parMoves: 2,
        solution: {const Position(0, 0): 1, const Position(0, 1): 2},
      );
      // A dry limited stack, built directly so no rule has to allow it.
      final game = GameState(
        level: level,
        dice: {const Position(0, 0): const PlacedDie(value: DieValue.one)},
        tray: const [
          TrayStack(value: DieValue.one, count: 0),
          TrayStack(value: DieValue.two, count: 4),
        ],
      );
      final slots = mapOf(game).tray.slots;
      expect(slots, hasLength(2));
      expect(slots.first.value, 1);
      expect(slots.first.isUsedUp, isTrue);
      expect(slots.first.die.kind, DieKind.ghost);
      expect(slots.first.count, 0);
      expect(slots.last.value, 2);
      expect(slots.last.isUsedUp, isFalse);
    });

    test('an unlimited stack never fades and shows no count', () {
      final level = LevelDefinition(
        id: 'palette',
        rows: 1,
        cols: 2,
        clues: const [
          Clue(
            id: 'left-0',
            side: ClueSide.left,
            lineIndex: 0,
            constraint: SumConstraint(3),
          ),
        ],
        tray: const [
          TrayStack.unlimited(value: DieValue.one),
          TrayStack.unlimited(value: DieValue.two),
        ],
        moveLimit: null,
        parMoves: 2,
        solution: {const Position(0, 0): 1, const Position(0, 1): 2},
      );
      var game = engine.newGame(level);
      for (var i = 0; i < 4; i++) {
        game = engine
            .placeFromTray(game, DieValue.one, const Position(0, 0))
            .$1;
        game = engine.undo(game).$1;
      }
      final slot = mapOf(game).tray.slots.first;
      expect(slot.count, isNull);
      expect(slot.isUnlimited, isTrue);
      expect(slot.isUsedUp, isFalse);
      expect(mapOf(game).isUnlimitedMoves, isTrue);
    });

    test('decoys get their own slots', () {
      final view = mapOf(engine.newGame(SampleLevels.all[4]));
      final decoys = view.tray.slots.where((slot) => slot.isDecoy).toList();

      expect(decoys, hasLength(1));
      expect(decoys.first.value, 6);
      expect(decoys.first.count, 2);
      // The slot stays a decoy for the rules, but draws a normal die.
      expect(decoys.first.die.kind, DieKind.normal);
    });
  });

  group('booster flags', () {
    test('undo, decoys and hidden clues are reported', () {
      var game = engine.newGame(SampleLevels.all[4]);
      expect(mapOf(game).hasDecoys, isTrue);
      expect(mapOf(game).canUndo, isFalse);

      game = engine.placeFromTray(game, DieValue.one, const Position(0, 0)).$1;
      expect(mapOf(game).canUndo, isTrue);
      expect(mapOf(engine.newGame(SampleLevels.all[3])).hasHiddenClues, isTrue);
      expect(mapOf(game).hasHiddenClues, isFalse);
    });
  });
}
