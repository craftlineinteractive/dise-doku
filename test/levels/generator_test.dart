import 'dart:convert';

import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/levels/domain/difficulty_curve.dart';
import 'package:disedoku/features/levels/domain/generator/level_generator.dart';
import 'package:disedoku/features/levels/domain/solver/difficulty_scorer.dart';
import 'package:disedoku/features/levels/domain/solver/level_solver.dart';
import 'package:flutter_test/flutter_test.dart';

const generator = LevelGenerator();
const solver = LevelSolver();
const engine = GameEngine();

/// The die on a cell, or 0 for a cell that stays empty.
int valueAt(LevelDefinition level, Position position) =>
    level.solution[position] ?? level.lockedDice[position]?.value.value ?? 0;

bool touchesAnother(LevelDefinition level, Position position) {
  for (final (dr, dc) in const [(-1, 0), (1, 0), (0, -1), (0, 1)]) {
    final neighbour = Position(position.row + dr, position.col + dc);
    if (level.isInside(neighbour) && !level.isHole(neighbour)) return true;
  }
  return false;
}

int connectedCount(LevelDefinition level) {
  final cells = level.playablePositions;
  if (cells.isEmpty) return 0;
  final seen = <Position>{cells.first};
  final queue = [cells.first];
  while (queue.isNotEmpty) {
    final position = queue.removeLast();
    for (final (dr, dc) in const [(-1, 0), (1, 0), (0, -1), (0, 1)]) {
      final next = Position(position.row + dr, position.col + dc);
      if (!level.isInside(next) || level.isHole(next)) continue;
      if (seen.add(next)) queue.add(next);
    }
  }
  return seen.length;
}

void main() {
  final levels = <int, LevelDefinition>{
    for (var n = 1; n <= 60; n++) n: generator.generate(n),
  };

  group('determinism', () {
    test('the same number gives the same level a hundred times', () {
      final first = jsonEncode(levels[7]!.toJson());
      for (var i = 0; i < 100; i++) {
        expect(jsonEncode(generator.generate(7).toJson()), first);
      }
    });

    test('a generator instance is not needed', () {
      expect(
        jsonEncode(const LevelGenerator().generate(31).toJson()),
        jsonEncode(levels[31]!.toJson()),
      );
    });

    test('the report is stable too', () {
      final first = generator.generateWithReport(12);
      final second = generator.generateWithReport(12);
      expect(first.solverNodes, second.solverNodes);
      expect(first.solutionCount, second.solutionCount);
      expect(first.difficulty, second.difficulty);
      expect(first.attempts, second.attempts);
    });
  });

  group('the board', () {
    test('every level validates', () {
      for (final level in levels.values) {
        expect(level.validate, returnsNormally, reason: level.id);
      }
    });

    test('the shape is connected and has no isolated cell', () {
      for (final level in levels.values) {
        expect(connectedCount(level), level.playablePositions.length);
        for (final position in level.playablePositions) {
          expect(
            touchesAnother(level, position),
            isTrue,
            reason: '${level.id} $position',
          );
        }
      }
    });

    test('holes stay at or below a quarter of the grid', () {
      for (final level in levels.values) {
        final area = level.rows * level.cols;
        expect(level.holes.length, lessThanOrEqualTo((area / 4).ceil()));
      }
    });

    test('the grid stays inside 5x5', () {
      for (final level in levels.values) {
        expect(level.rows, greaterThanOrEqualTo(1));
        expect(level.cols, greaterThanOrEqualTo(1));
        expect(level.rows, lessThanOrEqualTo(5));
        expect(level.cols, lessThanOrEqualTo(5));
      }
    });

    test('the board matches the params', () {
      for (final entry in levels.entries) {
        final params = DifficultyCurve.paramsFor(entry.key);
        final level = entry.value;
        final dice = level.playablePositions.length;
        expect(dice, params.dice, reason: level.id);
        expect(level.lockedDice.length, params.locked, reason: level.id);
        expect(level.moveLimit, params.moveLimit);
        expect(level.parMoves, params.par);
      }
    });
  });

  group('clues', () {
    test('every row and column with a die gets exactly one clue', () {
      for (final level in levels.values) {
        final rows = <int>{};
        final cols = <int>{};
        for (final position in level.playablePositions) {
          if (valueAt(level, position) == 0) continue;
          rows.add(position.row);
          cols.add(position.col);
        }
        final rowClues = level.clues.where((c) => c.side.isRow).length;
        final colClues = level.clues.where((c) => c.side.isColumn).length;
        expect(rowClues, rows.length, reason: level.id);
        expect(colClues, cols.length, reason: level.id);
        for (final clue in level.clues) {
          expect(clue.target, greaterThan(0), reason: '${level.id} ${clue.id}');
        }
      }
    });

    test('no die is unconstrained', () {
      for (final level in levels.values) {
        for (final position in level.playablePositions) {
          final covered = level.clues.any(
            (clue) =>
                level.linePositions(clue.side, clue.lineIndex).contains(position),
          );
          expect(covered, isTrue, reason: '${level.id} $position');
        }
      }
    });

    test('the target is the sum of the solution', () {
      for (final level in levels.values) {
        for (final clue in level.clues) {
          final cells = level.linePositions(clue.side, clue.lineIndex);
          final sum = cells.fold(0, (total, p) => total + valueAt(level, p));
          expect(clue.target, sum, reason: '${level.id} ${clue.id}');
        }
      }
    });

    test('targets stay small and only one line may be all sixes', () {
      for (final level in levels.values) {
        var allSix = 0;
        for (final clue in level.clues) {
          final target = clue.target!;
          expect(target, lessThanOrEqualTo(LevelGenerator.maxTarget));
          final cells = level.linePositions(clue.side, clue.lineIndex);
          if (target == 6 * cells.length) allSix++;
        }
        expect(allSix, lessThanOrEqualTo(1), reason: level.id);
      }
    });

    test('the clue sits on either end of the line', () {
      for (final level in levels.values) {
        for (final clue in level.clues) {
          expect(
            clue.side,
            anyOf(
              ClueSide.left,
              ClueSide.right,
              ClueSide.top,
              ClueSide.bottom,
            ),
          );
        }
      }
    });
  });

  group('tray, decoys and hidden clues', () {
    test('the tray is a small palette of the values the solution uses', () {
      for (final level in levels.values) {
        final used = {
          for (final position in level.solution.keys)
            level.solutionValue(position),
        };
        // A palette holds every used value and at most one spare face.
        final palette = level.trayValues.map((value) => value.value).toSet();
        expect(palette.containsAll(used), isTrue, reason: '${level.id} palette');
        expect(
          palette.difference(used).length,
          lessThanOrEqualTo(1),
          reason: '${level.id} spare faces',
        );
        expect(level.trayValues.length, inInclusiveRange(2, 4));
        expect(level.tray.where((stack) => stack.isDecoy), isEmpty);
        // Every stack is counted: it holds exactly the dice the solution needs
        // of that face. A spare face is allowed one die.
        for (final stack in level.tray) {
          final need = level.solution.values
              .where((value) => value == stack.value.value)
              .length;
          expect(stack.isUnlimited, isFalse, reason: level.id);
          expect(stack.count, need == 0 ? 1 : need, reason: level.id);
        }
      }
    });

    test('new levels carry no decoy at all', () {
      for (final level in levels.values) {
        expect(level.tray.where((stack) => stack.isDecoy), isEmpty,
            reason: level.id);
        expect(level.tray.every((stack) => stack.hasLeft), isTrue);
      }
    });

    test('decoys and hidden clues follow the curve', () {
      for (final entry in levels.entries) {
        final params = DifficultyCurve.paramsFor(entry.key);
        final level = entry.value;
        final decoys = level.tray
            .where((stack) => stack.isDecoy)
            .fold(0, (sum, stack) => sum + (stack.count ?? 0));
        final hidden = level.clues.where((clue) => clue.isHidden).length;
        expect(decoys, lessThanOrEqualTo(params.decoys), reason: level.id);
        expect(
          hidden,
          lessThanOrEqualTo(params.hiddenClues),
          reason: level.id,
        );
        if (entry.key < 11) {
          expect(decoys, 0, reason: level.id);
          expect(hidden, 0, reason: level.id);
        }
      }
    });

    test('a hidden clue only hides a line with two or more dice', () {
      for (final level in levels.values) {
        for (final clue in level.clues.where((c) => c.isHidden)) {
          expect(
            level.linePositions(clue.side, clue.lineIndex).length,
            greaterThanOrEqualTo(2),
          );
        }
      }
    });
  });

  group('easy acceptance', () {
    test('the solver finds one to twelve solutions', () {
      for (final level in levels.values) {
        final result = solver.solve(level, limit: LevelGenerator.maxSolutions + 1);
        expect(result.hasSolution, isTrue, reason: level.id);
        expect(result.solutionCount, lessThanOrEqualTo(12), reason: level.id);
      }
    });

    test('the search stays small', () {
      for (final entry in levels.entries) {
        final result = solver.solve(entry.value);
        expect(
          DifficultyScorer.isEasySearch(result.nodes, entry.key),
          isTrue,
          reason: '${entry.value.id} needed ${result.nodes}',
        );
      }
    });

    test('the first step is obvious on levels 1 to 10', () {
      for (var n = 1; n <= 10; n++) {
        expect(
          LevelGenerator.hasObviousStep(levels[n]!),
          isTrue,
          reason: 'level $n',
        );
      }
    });

    test('every level has an obvious step', () {
      for (final level in levels.values) {
        expect(LevelGenerator.hasObviousStep(level), isTrue, reason: level.id);
      }
    });

    test('the solution wins through the engine', () {
      for (final level in levels.values) {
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
        final limit = level.moveLimit;
        if (limit != null) {
          expect(state.movesUsed, lessThanOrEqualTo(limit));
        }
      }
    });

    test('the score stays under the ceiling', () {
      for (final entry in levels.entries) {
        final result = solver.solve(entry.value);
        final score = DifficultyScorer.score(
          level: entry.value,
          solverNodes: result.nodes,
          solutionCount: result.solutionCount,
        );
        expect(
          score,
          lessThanOrEqualTo(DifficultyScorer.easyCeiling),
          reason: entry.value.id,
        );
      }
    });
  });

  group('speed', () {
    test('a level builds in well under 30 ms on average', () {
      final watch = Stopwatch()..start();
      var worst = Duration.zero;
      const count = 200;
      for (var n = 1; n <= count; n++) {
        final single = Stopwatch()..start();
        const LevelGenerator().generate(n * 7);
        single.stop();
        if (single.elapsed > worst) worst = single.elapsed;
      }
      watch.stop();
      final average = watch.elapsedMicroseconds / count;
      // ignore: avoid_print
      print(
        'generation 1..${count * 7}: average '
        '${average.toStringAsFixed(1)} us, worst ${worst.inMicroseconds} us',
      );
      expect(average, lessThan(30000));
      expect(worst, lessThan(const Duration(milliseconds: 150)));
    });
  });
}

