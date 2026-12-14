import 'package:disedoku/features/game/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'level_fixtures.dart';

void main() {
  const engine = GameEngine();

  group('undo', () {
    test('nothing to undo at the start', () {
      final state = engine.newGame(simple2());
      final (next, result) = engine.undo(state);
      expect(result, const Rejected(RejectReason.nothingToUndo));
      expect(identical(next, state), isTrue);
    });

    test('restores the board, the tray and the move', () {
      final start = engine.newGame(simple2());
      final placed = engine
          .placeFromTray(start, DieValue.one, const Position(0, 0))
          .$1;

      final (next, result) = engine.undo(placed);

      expect(result, const Undone(movesRestored: 1));
      expect(next.dice, isEmpty);
      expect(next.trayCount(DieValue.one), 2);
      expect(next.movesUsed, 0);
      expect(next.history, isEmpty);
      expect(next.status, GameStatus.playing);
    });

    test('walks back more than one action', () {
      var state = engine.newGame(simple2());
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      state = engine.placeFromTray(state, DieValue.two, const Position(0, 1)).$1;
      state = engine.removeToTray(state, const Position(0, 1)).$1;
      expect(state.movesUsed, 3);
      expect(state.history, hasLength(3));

      for (var i = 0; i < 3; i++) {
        state = engine.undo(state).$1;
      }
      expect(state.dice, isEmpty);
      expect(state.movesUsed, 0);
      expect(state.trayCount(DieValue.one), 2);
      expect(state.trayCount(DieValue.two), 2);
    });

    test('undo after a move brings the die back', () {
      var state = engine.newGame(simple2());
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      state = engine.moveDie(state, const Position(0, 0), const Position(1, 1)).$1;

      state = engine.undo(state).$1;

      expect(state.dieAt(const Position(1, 1)), isNull);
      expect(state.dieAt(const Position(0, 0))?.value, DieValue.one);
      expect(state.movesUsed, 1);
    });

    test('undo of a win returns to playing', () {
      var state = engine.newGame(tinyWin());
      state = engine.placeFromTray(state, DieValue.three, const Position(0, 1)).$1;
      expect(state.status, GameStatus.won);

      final (next, _) = engine.undo(state);

      expect(next.status, GameStatus.playing);
      expect(next.dice, hasLength(1));
      expect(next.movesLeft, 1);
    });

    test('keeps revealed clues across an undo', () {
      var state = engine.newGame(hiddenLevel());
      state = engine.reveal(state).$1;
      expect(state.revealedClueIds, hasLength(1));
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;

      state = engine.undo(state).$1;

      expect(state.revealedClueIds, hasLength(1));
      expect(state.dice, isEmpty);
    });

    test('clear decoys empties the undo history', () {
      var state = engine.newGame(decoyLevel());
      state = engine
          .placeFromTray(state, DieValue.six, const Position(0, 0), isDecoy: true)
          .$1;
      state = engine.clearDecoys(state, useFreeAllowance: true).$1;
      expect(state.dice, isEmpty);
      expect(state.canUndo, isFalse);

      final (same, result) = engine.undo(state);

      expect(result, isA<Rejected>());
      expect(same.dieAt(const Position(0, 0)), isNull);
    });

    test('keeps the history at the rule limit', () {
      const limited = GameEngine(rules: RuleSet(undoLimit: 2));
      var state = limited.newGame(simple2());
      for (final (value, position) in [
        (DieValue.one, const Position(0, 0)),
        (DieValue.two, const Position(0, 1)),
        (DieValue.three, const Position(1, 0)),
        (DieValue.four, const Position(1, 1)),
      ]) {
        state = limited.placeFromTray(state, value, position).$1;
      }
      expect(state.history, hasLength(2));

      state = limited.undo(state).$1;
      state = limited.undo(state).$1;
      expect(
        limited.undo(state).$2,
        const Rejected(RejectReason.nothingToUndo),
      );
    });
  });
}
