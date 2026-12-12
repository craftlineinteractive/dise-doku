import 'package:disedoku/features/game/data/sample_levels.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'level_fixtures.dart';

/// A small valid level to break on purpose.
LevelDefinition base() => levelFrom(
  id: 'base',
  rows: const ['12', '34'],
  clues: const [(ClueSide.left, 0), (ClueSide.top, 0)],
);

void main() {
  group('validate accepts good levels', () {
    test('the fixtures pass', () {
      // Rules v2 wants one spare die on a limited stack, so these fixtures keep
      // one; the plain fixtures above use exact counts on purpose.
      expect(
        levelFrom(rows: const ['12', '34'], spare: 1).validate,
        returnsNormally,
      );
      expect(
        levelFrom(rows: const ['a2', '34'], spare: 1).validate,
        returnsNormally,
      );
      expect(
        levelFrom(rows: const ['.2', '34'], spare: 1).validate,
        returnsNormally,
      );
      expect(
        levelFrom(rows: const ['12', '34'], spare: 1, decoys: const {6: 2})
            .validate,
        returnsNormally,
      );
    });

    test('every sample passes', () {
      for (final level in SampleLevels.all) {
        expect(level.validate, returnsNormally, reason: level.id);
      }
    });

    test('grid and line helpers', () {
      final level = holey();
      expect(level.grid, hasLength(4));
      expect(level.grid.first.isHole, isTrue);
      expect(level.playablePositions, hasLength(3));
      expect(level.emptyPositions, hasLength(3));
      expect(level.linePositions(ClueSide.left, 0), const [Position(0, 1)]);
      expect(
        level.linePositions(ClueSide.top, 0),
        const [Position(1, 0)],
      );
      // Out of range lines give an empty list, never a crash.
      expect(level.linePositions(ClueSide.left, 9), isEmpty);
      expect(level.linePositions(ClueSide.top, -1), isEmpty);
      expect(level.isHole(const Position(0, 0)), isTrue);
      expect(level.isInside(const Position(2, 0)), isFalse);
      expect(level.solutionValue(const Position(0, 0)), 0);
      expect(level.trayCount(DieValue.two), 2);
    });
  });

  group('validate rejects bad levels', () {
    void expectError(LevelDefinition level, String fragment) {
      expect(
        () => level.validate(),
        throwsA(
          isA<LevelException>().having(
            (error) => error.message,
            'message',
            contains(fragment),
          ),
        ),
      );
    }

    test('an empty id', () {
      expectError(
        LevelDefinition(
          id: ' ',
          rows: 1,
          cols: 1,
          clues: const [
            Clue(
              id: 'left-0',
              side: ClueSide.left,
              lineIndex: 0,
              constraint: SumConstraint(1),
            ),
          ],
          tray: const [TrayStack(value: DieValue.one, count: 1)],
          moveLimit: 2,
          parMoves: 1,
          solution: {Position(0, 0): 1},
        ),
        'id is empty',
      );
    });

    test('a clue on a row that does not exist', () {
      expectError(
        levelFrom(
          rows: const ['12', '34'],
          clues: const [(ClueSide.left, 5)],
        ),
        'left lines are 0 to 1',
      );
    });

    test('a column clue out of range', () {
      expectError(
        levelFrom(
          rows: const ['12', '34'],
          clues: const [(ClueSide.top, 9)],
        ),
        'top lines are 0 to 1',
      );
    });

    test('a clue on a line that is all holes', () {
      expectError(
        levelFrom(
          rows: const ['..', '34'],
          clues: const [(ClueSide.left, 0), (ClueSide.top, 0)],
        ),
        'sits on a line with no cells',
      );
    });

    test('the same clue id twice', () {
      expectError(
        LevelDefinition(
          id: 'dupe',
          rows: 1,
          cols: 2,
          clues: const [
            Clue(
              id: 'same',
              side: ClueSide.left,
              lineIndex: 0,
              constraint: SumConstraint(3),
            ),
            Clue(
              id: 'same',
              side: ClueSide.top,
              lineIndex: 0,
              constraint: SumConstraint(1),
            ),
          ],
          tray: const [
            TrayStack(value: DieValue.one, count: 1),
            TrayStack(value: DieValue.two, count: 1),
          ],
          moveLimit: 3,
          parMoves: 2,
          solution: {Position(0, 0): 1, Position(0, 1): 2},
        ),
        'duplicate clue id',
      );
    });

    test('a hole outside the grid', () {
      expectError(
        LevelDefinition(
          id: 'hole',
          rows: 1,
          cols: 1,
          holes: {Position(4, 4)},
          clues: const [],
          tray: const [TrayStack(value: DieValue.one, count: 1)],
          moveLimit: 2,
          parMoves: 1,
          solution: {Position(0, 0): 1},
        ),
        'outside the',
      );
    });

    test('a locked die on a hole', () {
      expectError(
        LevelDefinition(
          id: 'locked-hole',
          rows: 1,
          cols: 1,
          holes: {Position(0, 0)},
          lockedDice: {
            Position(0, 0): PlacedDie(value: DieValue.one, isLocked: true),
          },
          clues: const [],
          tray: const [],
          moveLimit: 2,
          parMoves: 0,
          solution: const {},
        ),
        'sits on a hole',
      );
    });

    test('a locked die not flagged as locked', () {
      expectError(
        LevelDefinition(
          id: 'not-locked',
          rows: 1,
          cols: 1,
          lockedDice: {Position(0, 0): PlacedDie(value: DieValue.one)},
          clues: const [],
          tray: const [],
          moveLimit: 2,
          parMoves: 0,
          solution: const {},
        ),
        'is not marked as locked',
      );
    });

    test('no solution', () {
      expectError(
        LevelDefinition(
          id: 'empty-solution',
          rows: 1,
          cols: 1,
          clues: const [],
          tray: const [TrayStack(value: DieValue.one, count: 1)],
          moveLimit: 2,
          parMoves: 1,
        ),
        'solution is empty',
      );
    });

    test('a cell with no clue on either line (R5)', () {
      final level = LevelDefinition(
        id: 'invisible-cell',
        rows: 2,
        cols: 2,
        clues: const [
          Clue(
            id: 'row-0',
            side: ClueSide.left,
            lineIndex: 0,
            constraint: SumConstraint(3),
          ),
        ],
        tray: const [
          TrayStack(value: DieValue.one, count: 3),
          TrayStack(value: DieValue.two, count: 3),
        ],
        moveLimit: 3,
        parMoves: 1,
        solution: {Position(0, 0): 1, Position(0, 1): 2},
      );
      expectError(level, 'sits on no clued line');
    });

    test('a solution value outside 1 to 6', () {
      final level = LevelDefinition(
        id: 'bad-value',
        rows: 1,
        cols: 1,
        clues: const [],
        tray: const [TrayStack(value: DieValue.one, count: 1)],
        moveLimit: 2,
        parMoves: 1,
        solution: {Position(0, 0): 7},
      );
      expectError(level, 'expected 1 to 6');
    });

    test('a solution on a hole', () {
      final level = LevelDefinition(
        id: 'solution-hole',
        rows: 1,
        cols: 2,
        holes: {Position(0, 0)},
        clues: const [],
        tray: const [TrayStack(value: DieValue.two, count: 1)],
        moveLimit: 2,
        parMoves: 1,
        solution: {Position(0, 0): 1, Position(0, 1): 2},
      );
      expectError(level, 'sits on a hole');
    });

    test('a solution on a locked given', () {
      final level = LevelDefinition(
        id: 'solution-locked',
        rows: 1,
        cols: 1,
        lockedDice: {
          Position(0, 0): PlacedDie(value: DieValue.one, isLocked: true),
        },
        clues: const [],
        tray: const [],
        moveLimit: 2,
        parMoves: 0,
        solution: {Position(0, 0): 1},
      );
      expectError(level, 'is a locked given');
    });

    test('a tray that cannot feed the solution', () {
      final level = LevelDefinition(
        id: 'small-tray',
        rows: 1,
        cols: 2,
        clues: const [],
        tray: const [TrayStack(value: DieValue.one, count: 1)],
        moveLimit: 3,
        parMoves: 2,
        solution: {Position(0, 0): 1, Position(0, 1): 5},
      );
      expectError(level, 'which the tray cannot give');
    });

    test('par above the move limit', () {
      expectError(
        levelFrom(
          rows: const ['12', '34'],
          clues: const [(ClueSide.left, 0)],
          moveLimit: 2,
          parMoves: 5,
        ),
        'parMoves must be 0 to moveLimit',
      );
    });

    test('a clue the solution does not satisfy', () {
      final level = LevelDefinition(
        id: 'bad-clue',
        rows: 1,
        cols: 2,
        clues: const [
          Clue(
            id: 'left-0',
            side: ClueSide.left,
            lineIndex: 0,
            constraint: SumConstraint(99),
          ),
        ],
        tray: const [
          TrayStack(value: DieValue.one, count: 1),
          TrayStack(value: DieValue.two, count: 1),
        ],
        moveLimit: 3,
        parMoves: 2,
        solution: {Position(0, 0): 1, Position(0, 1): 2},
      );
      expectError(level, 'is not solved by the solution');
    });

    test('duplicate tray stacks and negative counts', () {
      final level = LevelDefinition(
        id: 'tray',
        rows: 1,
        cols: 1,
        clues: const [],
        tray: const [
          TrayStack(value: DieValue.one, count: 1),
          TrayStack(value: DieValue.one, count: 2),
          TrayStack(value: DieValue.two, count: -1),
        ],
        moveLimit: 2,
        parMoves: 1,
        solution: {Position(0, 0): 1},
      );
      expectError(level, 'duplicate tray stack');
      expect(
        () => level.validate(),
        throwsA(
          isA<LevelException>().having(
            (error) => error.message,
            'message',
            contains('negative count'),
          ),
        ),
      );
    });

    test('a zero move limit', () {
      expectError(
        LevelDefinition(
          id: 'no-moves',
          rows: 1,
          cols: 1,
          clues: const [],
          tray: const [TrayStack(value: DieValue.one, count: 1)],
          moveLimit: 0,
          parMoves: 0,
          solution: {Position(0, 0): 1},
        ),
        'moveLimit must be at least 1',
      );
    });

    test('a grid without rows or columns', () {
      expectError(
        LevelDefinition(
          id: 'flat',
          rows: 0,
          cols: 3,
          clues: const [],
          tray: const [],
          moveLimit: 1,
          parMoves: 0,
          solution: {Position(0, 0): 1},
        ),
        'at least 1',
      );
    });

    test('the level exception prints its reason', () {
      const error = LevelException('bad level');
      expect(error.toString(), contains('bad level'));
    });
  });
}
