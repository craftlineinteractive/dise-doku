import '../../../game/domain/domain.dart';
import '../difficulty_curve.dart';
import '../solver/difficulty_scorer.dart';
import '../solver/level_solver.dart';
import 'xorshift32.dart';

/// A level the generator could not place. The repository catches this and
/// serves a hand-made level instead, so the UI never sees it.
class LevelGenerationException implements Exception {
  const LevelGenerationException(this.levelNumber);

  final int levelNumber;

  @override
  String toString() =>
      'LevelGenerationException: no easy level for level $levelNumber';
}

/// One generated level plus what it took to make it. The game only reads
/// [level]; the rest is for the level lab and the tests.
class GeneratedLevel {
  const GeneratedLevel({
    required this.level,
    required this.attempts,
    required this.solverNodes,
    required this.solutionCount,
    required this.difficulty,
    required this.elapsed,
    required this.usedRelaxedParams,
  });

  final LevelDefinition level;
  final int attempts;
  final int solverNodes;
  final int solutionCount;
  final int difficulty;
  final Duration elapsed;
  final bool usedRelaxedParams;

  @override
  String toString() =>
      '${level.id}: $attempts attempts, $solverNodes nodes, '
      '$solutionCount solutions, difficulty $difficulty, '
      '${elapsed.inMicroseconds} us';
}

/// Builds an easy, solvable level for any level number.
///
/// The same number always gives the same level: the seed is a hash of a fixed
/// salt and the number, and the random source is [XorShift32].
class LevelGenerator {
  const LevelGenerator({this.solver = const LevelSolver()});

  final LevelSolver solver;

  /// The fixed salt. Change it and every level changes.
  static const int salt = 0x5EEDC0DE;

  /// How many sub-seeds one tier may try.
  static const int maxAttempts = 30;

  /// More solutions than this and the board feels random.
  static const int maxSolutions = 12;

  /// No clue may ask for more than this.
  static const int maxTarget = 18;

  LevelDefinition generate(int levelNumber) =>
      generateWithReport(levelNumber).level;

  GeneratedLevel generateWithReport(int levelNumber) {
    final number = levelNumber < 1 ? 1 : levelNumber;
    final watch = Stopwatch()..start();
    final curve = DifficultyCurve.paramsFor(number);

    var attempts = 0;
    LevelParams params = curve;
    for (var tier = 0; tier < 4; tier++) {
      if (tier > 0) params = params.relaxed();
      for (var attempt = 0; attempt < maxAttempts; attempt++) {
        attempts++;
        final rng = XorShift32(seedFor(number, attempts));
        final level = _build(number, params, rng);
        if (level == null) continue;

        try {
          level.validate();
        } on LevelException {
          continue;
        }

        final result = solver.solve(level, limit: maxSolutions + 1);
        if (!result.hasSolution) continue;
        if (!result.complete) continue;
        if (result.solutionCount > maxSolutions) continue;
        if (!DifficultyScorer.isEasySearch(result.nodes, number)) continue;
        if (!hasObviousStep(level)) continue;

        return GeneratedLevel(
          level: level,
          attempts: attempts,
          solverNodes: result.nodes,
          solutionCount: result.solutionCount,
          difficulty: DifficultyScorer.score(
            level: level,
            solverNodes: result.nodes,
            solutionCount: result.solutionCount,
          ),
          elapsed: watch.elapsed,
          usedRelaxedParams: tier > 0,
        );
      }
    }
    throw LevelGenerationException(number);
  }

  /// The seed for one attempt. Stable across runs and Dart versions.
  static int seedFor(int levelNumber, int attempt) {
    var hash = 0x811C9DC5 ^ salt;
    hash = _mix(hash, levelNumber);
    hash = _mix(hash, attempt);
    return hash;
  }

  static int _mix(int hash, int value) {
    var h = (hash ^ (value & 0xFFFFFFFF)) & 0xFFFFFFFF;
    h = (h * 0x01000193) & 0xFFFFFFFF;
    h ^= h >> 13;
    return h & 0xFFFFFFFF;
  }

  /// True when one line needs only one more die, so the player has an obvious
  /// first move.
  static bool hasObviousStep(LevelDefinition level) {
    for (final clue in level.clues) {
      final cells = level.linePositions(clue.side, clue.lineIndex);
      var open = 0;
      for (final position in cells) {
        if (!level.lockedDice.containsKey(position)) open++;
      }
      if (open == 1) return true;
    }
    return false;
  }

  // ---- Building -----------------------------------------------------------

  LevelDefinition? _build(
    int levelNumber,
    LevelParams params,
    XorShift32 rng,
  ) {
    final shape = _growShape(params, rng);
    if (shape == null) return null;

    final cells = shape.cells.toList()..sort();
    final values = _values(params, rng);
    final solution = <Position, int>{
      for (var i = 0; i < cells.length; i++) cells[i]: values[i],
    };

    final rowLines = <int, List<Position>>{};
    final colLines = <int, List<Position>>{};
    for (final position in cells) {
      rowLines.putIfAbsent(position.row, () => <Position>[]).add(position);
      colLines.putIfAbsent(position.col, () => <Position>[]).add(position);
    }
    final lines = [...rowLines.values, ...colLines.values];

    final clues = <Clue>[];
    var allSixLines = 0;
    for (final entry in rowLines.entries) {
      final target = _sum(solution, entry.value);
      if (target > maxTarget) return null;
      if (target == 6 * entry.value.length) allSixLines++;
      clues.add(
        Clue(
          id: 'row-${entry.key}',
          side: rng.nextBool() ? ClueSide.left : ClueSide.right,
          lineIndex: entry.key,
          constraint: SumConstraint(target),
        ),
      );
    }
    for (final entry in colLines.entries) {
      final target = _sum(solution, entry.value);
      if (target > maxTarget) return null;
      if (target == 6 * entry.value.length) allSixLines++;
      clues.add(
        Clue(
          id: 'col-${entry.key}',
          side: rng.nextBool() ? ClueSide.top : ClueSide.bottom,
          lineIndex: entry.key,
          constraint: SumConstraint(target),
        ),
      );
    }
    if (allSixLines > 1) return null;

    final locked = _pickLocked(params, rng, cells, lines);
    if (locked.length != params.locked) return null;

    final hiddenCount = params.hiddenClues > 0 && clues.length >= 3
        ? params.hiddenClues
        : 0;
    final finalClues = <Clue>[];
    var hiddenLeft = hiddenCount;
    for (final clue in clues) {
      final cellsInLine = clue.side.isRow
          ? rowLines[clue.lineIndex]!.length
          : colLines[clue.lineIndex]!.length;
      final hide = hiddenLeft > 0 && cellsInLine >= 2;
      if (hide) hiddenLeft--;
      finalClues.add(
        hide ? clue.copyWith(isHidden: true) : clue,
      );
    }

    final trayCounts = <int, int>{};
    for (final position in cells) {
      if (locked.contains(position)) continue;
      trayCounts.update(
        solution[position]!,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }

    // A decoy is a face the solution does not use, so it can never help.
    final unused = <int>[
      for (var value = 1; value <= DieValue.max; value++)
        if (!solution.containsValue(value)) value,
    ];
    final decoys = <TrayStack>[];
    if (unused.isNotEmpty && params.decoys > 0) {
      final take = params.decoys < unused.length
          ? params.decoys
          : unused.length;
      for (var i = 0; i < take; i++) {
        decoys.add(
          TrayStack(
            value: DieValue(unused[i]),
            count: 1,
            isDecoy: true,
          ),
        );
      }
    }

    final trayValues = trayCounts.keys.toList()..sort();
    return LevelDefinition(
      id: 'generated_$levelNumber',
      rows: shape.rows,
      cols: shape.cols,
      holes: {
        for (var row = 0; row < shape.rows; row++)
          for (var col = 0; col < shape.cols; col++)
            if (!shape.cells.contains(Position(row, col)))
              Position(row, col),
      },
      lockedDice: {
        for (final position in locked)
          position: PlacedDie(
            value: DieValue(solution[position]!),
            isLocked: true,
          ),
      },
      clues: finalClues,
      tray: [
        for (final value in trayValues)
          TrayStack(value: DieValue(value), count: trayCounts[value]!),
        ...decoys,
      ],
      moveLimit: params.moveLimit,
      parMoves: params.par,
      solution: {
        for (final position in cells)
          if (!locked.contains(position)) position: solution[position]!,
      },
    );
  }

  int _sum(Map<Position, int> solution, List<Position> cells) {
    var total = 0;
    for (final position in cells) {
      total += solution[position]!;
    }
    return total;
  }

  /// Grows a compact blob of exactly `params.dice` cells, then trims the grid
  /// to the blob's bounding box.
  _Shape? _growShape(LevelParams params, XorShift32 rng) {
    final cells = <Position>{Position(params.rows ~/ 2, params.cols ~/ 2)};

    while (cells.length < params.dice) {
      final candidates = <Position>[];
      for (final position in cells) {
        for (final next in _neighbours(position)) {
          if (!next.isInside(params.rows, params.cols)) continue;
          if (cells.contains(next) || candidates.contains(next)) continue;
          candidates.add(next);
        }
      }
      if (candidates.isEmpty) return null;

      // Compact wins, and a square-ish blob beats a long strip.
      var total = 0;
      final weights = <int>[];
      for (final candidate in candidates) {
        final touches = _touches(cells, candidate);
        final box = _boxWith(cells, candidate);
        final skew = (box.$1 - box.$2).abs();
        final weight = touches * 6 + 8 - skew * 6;
        final safe = weight < 1 ? 1 : weight;
        weights.add(safe);
        total += safe;
      }
      var roll = rng.nextBelow(total);
      Position? pick;
      for (var i = 0; i < candidates.length; i++) {
        roll -= weights[i];
        if (roll < 0) {
          pick = candidates[i];
          break;
        }
      }
      cells.add(pick ?? candidates.first);
    }

    var minRow = params.rows;
    var minCol = params.cols;
    var maxRow = 0;
    var maxCol = 0;
    for (final position in cells) {
      if (position.row < minRow) minRow = position.row;
      if (position.col < minCol) minCol = position.col;
      if (position.row > maxRow) maxRow = position.row;
      if (position.col > maxCol) maxCol = position.col;
    }
    final rows = maxRow - minRow + 1;
    final cols = maxCol - minCol + 1;
    if (rows < 2 || cols < 2) return null;

    final area = rows * cols;
    if (area - cells.length > (area / 4).ceil()) return null;

    final shifted = <Position>{
      for (final position in cells)
        Position(position.row - minRow, position.col - minCol),
    };
    return _Shape(rows: rows, cols: cols, cells: shifted);
  }

  List<int> _values(LevelParams params, XorShift32 rng) {
    final values = <int>[
      for (var i = 0; i < params.dice; i++)
        rng.pickWeighted(params.valueWeights),
    ];
    // Keep big faces rare: at most one in four dice.
    final cap = params.dice <= 4 ? 1 : (params.dice / 4).ceil();
    var high = values.where((value) => value >= 5).length;
    for (var i = 0; i < values.length && high > cap; i++) {
      if (values[i] >= 5) {
        values[i] = 1 + rng.nextBelow(params.maxValue >= 4 ? 4 : 3);
        high--;
      }
    }
    return values;
  }

  /// Givens that leave at least one line with a single open cell, so the
  /// player always has an obvious next step.
  Set<Position> _pickLocked(
    LevelParams params,
    XorShift32 rng,
    List<Position> cells,
    List<List<Position>> lines,
  ) {
    final locked = <Position>{};
    while (locked.length < params.locked) {
      Position? best;
      var bestScore = -1 << 30;
      for (final cell in cells) {
        if (locked.contains(cell)) continue;
        var score = 0;
        for (final line in lines) {
          if (!line.contains(cell)) continue;
          var open = 0;
          for (final position in line) {
            if (position != cell && !locked.contains(position)) open++;
          }
          if (open == 1) {
            score += 6;
          } else if (open == 0) {
            score += 2;
          } else if (open == 2) {
            score += 1;
          }
        }
        score = score * 100 + rng.nextBelow(100);
        if (score > bestScore) {
          bestScore = score;
          best = cell;
        }
      }
      if (best == null) break;
      locked.add(best);
    }
    return locked;
  }

  static Iterable<Position> _neighbours(Position position) => [
    Position(position.row - 1, position.col),
    Position(position.row + 1, position.col),
    Position(position.row, position.col - 1),
    Position(position.row, position.col + 1),
  ];

  /// The size of the bounding box of [cells] plus [candidate].
  static (int, int) _boxWith(Set<Position> cells, Position candidate) {
    var minRow = candidate.row;
    var maxRow = candidate.row;
    var minCol = candidate.col;
    var maxCol = candidate.col;
    for (final position in cells) {
      if (position.row < minRow) minRow = position.row;
      if (position.row > maxRow) maxRow = position.row;
      if (position.col < minCol) minCol = position.col;
      if (position.col > maxCol) maxCol = position.col;
    }
    return (maxRow - minRow + 1, maxCol - minCol + 1);
  }

  static int _touches(Set<Position> cells, Position candidate) {
    var count = 0;
    for (final neighbour in _neighbours(candidate)) {
      if (cells.contains(neighbour)) count++;
    }
    return count;
  }
}

/// A grown shape, already shifted so its bounding box starts at (0, 0).
class _Shape {
  const _Shape({required this.rows, required this.cols, required this.cells});

  final int rows;
  final int cols;
  final Set<Position> cells;
}
