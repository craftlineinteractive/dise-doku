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

  test('every level is solvable with the smallest set of dice', () {
    for (final entry in levels.entries) {
      final result = solver.solve(entry.value, limit: 13);
      expect(result.hasSolution, isTrue, reason: entry.value.id);
      // The generator accepted at most 12 solutions; the search here is not
      // capped by par, so it may see one more.
      expect(result.solutionCount, lessThanOrEqualTo(13), reason: entry.value.id);
      expect(
        result.smallest!.length,
        lessThanOrEqualTo(entry.value.parMoves),
        reason: entry.value.id,
      );
      expect(
        result.smallest!.length,
        greaterThanOrEqualTo(1),
        reason: entry.value.id,
      );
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
      expect(state.movesUsed, solution.length, reason: level.id);
      final limit = level.moveLimit;
      if (limit != null) {
        expect(state.movesUsed, lessThanOrEqualTo(limit), reason: level.id);
      }
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('the board follows the curve', () {
    for (final entry in levels.entries) {
      final n = entry.key;
      final level = entry.value;
      final params = DifficultyCurve.paramsFor(n);
      final cells = level.playablePositions.length;

      expect(level.rows, lessThanOrEqualTo(5), reason: level.id);
      expect(level.cols, lessThanOrEqualTo(5), reason: level.id);
      expect(cells, params.dice, reason: level.id);
      expect(level.lockedDice.length, params.locked, reason: level.id);
      expect(level.parMoves, params.par, reason: level.id);
      expect(level.moveLimit, params.moveLimit, reason: level.id);
      expect(level.solution.length, level.parMoves, reason: level.id);
      expect(level.parMoves, greaterThanOrEqualTo(1), reason: level.id);
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('every playable cell sits on a clued line', () {
    for (final level in levels.values) {
      for (final position in level.playablePositions) {
        expect(
          level.hasClueOnLine(position),
          isTrue,
          reason: '${level.id} $position',
        );
      }
      for (final clue in level.clues) {
        expect(clue.target, isNotNull, reason: level.id);
        expect(clue.target!, greaterThan(0), reason: level.id);
        expect(clue.target!, lessThanOrEqualTo(18), reason: level.id);
      }
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('the tray is a palette of two to four values', () {
    for (final level in levels.values) {
      expect(level.trayValues.length, inInclusiveRange(2, 4), reason: level.id);
      expect(level.tray.where((stack) => stack.isDecoy), isEmpty);
      final used = {
        for (final entry in level.solution.entries) entry.value,
      };
      final palette = level.trayValues.map((value) => value.value).toSet();
      expect(palette.containsAll(used), isTrue, reason: level.id);
      expect(palette.difference(used).length, lessThanOrEqualTo(1));
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('unlimited moves and stacks up to level 30, counted stacks after', () {
    for (final entry in levels.entries) {
      final level = entry.value;
      final n = entry.key;
      if (n <= 12) {
        expect(level.isUnlimitedMoves, isTrue, reason: level.id);
      } else {
        expect(level.isUnlimitedMoves, isFalse, reason: level.id);
      }
      final unlimited = level.tray.every((stack) => stack.isUnlimited);
      if (n <= 30) {
        expect(unlimited, isTrue, reason: level.id);
      } else {
        expect(unlimited, isFalse, reason: level.id);
        for (final stack in level.tray) {
          final need = level.solution.values
              .where((value) => value == stack.value.value)
              .length;
          expect(stack.count, greaterThan(need), reason: level.id);
        }
      }
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('hidden clues are rare and big faces rarer', () {
    for (final level in levels.values) {
      final hidden = level.clues.where((clue) => clue.isHidden).length;
      expect(hidden, lessThanOrEqualTo(1), reason: level.id);
      final big = level.playablePositions
          .where((position) => (level.solution[position] ?? 0) >= 5)
          .length;
      expect(big, lessThanOrEqualTo(1), reason: level.id);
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

  test('the search stays small and the score under the ceiling', () {
    var worstScore = 0;
    var worstNodes = 0;
    for (final entry in levels.entries) {
      final level = entry.value;
      expect(
        DifficultyScorer.isEasySearch(nodes[entry.key]!, entry.key),
        isTrue,
        reason: '${level.id} used ${nodes[entry.key]} nodes',
      );
      final score = DifficultyScorer.score(
        level: level,
        solverNodes: nodes[entry.key]!,
        solutionCount: 1,
      );
      if (score > worstScore) worstScore = score;
      if (nodes[entry.key]! > worstNodes) worstNodes = nodes[entry.key]!;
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
    expect(worstScore, lessThanOrEqualTo(DifficultyScorer.easyCeiling));
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('a peak scores above the four levels before it', () {
    final scores = <int, int>{
      for (final entry in levels.entries)
        entry.key: DifficultyScorer.score(
          level: entry.value,
          solverNodes: nodes[entry.key]!,
          solutionCount: 1,
        ),
    };
    for (var n = 5; n <= 1995; n += 5) {
      final peak = scores[n]!;
      for (var before = n - 4; before < n; before++) {
        expect(peak, greaterThan(scores[before]!), reason: 'level $n');
      }
      expect(scores[n + 1]!, lessThan(peak), reason: 'level ${n + 1}');
    }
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
