import 'package:disedoku/features/game/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'level_fixtures.dart';

void main() {
  const engine = GameEngine();

  group('evaluate', () {
    test('an empty line is pending', () {
      final clues = engine.evaluate(engine.newGame(simple2()));
      expect(clues, hasLength(2));
      expect(clues.every((status) => status.progress == ClueProgress.pending),
          isTrue);
      expect(clues.every((status) => status.current == 0), isTrue);
      expect(clues.first.target, 3);
      expect(clues.last.target, 4);
    });

    test('a partly filled wrong line is mismatch', () {
      var state = engine.newGame(simple2());
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      final clues = engine.evaluate(state);
      expect(clues.first.progress, ClueProgress.mismatch);
      expect(clues.first.current, 1);
      expect(clues.last.progress, ClueProgress.mismatch);
    });

    test('a full line is matched', () {
      var state = engine.newGame(simple2());
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      state = engine.placeFromTray(state, DieValue.two, const Position(0, 1)).$1;
      final clues = engine.evaluate(state);
      expect(clues.first.progress, ClueProgress.matched);
      expect(clues.first.isSatisfied, isTrue);
      expect(clues.last.progress, ClueProgress.mismatch);
    });

    test('a hidden clue keeps its real matching', () {
      var state = engine.newGame(hiddenLevel());
      expect(engine.evaluate(state).every((status) => status.isHidden), isTrue);

      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      state = engine.placeFromTray(state, DieValue.two, const Position(0, 1)).$1;
      final clues = engine.evaluate(state);
      expect(clues.first.isHidden, isTrue);
      expect(clues.first.isSatisfied, isTrue);
      expect(clues.first.current, 3);
      expect(clues.first.target, 3);
    });

    test('a line sum counts the locked givens', () {
      final state = engine.newGame(lockedLevel());
      final clues = engine.evaluate(state);
      // The locked 1 already sits on the top row.
      expect(clues.first.current, 1);
      expect(clues.first.target, 3);
    });

    test('holes are left out of the sum', () {
      final state = engine.newGame(holey());
      final clue = engine.evaluate(state).firstWhere(
        (status) => status.clue.id == 'left-0',
      );
      expect(clue.target, 2);
    });

    test('a decoy counts in the sum by default', () {
      var state = engine.newGame(decoyLevel());
      state = engine
          .placeFromTray(state, DieValue.six, const Position(0, 0), isDecoy: true)
          .$1;
      final clue = engine.evaluate(state).firstWhere(
        (status) => status.clue.id == 'left-0',
      );
      expect(clue.current, 6);
    });
  });

  group('win and lose', () {
    test('the level is won when every clue matches', () {
      final state = solve(engine, simple2());
      expect(state.isWon, isTrue);
      expect(state.status, GameStatus.won);
      expect(state.isOver, isTrue);
      expect(engine.isWon(state), isTrue);
      expect(engine.isLost(state), isFalse);
    });

    test('a win is detected as soon as the last clue matches', () {
      var state = engine.newGame(simple2());
      final placements = [
        (DieValue.three, const Position(1, 0)),
        (DieValue.four, const Position(1, 1)),
        (DieValue.two, const Position(0, 1)),
      ];
      for (final (value, position) in placements) {
        state = engine.placeFromTray(state, value, position).$1;
        expect(state.isWon, isFalse, reason: 'after $position');
      }
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      expect(state.isWon, isTrue);
    });

    test('running out of moves loses', () {
      final level = levelFrom(
        id: 'short',
        rows: const ['12', '34'],
        clues: const [(ClueSide.left, 0), (ClueSide.top, 0)],
        moveLimit: 2,
      );
      var state = engine.newGame(level);
      expect(state.movesLeft, 2);

      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      expect(state.movesLeft, 1);
      expect(state.status, GameStatus.playing);

      state = engine.placeFromTray(state, DieValue.two, const Position(0, 1)).$1;
      expect(state.movesLeft, 0);
      expect(state.status, GameStatus.lost);
      expect(engine.isLost(state), isTrue);
      expect(engine.isWon(state), isFalse);
    });

    test('a win on the last move beats the loss', () {
      final state = engine.newGame(tinyWin());
      final (next, _) = engine.placeFromTray(
        state,
        DieValue.three,
        const Position(0, 0),
      );
      expect(next.movesLeft, 0);
      expect(next.status, GameStatus.won);
      expect(engine.isWon(next), isTrue);
    });

    test('a fresh level starts playing', () {
      final state = engine.newGame(simple2());
      expect(state.status, GameStatus.playing);
      expect(state.movesLeft, simple2().moveLimit);
      expect(state.canUndo, isFalse);
      expect(state.hasDecoys, isFalse);
    });

    test('decoys show up in the state', () {
      final state = engine.newGame(decoyLevel());
      expect(state.hasDecoys, isTrue);
      expect(state.hasHiddenClues, isFalse);
      expect(engine.newGame(hiddenLevel()).hasHiddenClues, isTrue);
    });
  });
}
