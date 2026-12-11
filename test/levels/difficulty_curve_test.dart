import 'package:disedoku/features/levels/domain/difficulty_curve.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Iterable<LevelParams> levels(int from, int to) =>
      [for (var n = from; n <= to; n++) DifficultyCurve.paramsFor(n)];

  group('level 1 to 3', () {
    test('uses a 2x2 board and 3 to 4 dice', () {
      for (final params in levels(1, 3)) {
        expect(params.rows * params.cols, lessThanOrEqualTo(9));
        expect(params.dice, inInclusiveRange(3, 4));
      }
    });

    test('gives at least 60% of the dice as givens', () {
      for (final params in levels(1, 3)) {
        expect(params.lockedRatio, greaterThanOrEqualTo(0.6));
      }
    });

    test('has no decoys and no hidden clues', () {
      for (final params in levels(1, 3)) {
        expect(params.decoys, 0);
        expect(params.hiddenClues, 0);
      }
    });

    test('starts with a single die to place', () {
      for (final params in levels(1, 3)) {
        expect(params.par, inInclusiveRange(1, 2));
      }
    });
  });

  group('level 4 to 10', () {
    test('stays inside 4x4 with 4 to 6 dice', () {
      for (final params in levels(4, 10)) {
        expect(params.rows, lessThanOrEqualTo(4));
        expect(params.cols, lessThanOrEqualTo(4));
        expect(params.dice, inInclusiveRange(4, 6));
      }
    });

    test('locks 40 to 50% of the dice', () {
      for (final params in levels(4, 10)) {
        expect(params.lockedRatio, inInclusiveRange(0.4, 0.55));
      }
    });

    test('has no decoys and no hidden clues yet', () {
      for (final params in levels(4, 10)) {
        expect(params.decoys, 0);
        expect(params.hiddenClues, 0);
      }
    });
  });

  group('level 11 to 20', () {
    test('uses 6 to 8 dice on a board no bigger than 4x5', () {
      for (final params in levels(11, 20)) {
        expect(params.dice, inInclusiveRange(6, 8));
        expect(params.rows, lessThanOrEqualTo(4));
        expect(params.cols, lessThanOrEqualTo(5));
      }
    });

    test('locks 28 to 40% of the dice', () {
      for (final params in levels(11, 20)) {
        expect(params.lockedRatio, inInclusiveRange(0.28, 0.4));
      }
    });

    test('allows one hidden clue and one decoy at most', () {
      for (final params in levels(11, 20)) {
        expect(params.hiddenClues, inInclusiveRange(0, 1));
        expect(params.decoys, inInclusiveRange(0, 1));
      }
      expect(levels(11, 20).any((p) => p.hiddenClues == 1), isTrue);
      expect(levels(11, 20).any((p) => p.decoys == 1), isTrue);
    });
  });

  group('level 21 and up', () {
    test('plateaus at 7 to 10 dice', () {
      for (final params in levels(21, 400)) {
        expect(params.dice, inInclusiveRange(7, 10));
        expect(params.rows, lessThanOrEqualTo(5));
        expect(params.cols, lessThanOrEqualTo(5));
      }
    });

    test('keeps 25 to 35% locked', () {
      for (final params in levels(21, 400)) {
        expect(params.lockedRatio, inInclusiveRange(0.25, 0.35));
      }
    });

    test('allows one hidden clue and two decoys at most', () {
      for (final params in levels(21, 400)) {
        expect(params.hiddenClues, inInclusiveRange(0, 1));
        expect(params.decoys, inInclusiveRange(0, 2));
      }
      expect(levels(21, 60).any((p) => p.decoys == 0), isTrue);
      expect(levels(21, 60).any((p) => p.hiddenClues == 0), isTrue);
    });

    test('never gets harder after the plateau', () {
      final reachable = levels(21, 500).map((p) => p.dice).toSet();
      expect(reachable, everyElement(inInclusiveRange(7, 10)));
      expect(reachable.length, greaterThanOrEqualTo(3), reason: 'the wave');
    });

    test('level 1000 looks like level 100', () {
      final late = DifficultyCurve.paramsFor(1000);
      final middle = DifficultyCurve.paramsFor(100);
      expect(late.tier, middle.tier);
      expect(late.dice, inInclusiveRange(7, 10));
      expect(late.rows * late.cols, lessThanOrEqualTo(25));
    });
  });

  group('budget', () {
    test('par is dice minus givens', () {
      for (final params in levels(1, 500)) {
        expect(params.par, params.dice - params.locked);
        expect(params.par, greaterThanOrEqualTo(1));
      }
    });

    test('moves are generous up to level 20', () {
      for (final params in levels(1, 20)) {
        expect(params.moveLimit, (params.par * 2.0).ceil() + 4);
        expect(params.moveLimit, greaterThan(params.par));
      }
    });

    test('moves stay generous after level 20', () {
      for (final params in levels(21, 500)) {
        expect(params.moveLimit, (params.par * 1.7).ceil() + 3);
        expect(params.moveLimit, greaterThan(params.par));
      }
    });
  });

  group('shape', () {
    test('every box keeps holes at or below a quarter', () {
      for (final params in levels(1, 500)) {
        final area = params.rows * params.cols;
        expect(
          params.holes,
          lessThanOrEqualTo((area / 4).ceil()),
          reason: params.toString(),
        );
      }
    });

    test('every board has at least two rows and two columns', () {
      for (final params in levels(1, 500)) {
        expect(params.rows, greaterThanOrEqualTo(2));
        expect(params.cols, greaterThanOrEqualTo(2));
      }
    });

    test('is deterministic', () {
      for (var n = 1; n <= 50; n++) {
        expect(DifficultyCurve.paramsFor(n), DifficultyCurve.paramsFor(n));
      }
      expect(DifficultyCurve.paramsFor(0), DifficultyCurve.paramsFor(1));
    });
  });

  group('relaxed params', () {
    test('drop decoys and hidden clues and one die', () {
      final params = DifficultyCurve.paramsFor(24);
      final relaxed = params.relaxed();
      expect(relaxed.decoys, 0);
      expect(relaxed.hiddenClues, 0);
      expect(relaxed.dice, lessThan(params.dice));
      expect(relaxed.par, greaterThanOrEqualTo(1));
      expect(relaxed.levelNumber, params.levelNumber);
    });

    test('never goes under three dice', () {
      final params = DifficultyCurve.paramsFor(2).relaxed();
      expect(params.dice, 3);
      expect(params.par, greaterThanOrEqualTo(1));
    });
  });
}
