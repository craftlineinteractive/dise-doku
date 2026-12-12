import 'package:disedoku/features/game/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Position', () {
    test('compares by row then column', () {
      final positions = [
        const Position(1, 0),
        const Position(0, 2),
        const Position(0, 1),
      ]..sort();
      expect(positions, const [
        Position(0, 1),
        Position(0, 2),
        Position(1, 0),
      ]);
    });

    test('checks the grid bounds', () {
      expect(const Position(0, 0).isInside(2, 2), isTrue);
      expect(const Position(1, 1).isInside(2, 2), isTrue);
      expect(const Position(2, 0).isInside(2, 2), isFalse);
      expect(const Position(-1, 0).isInside(2, 2), isFalse);
      expect(const Position(0, 3).isInside(2, 2), isFalse);
    });

    test('round trips through JSON', () {
      const position = Position(3, 5);
      expect(Position.fromJson(position.toJson()), position);
    });

    test('rejects bad JSON', () {
      expect(
        () => Position.fromJson(const {'row': '1', 'col': 2}),
        throwsFormatException,
      );
    });

    test('formats for logs', () {
      expect(const Position(2, 3).toString(), '(2, 3)');
    });
  });

  group('DieValue', () {
    test('accepts 1 to 6', () {
      for (var value = 1; value <= 6; value++) {
        expect(DieValue(value).value, value);
      }
      expect(DieValue.all, hasLength(6));
      expect(DieValue.all.first, DieValue.one);
      expect(DieValue.all.last, DieValue.six);
    });

    test('throws outside 1 to 6', () {
      expect(() => DieValue(0), throwsArgumentError);
      expect(() => DieValue(7), throwsArgumentError);
      expect(() => DieValue(-3), throwsArgumentError);
    });

    test('sorts by face', () {
      final values = [DieValue.six, DieValue.two, DieValue.four]..sort();
      expect(values, [DieValue.two, DieValue.four, DieValue.six]);
    });

    test('round trips through JSON', () {
      expect(DieValue.fromJson(DieValue.four.toJson()), DieValue.four);
      expect(() => DieValue.fromJson('4'), throwsFormatException);
      expect(() => DieValue.fromJson(9), throwsArgumentError);
    });

    test('prints as its face', () {
      expect(DieValue.five.toString(), '5');
    });
  });

  group('PlacedDie and TrayStack', () {
    test('round trip through JSON', () {
      const die = PlacedDie(value: DieValue.four, isLocked: true);
      expect(PlacedDie.fromJson(die.toJson()), die);
      expect(die.copyWith(isDecoy: true).isDecoy, isTrue);

      const stack = TrayStack(value: DieValue.two, count: 3, isDecoy: true);
      expect(TrayStack.fromJson(stack.toJson()), stack);
      expect(stack.withCount(1).count, 1);
      expect(stack.isEmpty, isFalse);
      expect(stack.withCount(0).isEmpty, isTrue);
    });
  });

  group('Cell and Clue', () {
    test('cell marks holes', () {
      const cell = Cell(position: Position(0, 0), isHole: true);
      expect(cell.isPlayable, isFalse);
      expect(Cell.fromJson(cell.toJson()), cell);
      expect(const Cell(position: Position(0, 1)).isPlayable, isTrue);
    });

    test('clue side knows its axis', () {
      expect(ClueSide.left.isRow, isTrue);
      expect(ClueSide.right.isRow, isTrue);
      expect(ClueSide.top.isColumn, isTrue);
      expect(ClueSide.bottom.isColumn, isTrue);
      expect(ClueSide.top.isRow, isFalse);
    });

    test('sum constraint only accepts its own target', () {
      const constraint = SumConstraint(7);
      expect(constraint.isSatisfied(const [3, 4]), isTrue);
      expect(constraint.isSatisfied(const [1, 6]), isTrue);
      expect(constraint.isSatisfied(const [3, 3]), isFalse);
      expect(constraint.isSatisfied(const []), isFalse);
      expect(constraint.displayTarget, 7);
      expect(constraint.typeName, SumConstraint.sumType);
      expect(constraint, const SumConstraint(7));
      expect(constraint, isNot(const SumConstraint(8)));
    });

    test('clue round trips and rejects bad sides', () {
      const clue = Clue(
        id: 'top-1',
        side: ClueSide.top,
        lineIndex: 1,
        constraint: SumConstraint(12),
        isHidden: true,
      );
      expect(Clue.fromJson(clue.toJson()), clue);
      expect(clue.target, 12);
      expect(clue.copyWith(isHidden: false).isHidden, isFalse);
      expect(
        () => Clue.fromJson(const {
          'id': 'x',
          'side': 'middle',
          'lineIndex': 0,
          'constraint': {'type': 'sum', 'target': 1},
        }),
        throwsFormatException,
      );
    });

    test('unknown constraint types are refused', () {
      expect(
        () => LineConstraint.fromJson(const {'type': 'colour'}),
        throwsFormatException,
      );
      expect(
        () => LineConstraint.fromJson(const {'type': 'sum', 'target': '4'}),
        throwsFormatException,
      );
    });

    test('validates die values in a list', () {
      expect(areValidDieValues(const [1, 6, 3]), isTrue);
      expect(areValidDieValues(const [0]), isFalse);
      expect(areValidDieValues(const [7]), isFalse);
    });
  });

  group('LevelScore', () {
    test('gives three stars up to par plus three', () {
      expect(LevelScore.stars(movesUsed: 10, parMoves: 10), 3);
      expect(LevelScore.stars(movesUsed: 8, parMoves: 10), 3);
      expect(LevelScore.stars(movesUsed: 13, parMoves: 10), 3);
    });

    test('gives two stars up to ceil(par * 1.6) + 2', () {
      expect(LevelScore.stars(movesUsed: 14, parMoves: 10), 2);
      expect(LevelScore.stars(movesUsed: 18, parMoves: 10), 2);
      expect(LevelScore.stars(movesUsed: 6, parMoves: 2), 2);
    });

    test('gives one star past that', () {
      expect(LevelScore.stars(movesUsed: 19, parMoves: 10), 1);
      expect(LevelScore.stars(movesUsed: 30, parMoves: 10), 1);
    });

    test('par of zero is always three stars', () {
      expect(LevelScore.stars(movesUsed: 3, parMoves: 0), 3);
      expect(LevelScore.stars(movesUsed: 9, parMoves: 0), 1);
    });

    test('coins follow the stars', () {
      expect(LevelScore.coins(stars: 3), 80);
      expect(LevelScore.coins(stars: 2), 60);
      expect(LevelScore.coins(stars: 1), 40);
      expect(LevelScore.coins(stars: 0), 40);
      expect(LevelScore.coins(stars: 9), 80);
    });
  });
}
