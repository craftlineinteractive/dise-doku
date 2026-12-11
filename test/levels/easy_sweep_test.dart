import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/levels/domain/difficulty_curve.dart';
import 'package:disedoku/features/levels/domain/generator/level_generator.dart';
import 'package:disedoku/features/levels/domain/solver/difficulty_scorer.dart';
import 'package:disedoku/features/levels/domain/solver/level_solver.dart';
import 'package:flutter_test/flutter_test.dart';

/// Levels 1 to 2000, every promise the generator makes, checked once.
const generator = LevelGenerator();
const solver = LevelSolver();
const engine = GameEngine();

void main() {
  final levels = <int, LevelDefinition>{};
  final nodes = <int, int>{};

  setUpAll(() {
    for (var n = 1; n <= 2000; n++) {
      final level = generator.generate(n);
      levels[n] = level;
      nodes[n] = solver.solve(level).nodes;
    }
  });

  test('every level is valid', () {
    for (final level in levels.values) {
      expect(level.validate, returnsNormally, reason: level.id);
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('every level is solvable', () {
    for (final entry in levels.entries) {
      final result = solver.solve(entry.value);
      expect(result.hasSolution, isTrue, reason: entry.value.id);
      expect(result.solutionCount, lessThanOrEqualTo(12), reason: entry.value.id);
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('replaying the solution wins inside the move limit', () {
    for (final entry in levels.entries) {
      final level = entry.value;
      final solution = solver.solve(level).solutions.first;
      var state = engine.newGame(level);
      final positions = solution.keys.toList()..sort();
      for (final position in positions) {
        if (state.isOver) break;
        final (next, _) = engine.placeFromTray(
          state,
          DieValue(solution[position]!),
          position,
        );
        state = next;
      }
      expect(state.isWon, isTrue, reason: level.id);
      expect(state.movesUsed, lessThanOrEqualTo(level.moveLimit));
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('grid, dice and locked counts follow the curve', () {
    for (final entry in levels.entries) {
      final n = entry.key;
      final level = entry.value;
      final params = DifficultyCurve.paramsFor(n);
      final dice = level.playablePositions.length;
      final locked = level.lockedDice.length;

      expect(level.rows, lessThanOrEqualTo(5), reason: level.id);
      expect(level.cols, lessThanOrEqualTo(5), reason: level.id);
      expect(dice, params.dice, reason: level.id);
      expect(locked, params.locked, reason: level.id);

      if (n <= 3) {
        expect(dice, inInclusiveRange(3, 4), reason: level.id);
        expect(level.rows * level.cols, lessThanOrEqualTo(9));
        expect(locked / dice, greaterThanOrEqualTo(0.6));
      } else if (n <= 10) {
        expect(level.rows, lessThanOrEqualTo(4));
        expect(level.cols, lessThanOrEqualTo(4));
        expect(dice, inInclusiveRange(4, 6), reason: level.id);
        expect(locked / dice, inInclusiveRange(0.4, 0.55));
      } else if (n <= 20) {
        expect(level.rows, lessThanOrEqualTo(4));
        expect(level.cols, lessThanOrEqualTo(5));
        expect(dice, inInclusiveRange(6, 8), reason: level.id);
        expect(locked / dice, inInclusiveRange(0.28, 0.4));
      } else {
        expect(dice, inInclusiveRange(7, 10), reason: level.id);
        expect(locked / dice, inInclusiveRange(0.25, 0.35));
      }
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('decoys and hidden clues follow the curve', () {
    for (final entry in levels.entries) {
      final n = entry.key;
      final level = entry.value;
      final decoys = level.tray
          .where((stack) => stack.isDecoy)
          .fold(0, (sum, stack) => sum + stack.count);
      final hidden = level.clues.where((clue) => clue.isHidden).length;

      if (n < 11) {
        expect(decoys, 0, reason: level.id);
        expect(hidden, 0, reason: level.id);
      }
      expect(decoys, lessThanOrEqualTo(n < 11 ? 0 : 2), reason: level.id);
      expect(hidden, lessThanOrEqualTo(1), reason: level.id);
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('clues stay friendly', () {
    for (final entry in levels.entries) {
      var allSix = 0;
      for (final clue in entry.value.clues) {
        final target = clue.target!;
        expect(target, lessThanOrEqualTo(18), reason: entry.value.id);
        final cells = entry.value.linePositions(clue.side, clue.lineIndex);
        if (target == 6 * cells.length) allSix++;
      }
      expect(allSix, lessThanOrEqualTo(1), reason: entry.value.id);
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('every level has an obvious first step', () {
    for (var n = 1; n <= 2000; n++) {
      expect(
        LevelGenerator.hasObviousStep(levels[n]!),
        isTrue,
        reason: 'level $n',
      );
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('the search and the score stay easy', () {
    var worstScore = 0;
    var worstNodes = 0;
    for (final entry in levels.entries) {
      final n = entry.key;
      final level = entry.value;
      expect(
        DifficultyScorer.isEasySearch(nodes[n]!, n),
        isTrue,
        reason: '${level.id} used ${nodes[n]} nodes',
      );
      final score = DifficultyScorer.score(
        level: level,
        solverNodes: nodes[n]!,
        solutionCount: 1,
      );
      if (score > worstScore) worstScore = score;
      if (nodes[n]! > worstNodes) worstNodes = nodes[n]!;
      expect(
        score,
        lessThanOrEqualTo(DifficultyScorer.easyCeiling),
        reason: level.id,
      );
    }
    // ignore: avoid_print
    print(
      'levels 1..2000: hardest score $worstScore, '
      'deepest search $worstNodes nodes',
    );
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('generation stays fast', () {
    const count = 500;
    final watch = Stopwatch()..start();
    for (var n = 1; n <= count; n++) {
      const LevelGenerator().generate(n * 13);
    }
    watch.stop();
    final average = watch.elapsedMicroseconds / count;
    // ignore: avoid_print
    print('generation average: ${average.toStringAsFixed(1)} us per level');
    expect(average, lessThan(30000));
  }, timeout: const Timeout(Duration(minutes: 3)));
}
