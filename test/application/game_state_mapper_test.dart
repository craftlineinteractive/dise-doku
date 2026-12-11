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
    test('a fresh 4x4 has sixteen cells and no dice', () {
      final game = engine.newGame(SampleLevels.all[0]);
      final view = mapOf(game);

      expect(view.board.rows, 4);
      expect(view.board.cols, 4);
      expect(view.board.cells, hasLength(16));
      expect(view.board.cells.every((cell) => !cell.isHole), isTrue);
      expect(view.board.dice, isEmpty);
      expect(view.movesLeft, game.level.moveLimit);
      expect(view.canUndo, isFalse);
    });

    test('holes become hole cells in the grid slot', () {
      final game = engine.newGame(SampleLevels.all[1]);
      final view = mapOf(game);

      expect(view.board.cells, hasLength(25));
      expect(view.board.cellAt(0, 0).isHole, isTrue);
      expect(view.board.cellAt(0, 4).isHole, isTrue);
      expect(view.board.cellAt(2, 2).isHole, isTrue);
      expect(view.board.cellAt(0, 1).isHole, isFalse);
    });

    test('a placed die maps by value', () {
      var game = engine.newGame(SampleLevels.all[0]);
      game = engine.placeFromTray(game, DieValue.four, const Position(0, 0)).$1;
      final cell = mapOf(game).board.cellAt(0, 0);

      expect(cell.die?.value, 4);
      expect(cell.die?.kind, DieKind.normal);
      expect(cell.isEmpty, isFalse);
    });

    test('locked givens and decoys keep their kind', () {
      var game = engine.newGame(SampleLevels.all[2]);
      expect(
        mapOf(game).board.cellAt(0, 0).die?.kind,
        DieKind.locked,
      );

      game = engine.newGame(SampleLevels.all[4]);
      game = engine
          .placeFromTray(game, DieValue.six, const Position(0, 0), isDecoy: true)
          .$1;
      expect(mapOf(game).board.cellAt(0, 0).die?.kind, DieKind.decoy);
    });

    test('a hint cell is marked and nothing else is', () {
      var game = engine.newGame(SampleLevels.all[0]);
      final hint = engine.hint(game).$2 as Hinted;
      final board = mapOf(game, hint: hint.position).board;

      expect(board.cellAt(hint.position.row, hint.position.col).isHint, isTrue);
      expect(board.cells.where((cell) => cell.isHint), hasLength(1));
    });

    test('moves left follows the engine', () {
      var game = engine.newGame(SampleLevels.all[0]);
      game = engine.placeFromTray(game, DieValue.two, const Position(0, 0)).$1;
      expect(mapOf(game).movesLeft, game.level.moveLimit - 1);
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

      game = engine.placeFromTray(game, DieValue.two, const Position(0, 0)).$1;
      final afterOne = mapOf(game).board.clues;
      expect(
        afterOne.any((clue) => clue.state == ui.ClueState.mismatch),
        isTrue,
      );
      expect(afterOne.first.target, isPositive);
    });

    test('a matched clue maps to matched', () {
      var game = engine.newGame(SampleLevels.all[0]);
      // Row 0 of sample 1 is 2 1 3 4; the left clue targets 10.
      for (final (value, col) in [
        (DieValue.two, 0),
        (DieValue.one, 1),
        (DieValue.three, 2),
        (DieValue.four, 3),
      ]) {
        game = engine
            .placeFromTray(game, value, Position(0, col))
            .$1;
      }
      final left = mapOf(game).board.clues.firstWhere(
        (clue) => clue.side == ui.ClueSide.left,
      );
      expect(left.state, ui.ClueState.matched);
      expect(left.current, 10);
      expect(left.target, 10);
    });

    test('hidden clues map to hidden', () {
      final game = engine.newGame(SampleLevels.all[3]);
      final clues = mapOf(game).board.clues;
      expect(
        clues.where((clue) => clue.state == ui.ClueState.hidden),
        hasLength(2),
      );
    });

    test('a revealed hidden clue shows its state', () {
      var game = engine.newGame(SampleLevels.all[3]);
      game = engine.reveal(game).$1;
      final clues = mapOf(game).board.clues;
      expect(
        clues.where((clue) => clue.state == ui.ClueState.hidden),
        hasLength(1),
      );
    });
  });

  group('tray', () {
    test('always offers the six faces', () {
      final view = mapOf(engine.newGame(SampleLevels.all[0]));
      expect(view.tray.slots, hasLength(6));
      expect(
        view.tray.slots.map((slot) => slot.value),
        [1, 2, 3, 4, 5, 6],
      );
      expect(view.tray.slots.first.count, 4);
      expect(view.tray.slots[4].isUsedUp, isTrue);
    });

    test('a used stack becomes a ghost', () {
      var game = engine.newGame(SampleLevels.all[0]);
      for (var i = 0; i < 4; i++) {
        game = engine.placeFromTray(game, DieValue.one, Position(i, 1)).$1;
      }
      final slot = mapOf(game).tray.slots.first;
      expect(slot.count, 0);
      expect(slot.isUsedUp, isTrue);
      expect(slot.die.kind, DieKind.ghost);
    });

    test('decoys get their own slots', () {
      final view = mapOf(engine.newGame(SampleLevels.all[4]));
      final decoys = view.tray.slots.where((slot) => slot.isDecoy).toList();

      expect(decoys, hasLength(2));
      expect(decoys.first.value, 5);
      expect(decoys.first.count, 2);
      expect(decoys.first.die.kind, DieKind.decoy);
      expect(decoys.last.value, 6);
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
