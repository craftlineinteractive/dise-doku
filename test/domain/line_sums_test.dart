import 'package:disedoku/features/game/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'level_fixtures.dart';

void main() {
  group('LineSums', () {
    test('sums every row and column in one pass', () {
      final level = levelFrom(
        id: 'sums',
        rows: const ['12', '34'],
        clues: const [(ClueSide.left, 0)],
      );
      final sums = LineSums.of(level, {
        const Position(0, 0): const PlacedDie(value: DieValue.one),
        const Position(0, 1): const PlacedDie(value: DieValue.two),
        const Position(1, 1): const PlacedDie(value: DieValue.four),
      });

      expect(sums.rowSum(0), 3);
      expect(sums.rowSum(1), 4);
      expect(sums.columnSum(0), 1);
      expect(sums.columnSum(1), 6);
      expect(sums.sumFor(ClueSide.left, 0), 3);
      expect(sums.sumFor(ClueSide.right, 1), 4);
      expect(sums.sumFor(ClueSide.top, 1), 6);
      expect(sums.sumFor(ClueSide.bottom, 0), 1);
      expect(sums.total, 7);
      expect(sums.rows, 2);
      expect(sums.cols, 2);
    });

    test('a hole simply has no die', () {
      final level = holey();
      final sums = LineSums.of(level, {
        const Position(1, 1): const PlacedDie(value: DieValue.six),
      });
      expect(sums.rowSum(0), 0);
      expect(sums.columnSum(0), 0);
      expect(sums.total, 6);
    });

    test('decoys can be left out', () {
      final level = decoyLevel();
      final dice = {
        const Position(0, 0): const PlacedDie(value: DieValue.one),
        const Position(1, 1): const PlacedDie(value: DieValue.six, isDecoy: true),
      };
      expect(LineSums.of(level, dice).total, 7);
      expect(LineSums.of(level, dice, countDecoys: false).total, 1);
    });

    test('a delta touches only the lines that changed', () {
      final level = levelFrom(
        id: 'delta',
        rows: const ['123', '456', '123'],
        clues: const [(ClueSide.left, 0)],
      );
      final start = {
        const Position(0, 0): const PlacedDie(value: DieValue.one),
        const Position(2, 2): const PlacedDie(value: DieValue.three),
      };
      final before = LineSums.of(level, start);

      // Move the 1 from (0, 0) to (1, 2).
      final after = before.copyWithDelta(
        removed: const Position(0, 0),
        removedValue: 1,
        added: const Position(1, 2),
        addedValue: 1,
      );
      final rebuilt = LineSums.of(level, {
        const Position(1, 2): const PlacedDie(value: DieValue.one),
        const Position(2, 2): const PlacedDie(value: DieValue.three),
      });

      expect(after, rebuilt);
      expect(after.rowSum(0), 0);
      expect(after.rowSum(1), 1);
      expect(after.columnSum(2), 4);
      expect(after.total, before.total);
    });

    test('a delta outside the grid is ignored', () {
      final level = simple2();
      final sums = LineSums.of(level, const {});
      final after = sums.copyWithDelta(
        added: const Position(9, 9),
        addedValue: 4,
      );
      expect(after, sums);
    });

    test('equality and printing', () {
      final level = simple2();
      final dice = {
        const Position(0, 0): const PlacedDie(value: DieValue.two),
      };
      final a = LineSums.of(level, dice);
      final b = LineSums.of(level, dice);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.toString(), contains('LineSums'));
      expect(a, isNot(LineSums.of(level, const {})));
    });
  });
}
