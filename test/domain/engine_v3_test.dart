import 'package:disedoku/features/game/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'level_fixtures.dart';

GameEngine engine() => const GameEngine();

/// A 2x2 level where every solution die is one the tray holds exactly once.
LevelDefinition tightLevel() => levelFrom(
  id: 'tight',
  rows: const ['12', '34'],
  clues: const [(ClueSide.left, 0), (ClueSide.top, 0)],
  spare: 0,
);

void main() {
  group('replace from the tray', () {
    test('the old die goes back to the tray in one action', () {
      final game = engine();
      final level = simple2();
      var state = game.newGame(level);

      final (placed, _) = game.placeFromTray(
        state,
        DieValue(1),
        const Position(1, 1),
      );
      state = placed;
      final movesBefore = state.movesUsed;

      final (next, result) = game.replaceFromTray(
        state,
        DieValue(4),
        const Position(1, 1),
      );

      expect(result, isA<Replaced>());
      expect(next.dieAt(const Position(1, 1))?.value, DieValue(4));
      expect(next.trayCount(DieValue(1)), level.trayCount(DieValue(1)));
      expect(next.trayCount(DieValue(4)), level.trayCount(DieValue(4))! - 1);
      expect(next.movesUsed, movesBefore + 1);
      expect(next.history.length, state.history.length + 1);
    });

    test('one undo restores both dice', () {
      final game = engine();
      var state = game.newGame(simple2());
      final (placed, _) = game.placeFromTray(
        state,
        DieValue(1),
        const Position(1, 1),
      );
      state = placed;
      final (replaced, _) = game.replaceFromTray(
        state,
        DieValue(4),
        const Position(1, 1),
      );

      final (undone, result) = game.undo(replaced);

      expect(result, isA<Undone>());
      expect(undone.dieAt(const Position(1, 1))?.value, DieValue(1));
      expect(undone.movesUsed, 1);
    });

    test('an empty cell is a plain placement', () {
      final game = engine();
      final state = game.newGame(simple2());

      final (next, result) = game.replaceFromTray(
        state,
        DieValue(1),
        const Position(0, 0),
      );

      expect(result, isA<Placed>());
      expect(next.dieAt(const Position(0, 0))?.value, DieValue(1));
    });

    test('a locked die refuses the replacement', () {
      final game = engine();
      final state = game.newGame(lockedLevel());

      final (_, result) = game.replaceFromTray(
        state,
        DieValue(2),
        const Position(0, 0),
      );

      expect((result as Rejected).reason, RejectReason.lockedCell);
    });
  });

  group('replace from the board', () {
    test('the origin cell empties and the old die returns to the tray', () {
      final game = engine();
      final level = simple2();
      var state = game.newGame(level);
      final (placed, _) = game.placeFromTray(
        state,
        DieValue(1),
        const Position(0, 0),
      );
      state = placed;
      final (placedTwo, _) = game.placeFromTray(
        state,
        DieValue(4),
        const Position(1, 1),
      );
      state = placedTwo;

      final (next, result) = game.replaceMove(
        state,
        const Position(0, 0),
        const Position(1, 1),
      );

      expect(result, isA<Replaced>());
      expect(next.dieAt(const Position(0, 0)), isNull);
      expect(next.dieAt(const Position(1, 1))?.value, DieValue(1));
      expect(next.trayCount(DieValue(4)), level.trayCount(DieValue(4)));
      expect(next.movesUsed, 3);
    });

    test('a hint die cannot be replaced', () {
      final game = engine();
      final level = tightLevel();
      var state = game.newGame(level);

      final (hinted, result) = game.placeHint(
        state,
        const Position(1, 0),
        DieValue(3),
      );
      expect(result, isA<Hinted>());
      state = hinted;

      final (_, refused) = game.replaceFromTray(
        state,
        DieValue(1),
        const Position(1, 0),
      );
      expect((refused as Rejected).reason, RejectReason.hintDie);
      final (_, moved) = game.moveDie(
        state,
        const Position(1, 0),
        const Position(0, 1),
      );
      expect(moved, isA<Rejected>());
      expect((moved as Rejected).reason, RejectReason.hintDie);
    });
  });

  group('hint die', () {
    test('a hint places a fixed die and costs no move', () {
      final game = engine();
      final state = game.newGame(simple2());

      final (next, result) = game.placeHint(
        state,
        const Position(0, 0),
        DieValue(1),
      );

      expect(result, isA<Hinted>());
      final die = next.dieAt(const Position(0, 0));
      expect(die?.isHint, isTrue);
      expect(die?.value, DieValue(1));
      expect(next.movesUsed, 0);
      expect(next.trayCount(DieValue(1)), state.trayCount(DieValue(1))! - 1);
    });

    test('a hint clears the undo history', () {
      final game = engine();
      var state = game.newGame(simple2());
      final (placed, _) = game.placeFromTray(
        state,
        DieValue(1),
        const Position(1, 1),
      );
      state = placed;
      expect(state.canUndo, isTrue);

      final (next, _) = game.placeHint(
        state,
        const Position(0, 0),
        DieValue(1),
      );

      expect(next.canUndo, isFalse);
      expect(game.undo(next).$2, isA<Rejected>());
    });

    test('a hint on an occupied cell sends the player die back', () {
      final game = engine();
      var state = game.newGame(tightLevel());
      final (placed, _) = game.placeFromTray(
        state,
        DieValue(1),
        const Position(1, 0),
      );
      state = placed;

      final (next, result) = game.placeHint(
        state,
        const Position(1, 0),
        DieValue(3),
      );

      expect(result, isA<Hinted>());
      expect((result as Hinted).returned, const Position(1, 0));
      expect(next.dieAt(const Position(1, 0))?.isHint, isTrue);
      expect(next.trayCount(DieValue(1)), state.trayCount(DieValue(1))! + 1);
    });

    test('an empty tray stack takes a player die of that value back', () {
      final game = engine();
      var state = game.newGame(tightLevel());
      final (placed, _) = game.placeFromTray(
        state,
        DieValue(3),
        const Position(1, 1),
      );
      state = placed;
      expect(state.trayCount(DieValue(3)), 0);

      final (next, result) = game.placeHint(
        state,
        const Position(1, 0),
        DieValue(3),
      );

      expect(result, isA<Hinted>());
      expect((result as Hinted).returned, const Position(1, 1));
      expect(next.dieAt(const Position(1, 0))?.isHint, isTrue);
      expect(next.dieAt(const Position(1, 1)), isNull);
    });

    test('a level with no free cell refuses a hint', () {
      final game = engine();
      var state = game.newGame(tightLevel());
      for (final position in tightLevel().emptyPositions) {
        final (next, _) = game.placeFromTray(
          state,
          DieValue(tightLevel().solutionValue(position)),
          position,
        );
        state = next;
      }

      final (_, result) = game.placeHint(
        state,
        const Position(0, 0),
        DieValue(1),
      );

      expect(result, isA<Rejected>());
    });
  });

  group('clear decoys', () {
    test('the free allowance comes back in the result', () {
      final game = engine();
      final state = game.newGame(decoyLevel());

      final (next, result) = game.clearDecoys(state, useFreeAllowance: true);

      expect(result, isA<DecoysCleared>());
      expect((result as DecoysCleared).usedFreeAllowance, isTrue);
      expect(next.hasDecoys, isFalse);
      expect(next.trayCount(DieValue(6), isDecoy: true), 0);
    });

    test('a paid use reports the flag as false', () {
      final game = engine();
      final state = game.newGame(decoyLevel());

      final (_, result) = game.clearDecoys(state);

      expect((result as DecoysCleared).usedFreeAllowance, isFalse);
    });

    test('clearing the decoys clears the undo history', () {
      final game = engine();
      var state = game.newGame(decoyLevel());
      final (placed, _) = game.placeFromTray(
        state,
        DieValue(1),
        const Position(1, 1),
      );
      state = placed;

      final (next, _) = game.clearDecoys(state, useFreeAllowance: true);

      expect(next.canUndo, isFalse);
    });
  });

  test('a hint die survives a state round trip', () {
    final game = engine();
    final (state, _) = game.placeHint(
      game.newGame(simple2()),
      const Position(0, 0),
      DieValue(1),
    );

    final copy = GameState.fromJson(state.toJson());

    expect(copy.dieAt(const Position(0, 0))?.isHint, isTrue);
    expect(copy.canUndo, isFalse);
  });
}
