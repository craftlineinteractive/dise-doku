import 'dart:math' show max;

import 'package:disedoku/features/levels/domain/difficulty_curve.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Iterable<LevelParams> levels(int from, int to) =>
      [for (var n = from; n <= to; n++) DifficultyCurve.paramsFor(n)];

  group('level 1', () {
    test('is one short row of three cells with a single placement', () {
      final params = DifficultyCurve.paramsFor(1);
      expect(params.rows, 1);
      expect(params.cols, 3);
      expect(params.dice, 3);
      expect(params.locked, 1);
      expect(params.par, 1);
      expect(params.moveLimit, isNull);
    });
  });

  group('moves', () {
    test('levels 1 to 12 have no move budget', () {
      for (final params in levels(1, 12)) {
        expect(params.isUnlimitedMoves, isTrue, reason: '${params.levelNumber}');
      }
    });

    test('level 13 and up get a budget above par', () {
      for (final params in levels(13, 2000)) {
        expect(params.moveLimit, isNotNull, reason: '${params.levelNumber}');
        expect(
          params.moveLimit!,
          greaterThan(params.par),
          reason: '${params.levelNumber}',
        );
      }
    });

    test('the budget tightens as levels go up', () {
      final early = DifficultyCurve.paramsFor(14).moveLimit!;
      final late = DifficultyCurve.paramsFor(1000).moveLimit!;
      expect(late, lessThanOrEqualTo(early));
    });
  });

  group('the sawtooth', () {
    test('every fifth level is a peak above the four before it', () {
      for (var n = 5; n <= 500; n += 5) {
        final peak = DifficultyCurve.paramsFor(n).par;
        final before = levels(n - 4, n - 1).map((p) => p.par).reduce(max);
        expect(peak, greaterThan(before), reason: 'level $n');
      }
    });

    test('the level after a peak drops back down', () {
      for (var n = 5; n <= 500; n += 5) {
        expect(
          DifficultyCurve.paramsFor(n + 1).par,
          lessThan(DifficultyCurve.paramsFor(n).par),
          reason: 'level ${n + 1}',
        );
      }
    });

    test('no peak asks for more than five placements', () {
      for (var n = 5; n <= 2000; n += 5) {
        expect(
          DifficultyCurve.paramsFor(n).par,
          lessThanOrEqualTo(DifficultyCurve.maxPar),
        );
      }
    });

    test('normal levels use three or four placements after level 30', () {
      for (var n = 31; n <= 2000; n++) {
        if (n % 5 == 0) continue;
        expect(DifficultyCurve.paramsFor(n).par, inInclusiveRange(3, 4));
      }
    });
  });

  group('the board', () {
    test('holds the filled cells plus empty boxes', () {
      for (final params in levels(1, 2000)) {
        expect(params.dice, params.filled + params.emptyCells);
        expect(params.emptyCells, greaterThan(0), reason: '${params.levelNumber}');
        expect(params.holes, greaterThanOrEqualTo(0));
        expect(params.rows, greaterThanOrEqualTo(1));
        expect(params.cols, greaterThanOrEqualTo(1));
        expect(params.rows, lessThanOrEqualTo(5));
        expect(params.cols, lessThanOrEqualTo(5));
      }
    });

    test('levels 1 to 4 keep filled cells at or under 70%', () {
      for (final params in levels(1, 4)) {
        expect(
          params.filledRatio,
          lessThanOrEqualTo(0.70),
          reason: '${params.levelNumber}',
        );
      }
    });

    test('level 31 and up keep filled cells at or under 55%', () {
      for (final params in levels(31, 2000)) {
        expect(
          params.filledRatio,
          lessThanOrEqualTo(0.55),
          reason: '${params.levelNumber}',
        );
      }
    });

    test('givens are 50 to 60% of the filled cells up to level 30', () {
      for (final params in levels(1, 30)) {
        expect(
          params.lockedRatio,
          inInclusiveRange(0.49, 0.61),
          reason: '${params.levelNumber}',
        );
      }
    });

    test('givens are 35 to 45% of the filled cells later', () {
      for (final params in levels(31, 2000)) {
        expect(
          params.lockedRatio,
          inInclusiveRange(0.34, 0.46),
          reason: '${params.levelNumber}',
        );
      }
    });
  });

  group('clues and tray', () {
    test('new levels carry no decoys', () {
      for (final params in levels(1, 2000)) {
        expect(params.decoys, 0);
      }
    });

    test('a hidden clue appears only from level 31 and in one level of four',
        () {
      for (final params in levels(1, 30)) {
        expect(params.hiddenClues, 0);
      }
      final hidden = [for (final params in levels(31, 60)) params.hiddenClues];
      expect(hidden.reduce((a, b) => a + b), 8);
      expect(hidden.every((value) => value <= 1), isTrue);
    });

    test('big faces are rare and only after level 10', () {
      for (final params in levels(1, 10)) {
        expect(params.maxValue, lessThanOrEqualTo(4));
      }
      expect(DifficultyCurve.paramsFor(100).maxValue, greaterThanOrEqualTo(5));
    });
  });

  group('relaxed params', () {
    test('drop the hidden clues and keep the par', () {
      final params = DifficultyCurve.paramsFor(32);
      final relaxed = params.relaxed();
      expect(relaxed.hiddenClues, 0);
      expect(relaxed.decoys, 0);
      expect(relaxed.par, params.par);
      expect(relaxed.levelNumber, params.levelNumber);
      expect(relaxed.dice, lessThanOrEqualTo(params.dice));
    });

    test('never go under one placement and two cells', () {
      final params = DifficultyCurve.paramsFor(1).relaxed();
      expect(params.par, 1);
      expect(params.dice, greaterThanOrEqualTo(2));
    });
  });

  test('is deterministic', () {
    for (var n = 1; n <= 50; n++) {
      expect(DifficultyCurve.paramsFor(n), DifficultyCurve.paramsFor(n));
    }
    expect(DifficultyCurve.paramsFor(0), DifficultyCurve.paramsFor(1));
  });
}
