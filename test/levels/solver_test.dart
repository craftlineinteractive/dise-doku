import 'package:disedoku/features/game/data/sample_levels.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/levels/domain/solver/difficulty_scorer.dart';
import 'package:disedoku/features/levels/domain/solver/level_solver.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/level_fixtures.dart';

const engine = GameEngine();
const solver = LevelSolver();

void main() {
  group('solving the samples', () {
    test('finds a solution for every sample level', () {
      for (final level in SampleLevels.all) {
        final result = solver.solve(level);
        expect(result.hasSolution, isTrue, reason: level.id);
        expect(result.timedOut, isFalse, reason: level.id);
      }
    });

    test('the solution wins the level inside the move limit', () {
      for (final level in SampleLevels.all) {
        final solution = solver.solve(level).solutions.first;
        var state = engine.newGame(level);
        final positions = solution.keys.toList()..sort();
        for (final position in positions) {
          final (next, _) = engine.placeFromTray(
            state,
            DieValue(solution[position]!),
            position,
          );
          state = next;
        }
        expect(state.isWon, isTrue, reason: level.id);
        expect(state.movesUsed, lessThanOrEqualTo(level.moveLimit!));
      }
    });

    test('finds the only solution of a two cell level', () {
      final level = levelFrom(
        id: 'pair',
        rows: const ['12'],
        clues: const [(ClueSide.left, 0)],
      );
      final result = solver.solve(level, limit: 5);
      expect(result.solutionCount, 2);
      for (final solution in result.solutions) {
        final values = solution.values.toList()..sort();
        expect(values, [1, 2]);
      }
    });

    test('stops at the solution limit', () {
      final level = levelFrom(
        id: 'pair',
        rows: const ['12'],
        clues: const [(ClueSide.left, 0)],
      );
      expect(solver.solve(level, limit: 1).solutionCount, 1);
      expect(solver.solve(level, limit: 2).solutionCount, 2);
    });

    test('is deterministic', () {
      final level = SampleLevels.all.first;
      final first = solver.solve(level).solutions.first;
      final second = solver.solve(level).solutions.first;
      expect(first, second);
    });

    test('uses a bounded search on the samples', () {
      // The samples are dense 16 and 20 die boards with many solutions, so
      // they need a deeper search than a generated 3x4 level with 10 dice.
      for (final level in SampleLevels.all) {
        expect(
          solver.solve(level).nodes,
          lessThan(solver.maxNodes),
          reason: level.id,
        );
      }
    });
  });

  group('pruning and dead ends', () {
    test('a tray too small for the target has no solution', () {
      final level = levelFrom(
        id: 'short',
        rows: const ['12'],
        clues: const [(ClueSide.left, 0)],
        moveLimit: 9,
      );
      // Same board, but the tray only holds the 1.
      final crippled = LevelDefinition(
        id: 'crippled',
        rows: level.rows,
        cols: level.cols,
        clues: level.clues,
        tray: const [TrayStack(value: DieValue.one, count: 1)],
        moveLimit: 9,
        parMoves: 2,
        solution: level.solution,
      );
      final result = solver.solve(crippled);
      expect(result.solutions, isEmpty);
    });

    test('a board over its target has no solution', () {
      final level = levelFrom(
        id: 'over',
        rows: const ['11', '33'],
        clues: const [(ClueSide.left, 0)],
      );
      var state = engine.newGame(level);
      state =
          engine.placeFromTray(state, DieValue.three, const Position(0, 0)).$1;
      expect(solver.solveState(state).solutions, isEmpty);
    });

    test('a correct first move is still solvable', () {
      final level = SampleLevels.all.first;
      var state = engine.newGame(level);
      final solution = solver.solve(level).solutions.first;
      final first = solution.keys.toList()..sort();
      state = engine
          .placeFromTray(state, DieValue(solution[first.first]!), first.first)
          .$1;
      final result = solver.solveState(state);
      expect(result.hasSolution, isTrue);
      expect(result.nodes, lessThan(2000));
    });

    test('a zero budget stops at once', () {
      final level = SampleLevels.all[1];
      final result = solver.solve(level, budget: Duration.zero);
      expect(result.timedOut, isTrue);
      expect(result.nodes, 0);
    });

    test('the node cap stops the search', () {
      final level = SampleLevels.all[1];
      const small = LevelSolver(maxNodes: 1);
      final result = small.solve(level);
      expect(result.complete, isFalse);
      expect(result.nodes, lessThanOrEqualTo(3));
    });

    test('the solution uses no decoy', () {
      final level = SampleLevels.all.where(
        (candidate) => candidate.tray.any((stack) => stack.isDecoy),
      );
      expect(level, isNotEmpty);
      for (final candidate in level) {
        final solution = solver.solve(candidate).solutions.first;
        for (final position in solution.keys) {
          expect(candidate.isHole(position), isFalse);
        }
      }
    });
  });

  group('difficulty score', () {
    test('every sample stays easy', () {
      for (final level in SampleLevels.all) {
        final result = solver.solve(level, limit: 12);
        final score = DifficultyScorer.score(
          level: level,
          solverNodes: result.nodes,
          solutionCount: result.solutionCount,
        );
        expect(score, lessThanOrEqualTo(DifficultyScorer.easyCeiling));
        expect(score, greaterThanOrEqualTo(0));
      }
    });

    test('a larger board scores higher than a small one', () {
      final small = levelFrom(
        id: 'small',
        rows: const ['12'],
        clues: const [(ClueSide.left, 0)],
      );
      final large = SampleLevels.all[1];
      final smallScore = DifficultyScorer.score(
        level: small,
        solverNodes: 2,
        solutionCount: 1,
      );
      final largeScore = DifficultyScorer.score(
        level: large,
        solverNodes: 20,
        solutionCount: 1,
      );
      expect(largeScore, greaterThan(smallScore));
    });

    test('more nodes score higher', () {
      final level = levelFrom(
        id: 'small',
        rows: const ['12'],
        clues: const [(ClueSide.left, 0)],
      );
      final low = DifficultyScorer.score(
        level: level,
        solverNodes: 1,
        solutionCount: 1,
      );
      final high = DifficultyScorer.score(
        level: level,
        solverNodes: 400,
        solutionCount: 1,
      );
      expect(high, greaterThan(low));
    });

    test('the search limits are documented', () {
      expect(DifficultyScorer.isEasySearch(150, 3), isTrue);
      expect(DifficultyScorer.isEasySearch(151, 3), isFalse);
      expect(DifficultyScorer.isEasySearch(800, 40), isTrue);
      expect(DifficultyScorer.isEasySearch(801, 40), isFalse);
      expect(DifficultyScorer.easyCeiling, 35);
    });
  });
}
