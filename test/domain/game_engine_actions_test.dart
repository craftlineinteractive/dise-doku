import 'package:disedoku/features/game/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'level_fixtures.dart';

void main() {
  const engine = GameEngine();

  group('placeFromTray', () {
    test('places a die, spends one move and takes it from the tray', () {
      final level = simple2();
      final state = engine.newGame(level);

      final (next, result) = engine.placeFromTray(
        state,
        DieValue.one,
        const Position(0, 0),
      );

      expect(result, const Placed(Position(0, 0), DieValue.one));
      expect(next.dieAt(const Position(0, 0))?.value, DieValue.one);
      expect(next.trayCount(DieValue.one), 0);
      expect(next.movesUsed, 1);
      expect(next.movesLeft, level.moveLimit - 1);
      expect(next.history, hasLength(1));
      // The old state is untouched.
      expect(state.dieAt(const Position(0, 0)), isNull);
      expect(state.trayCount(DieValue.one), 1);
      expect(state.movesUsed, 0);
    });

    test('keeps the tray order and count of other faces', () {
      var state = engine.newGame(simple2());
      state = engine.placeFromTray(state, DieValue.two, const Position(0, 1)).$1;

      expect(state.trayCount(DieValue.one), 1);
      expect(state.trayCount(DieValue.two), 0);
      expect(state.trayCount(DieValue.three), 1);
      expect(
        state.tray.map((stack) => stack.value),
        [DieValue.one, DieValue.two, DieValue.three, DieValue.four],
      );
    });

    test('refuses an occupied cell', () {
      var state = engine.newGame(simple2());
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;

      final (next, result) = engine.placeFromTray(
        state,
        DieValue.two,
        const Position(0, 0),
      );

      expect(result, const Rejected(RejectReason.occupied));
      expect(identical(next, state), isTrue);
    });

    test('refuses a hole', () {
      final state = engine.newGame(holey());
      final (next, result) = engine.placeFromTray(
        state,
        DieValue.two,
        const Position(0, 0),
      );

      expect(result, const Rejected(RejectReason.hole));
      expect(identical(next, state), isTrue);
    });

    test('refuses a position outside the grid', () {
      final state = engine.newGame(simple2());
      final (_, result) = engine.placeFromTray(
        state,
        DieValue.one,
        const Position(9, 9),
      );

      expect(result, const Rejected(RejectReason.outOfBounds));
    });

    test('refuses a locked given', () {
      final state = engine.newGame(lockedLevel());
      final (_, result) = engine.placeFromTray(
        state,
        DieValue.two,
        const Position(0, 0),
      );

      expect(result, const Rejected(RejectReason.lockedCell));
    });

    test('refuses a face the tray does not hold', () {
      final state = engine.newGame(simple2());
      final (_, result) = engine.placeFromTray(
        state,
        DieValue.five,
        const Position(0, 0),
      );

      expect(result, const Rejected(RejectReason.noDiceLeft));
    });

    test('refuses every action after the level is won', () {
      final (won, first) = engine.placeFromTray(
        engine.newGame(tinyWin()),
        DieValue.three,
        const Position(0, 0),
      );
      expect(won.status, GameStatus.won);
      expect(first, isA<Placed>());

      final (next, rejected) = engine.placeFromTray(
        won,
        DieValue.three,
        const Position(0, 0),
      );
      expect(rejected, const Rejected(RejectReason.gameOver));
      expect(identical(next, won), isTrue);
    });

    test('a full board with the solution wins, a short one loses', () {
      var state = solve(engine, simple2());
      expect(state.isWon, isTrue);

      final short = levelFrom(
        id: 'short',
        rows: const ['12', '34'],
        clues: const [(ClueSide.left, 0), (ClueSide.top, 0)],
        moveLimit: 2,
      );
      var lost = engine.newGame(short);
      lost = engine.placeFromTray(lost, DieValue.one, const Position(0, 0)).$1;
      expect(lost.status, GameStatus.playing);
      lost = engine.placeFromTray(lost, DieValue.two, const Position(0, 1)).$1;
      expect(lost.status, GameStatus.lost);
      expect(lost.isWon, isFalse);
    });

    test('a decoy placement is flagged and counted in the sum', () {
      var state = engine.newGame(decoyLevel());
      final (next, result) = engine.placeFromTray(
        state,
        DieValue.six,
        const Position(0, 0),
        isDecoy: true,
      );

      expect(result, const Placed(Position(0, 0), DieValue.six, isDecoy: true));
      expect(next.dieAt(const Position(0, 0))?.isDecoy, isTrue);
      expect(next.trayCount(DieValue.six, isDecoy: true), 1);
      // The decoy counts in row 0 and column 0.
      final clues = engine.evaluate(next);
      expect(clues.firstWhere((c) => c.clue.id == 'left-0').current, 6);
      state = next;
      expect(state.movesUsed, 1);
    });

    test('tray availability is per decoy flag', () {
      final state = engine.newGame(decoyLevel());
      final (_, result) = engine.placeFromTray(
        state,
        DieValue.six,
        const Position(0, 0),
      );
      expect(result, const Rejected(RejectReason.noDiceLeft));
    });
  });

  group('moveDie', () {
    test('moves a die one cell for one move', () {
      var state = engine.newGame(simple2());
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;

      final (next, result) =
          engine.moveDie(state, const Position(0, 0), const Position(1, 1));

      expect(result, const Moved(Position(0, 0), Position(1, 1), DieValue.one));
      expect(next.dieAt(const Position(0, 0)), isNull);
      expect(next.dieAt(const Position(1, 1))?.value, DieValue.one);
      expect(next.movesUsed, 2);
      expect(next.trayCount(DieValue.one), 0);
    });

    test('refuses an empty starting cell', () {
      final state = engine.newGame(simple2());
      final (_, result) =
          engine.moveDie(state, const Position(0, 1), const Position(1, 1));
      expect(result, const Rejected(RejectReason.emptyCell));
    });

    test('refuses the same cell', () {
      var state = engine.newGame(simple2());
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      final (_, result) =
          engine.moveDie(state, const Position(0, 0), const Position(0, 0));
      expect(result, const Rejected(RejectReason.sameCell));
    });

    test('refuses a locked given', () {
      final state = engine.newGame(lockedLevel());
      final (_, result) =
          engine.moveDie(state, const Position(0, 0), const Position(1, 1));
      expect(result, const Rejected(RejectReason.lockedDie));
    });

    test('refuses a hole and an occupied target', () {
      var state = engine.newGame(holey());
      state = engine.placeFromTray(state, DieValue.two, const Position(0, 1)).$1;
      expect(
        engine.moveDie(state, const Position(0, 1), const Position(0, 0)).$2,
        const Rejected(RejectReason.hole),
      );
      state = engine.placeFromTray(state, DieValue.three, const Position(1, 0)).$1;
      expect(
        engine.moveDie(state, const Position(0, 1), const Position(1, 0)).$2,
        const Rejected(RejectReason.occupied),
      );
    });

    test('keeps the decoy flag when it moves', () {
      var state = engine.newGame(decoyLevel());
      state = engine
          .placeFromTray(state, DieValue.six, const Position(0, 0), isDecoy: true)
          .$1;
      final (next, _) =
          engine.moveDie(state, const Position(0, 0), const Position(1, 1));
      expect(next.dieAt(const Position(1, 1))?.isDecoy, isTrue);
    });
  });

  group('removeToTray', () {
    test('returns the die to the tray for one move', () {
      var state = engine.newGame(simple2());
      state = engine.placeFromTray(state, DieValue.three, const Position(1, 0)).$1;

      final (next, result) =
          engine.removeToTray(state, const Position(1, 0));

      expect(result, const Removed(Position(1, 0), DieValue.three));
      expect(next.dieAt(const Position(1, 0)), isNull);
      expect(next.trayCount(DieValue.three), 1);
      expect(next.movesUsed, 2);
    });

    test('puts a decoy back on its decoy stack', () {
      var state = engine.newGame(decoyLevel());
      state = engine
          .placeFromTray(state, DieValue.six, const Position(0, 0), isDecoy: true)
          .$1;
      final (next, result) =
          engine.removeToTray(state, const Position(0, 0));

      expect(result, const Removed(Position(0, 0), DieValue.six, isDecoy: true));
      expect(next.trayCount(DieValue.six, isDecoy: true), 2);
      expect(next.trayCount(DieValue.six), 0);
    });

    test('refuses an empty cell and a locked die', () {
      final state = engine.newGame(lockedLevel());
      expect(
        engine.removeToTray(state, const Position(1, 1)).$2,
        const Rejected(RejectReason.emptyCell),
      );
      expect(
        engine.removeToTray(state, const Position(0, 0)).$2,
        const Rejected(RejectReason.lockedDie),
      );
    });
  });
}
