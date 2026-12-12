import 'package:disedoku/features/game/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'level_fixtures.dart';

void main() {
  group('move costs', () {
    test('placing is free when the flag is off', () {
      const engine = GameEngine(rules: RuleSet(placementCostsMove: false));
      final (next, _) = engine.placeFromTray(
        engine.newGame(simple2()),
        DieValue.one,
        const Position(0, 0),
      );
      expect(next.movesUsed, 0);
      expect(next.dieAt(const Position(0, 0)), isNotNull);
    });

    test('moving is free when the flag is off', () {
      const engine = GameEngine(rules: RuleSet(moveCostsMove: false));
      var state = engine.newGame(simple2());
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      final (next, _) =
          engine.moveDie(state, const Position(0, 0), const Position(1, 1));
      expect(next.movesUsed, state.movesUsed);
    });

    test('removing is free when the flag is off', () {
      const engine = GameEngine(rules: RuleSet(removalCostsMove: false));
      var state = engine.newGame(simple2());
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      final before = state.movesUsed;
      final (next, _) = engine.removeToTray(state, const Position(0, 0));
      expect(next.movesUsed, before);
    });

    test('undo keeps the moves when the refund is off', () {
      const engine = GameEngine(rules: RuleSet(undoRefundsMove: false));
      var state = engine.newGame(simple2());
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      final (next, result) = engine.undo(state);
      expect(result, const Undone(movesRestored: 0));
      expect(next.movesUsed, 1);
      expect(next.dice, isEmpty);
    });
  });

  group('board rules', () {
    test('locked dice stay put by default', () {
      final state = engineDefault.newGame(lockedLevel());
      expect(
        engineDefault.moveDie(state, const Position(0, 0), const Position(1, 1)).$2,
        const Rejected(RejectReason.lockedDie),
      );
    });

    test('locked dice move when the flag is on', () {
      const engine = GameEngine(rules: RuleSet(lockedDiceCanMove: true));
      final (next, result) = engine.moveDie(
        engine.newGame(lockedLevel()),
        const Position(0, 0),
        const Position(1, 1),
      );
      expect(result, isA<Moved>());
      expect(next.dieAt(const Position(1, 1))?.isLocked, isTrue);
    });

    test('decoys are ignored when the flag is off', () {
      const engine = GameEngine(rules: RuleSet(decoysCountInSums: false));
      var state = engine.newGame(decoyLevel());
      state = engine
          .placeFromTray(state, DieValue.six, const Position(0, 0), isDecoy: true)
          .$1;
      final clue = engine.evaluate(state).firstWhere(
        (status) => status.clue.id == 'left-0',
      );
      expect(clue.current, 0);
    });

    test('no loss from an empty budget when the flag is off', () {
      const engine = GameEngine(rules: RuleSet(loseWhenMovesRunOut: false));
      // One cell and one move; the wrong face uses the budget without a win.
      final level = levelFrom(
        id: 'short',
        rows: const ['1.'],
        moveLimit: 1,
      );
      var state = engine.newGame(level);
      state = engine.placeFromTray(state, DieValue.two, const Position(0, 0)).$1;
      expect(state.movesLeft, 0);
      expect(state.status, GameStatus.playing);
      expect(
        engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$2,
        isA<Rejected>(),
      );
      expect(engine.isLost(state), isFalse);
    });

    test('an under-target line is red by default', () {
      var state = engineDefault.newGame(simple2());
      state = engineDefault
          .placeFromTray(state, DieValue.one, const Position(0, 0))
          .$1;
      final clues = engineDefault.evaluate(state);
      expect(clues.first.progress, ClueProgress.mismatch);
      expect(RuleSet.standard.underTargetShowsMismatch, isTrue);
    });

    test('an under-target line stays neutral when the flag is off', () {
      const engine = GameEngine(
        rules: RuleSet(underTargetShowsMismatch: false),
      );
      var state = engine.newGame(simple2());
      state =
          engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;

      expect(
        engine.evaluate(state).first.progress,
        ClueProgress.pending,
        reason: 'one of three is under target',
      );
    });

    test('an over-target line stays red when the flag is off', () {
      const engine = GameEngine(
        rules: RuleSet(underTargetShowsMismatch: false),
      );
      // Row 0 targets 2 (1 + 1), and a 3 does not belong there.
      final level = levelFrom(
        id: 'over',
        rows: const ['11', '33'],
        clues: const [(ClueSide.left, 0)],
      );
      var state = engine.newGame(level);
      state =
          engine.placeFromTray(state, DieValue.three, const Position(0, 0)).$1;

      final row = engine.evaluate(state).first;
      expect(row.current, 3);
      expect(row.target, 2);
      expect(row.progress, ClueProgress.mismatch);
    });

    test('the standard set is the default', () {
      expect(const GameEngine().rules, RuleSet.standard);
      expect(RuleSet.standard.undoRefundsMove, isTrue);
      expect(RuleSet.standard.removalCostsMove, isTrue);
      expect(RuleSet.standard.decoysCountInSums, isTrue);
      expect(RuleSet.standard.undoLimit, 200);
      expect(RuleSet.standard.underTargetShowsMismatch, isTrue);
    });

    test('copyWith replaces single flags', () {
      final changed = RuleSet.standard.copyWith(undoRefundsMove: false);
      expect(changed.undoRefundsMove, isFalse);
      expect(changed.placementCostsMove, isTrue);
      expect(changed, isNot(RuleSet.standard));
    });
  });
}

const engineDefault = GameEngine();
