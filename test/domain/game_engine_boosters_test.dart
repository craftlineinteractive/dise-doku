import 'package:disedoku/features/game/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'level_fixtures.dart';

void main() {
  const engine = GameEngine();

  group('hint', () {
    test('points at a solution value the tray still holds', () {
      final state = engine.newGame(simple2());
      final (next, result) = engine.hint(state);

      expect(result, const Hinted(Position(0, 0), DieValue.one));
      expect(identical(next, state), isTrue, reason: 'a hint changes nothing');
    });

    test('skips cells that are already filled', () {
      var state = engine.newGame(simple2());
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      state = engine.placeFromTray(state, DieValue.two, const Position(0, 1)).$1;

      expect(engine.hint(state).$2, const Hinted(Position(1, 0), DieValue.three));
    });

    test('skips a face the tray no longer holds', () {
      var state = engine.newGame(simple2());
      // The only 1 goes to the wrong cell.
      state = engine.placeFromTray(state, DieValue.one, const Position(1, 1)).$1;
      final (_, result) = engine.hint(state);
      expect(result, const Hinted(Position(0, 1), DieValue.two));
    });

    test('reports no hint when the tray is empty', () {
      final state = engine.newGame(simple2()).copyWith(tray: const []);
      expect(engine.hint(state).$2, const Rejected(RejectReason.noHintAvailable));
    });

    test('refuses once the level is won', () {
      final state = solve(engine, tinyWin());
      expect(engine.hint(state).$2, const Rejected(RejectReason.gameOver));
    });

    test('stays correct on a staggered board', () {
      final level = levelFrom(
        id: 'stagger',
        rows: const ['.1', '23'],
        clues: const [(ClueSide.left, 0)],
      );
      final (_, result) = engine.hint(engine.newGame(level));
      expect(result, const Hinted(Position(0, 1), DieValue.one));
    });
  });

  group('clearDecoys', () {
    test('removes decoys from the board and the tray', () {
      var state = engine.newGame(decoyLevel());
      state = engine
          .placeFromTray(state, DieValue.six, const Position(0, 0), isDecoy: true)
          .$1;
      expect(state.trayCount(DieValue.six, isDecoy: true), 1);

      final (next, result) = engine.clearDecoys(state);

      expect(result, const DecoysCleared(2));
      expect(next.dice, isEmpty);
      expect(next.trayCount(DieValue.six, isDecoy: true), 0);
      expect(next.hasDecoys, isFalse);
      expect(next.movesUsed, state.movesUsed, reason: 'a booster is free');
      expect(engine.evaluate(next).first.current, 0);
    });

    test('reports when there is nothing to clear', () {
      final state = engine.newGame(simple2());
      expect(engine.clearDecoys(state).$2, const Rejected(RejectReason.noDecoys));
    });

    test('refuses once the level is won', () {
      final state = solve(engine, tinyWin());
      expect(engine.clearDecoys(state).$2, const Rejected(RejectReason.gameOver));
    });

    test('a cleared decoy stays gone when a new action follows', () {
      var state = engine.newGame(decoyLevel());
      state = engine
          .placeFromTray(state, DieValue.six, const Position(1, 0), isDecoy: true)
          .$1;
      state = engine.clearDecoys(state).$1;
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      expect(state.dice, hasLength(1));
      expect(state.dieAt(const Position(1, 0)), isNull);
    });
  });

  group('reveal', () {
    test('reveals one hidden clue', () {
      final state = engine.newGame(hiddenLevel());
      final (next, result) = engine.reveal(state);

      expect(result, const Revealed(['left-0']));
      expect(next.revealedClueIds, {'left-0'});
      expect(next.movesUsed, 0);
      final first = engine.evaluate(next).first;
      expect(first.isHidden, isFalse);
      expect(first.current, 0);
    });

    test('reveals the clue the caller names', () {
      final state = engine.newGame(hiddenLevel());
      final (next, result) = engine.reveal(state, clueId: 'top-0');
      expect(result, const Revealed(['top-0']));
      expect(next.revealedClueIds, {'top-0'});
    });

    test('reveals every hidden clue with the rule on', () {
      const all = GameEngine(rules: RuleSet(revealAllHidden: true));
      final state = all.newGame(hiddenLevel());
      final (next, result) = all.reveal(state);
      expect(result, const Revealed(['left-0', 'top-0']));
      expect(next.revealedClueIds, {'left-0', 'top-0'});
      expect(all.evaluate(next).every((status) => !status.isHidden), isTrue);
    });

    test('the last hidden clue is revealed the same way', () {
      var state = engine.newGame(hiddenLevel());
      state = engine.reveal(state).$1;
      final (next, result) = engine.reveal(state);
      expect(result, const Revealed(['top-0']));
      expect(next.revealedClueIds, hasLength(2));
    });

    test('reports nothing hidden', () {
      final state = engine.newGame(simple2());
      expect(engine.reveal(state).$2, const Rejected(RejectReason.nothingHidden));
    });

    test('reports an unknown clue id', () {
      final state = engine.newGame(hiddenLevel());
      expect(
        engine.reveal(state, clueId: 'nope').$2,
        const Rejected(RejectReason.unknownClue),
      );
    });

    test('does not reveal the same clue twice', () {
      var state = engine.newGame(hiddenLevel());
      state = engine.reveal(state, clueId: 'left-0').$1;
      expect(
        engine.reveal(state, clueId: 'left-0').$2,
        const Rejected(RejectReason.unknownClue),
      );
    });
  });
}
