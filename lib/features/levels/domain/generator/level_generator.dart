import 'dart:math' show Random;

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
///
/// A level is a small board with holes and empty cells. A few cells start with
/// a locked die, the rest of the finished board is the stored solution, and the
/// tray is a palette of 2 to 4 faces. Every level is checked by the solver
/// before it is returned.
class LevelGenerator {
  /// The solver has no time limit here: the node cap bounds the search, so a
  /// slow machine cannot change which level a number gives.
  const LevelGenerator({
    this.solver = const LevelSolver(budget: null, maxNodes: 20000),
  });

  final LevelSolver solver;

  /// The fixed salt. Change it and every level changes.
  static const int salt = 0x5EEDC0DE;

  /// How many sub-seeds one tier may try.
  static const int maxAttempts = 30;

  /// More solutions than this and the board feels random.
  static const int maxSolutions = 12;

  /// No clue may ask for more than this (R6).
  static const int maxTarget = LevelDefinition.maxTarget;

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

        final result = solver.solve(
          level,
          limit: maxSolutions + 1,
          maxPlacements: level.parMoves,
        );
        if (!result.hasSolution) continue;
        if (!result.complete) continue;
        if (result.solutionCount > maxSolutions) continue;
        final smallest = result.smallest;
        if (smallest == null || smallest.length > level.parMoves) continue;
        if (!DifficultyScorer.isEasySearch(result.nodes, number)) continue;
        if (!hasObviousStep(level)) continue;

        final difficulty = DifficultyScorer.score(
          level: level,
          solverNodes: result.nodes,
          solutionCount: result.solutionCount,
        );
        if (difficulty > DifficultyScorer.easyCeiling) continue;

        return GeneratedLevel(
          level: level,
          attempts: attempts,
          solverNodes: result.nodes,
          solutionCount: result.solutionCount,
          difficulty: difficulty,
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

  /// True when one clued line needs exactly one placement, so the player has an
  /// obvious first move.
  static bool hasObviousStep(LevelDefinition level) {
    for (final clue in level.clues) {
      final cells = level.linePositions(clue.side, clue.lineIndex);
      var open = 0;
      for (final position in cells) {
        if (level.solution.containsKey(position)) open++;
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
    final rowLines = <int, List<Position>>{};
    final colLines = <int, List<Position>>{};
    for (final position in cells) {
      rowLines.putIfAbsent(position.row, () => <Position>[]).add(position);
      colLines.putIfAbsent(position.col, () => <Position>[]).add(position);
    }
    final lines = [...rowLines.values, ...colLines.values];

    final filled = _pickFilled(params, rng, cells, rowLines, colLines);
    if (filled.length != params.filled) return null;

    final filledCells = filled.toList()..sort();
    final values = _values(params, rng, filledCells.length);
    final board = <Position, int>{
      for (var i = 0; i < filledCells.length; i++) filledCells[i]: values[i],
    };

    final locked = _pickLocked(params, rng, filledCells, lines, board);
    if (locked.length != params.locked) return null;

    final solution = <Position, int>{
      for (final position in filledCells)
        if (!locked.contains(position)) position: board[position]!,
    };
    if (solution.length != params.par) return null;

    // A line with no die gets no clue; every cell is still covered by its
    // other line, which _pickFilled made sure of.
    final clues = <Clue>[];
    for (final entry in rowLines.entries) {
      final target = _sum(board, entry.value);
      if (target == 0) continue;
      if (target > maxTarget) return null;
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
      final target = _sum(board, entry.value);
      if (target == 0) continue;
      if (target > maxTarget) return null;
      clues.add(
        Clue(
          id: 'col-${entry.key}',
          side: rng.nextBool() ? ClueSide.top : ClueSide.bottom,
          lineIndex: entry.key,
          constraint: SumConstraint(target),
        ),
      );
    }

    // At most one hidden clue, and only from level 31.
    final hiddenCount = params.hiddenClues > 0 && clues.length >= 3 ? 1 : 0;
    var hiddenLeft = hiddenCount;
    final finalClues = <Clue>[];
    for (final clue in clues) {
      final cellsInLine = clue.side.isRow
          ? rowLines[clue.lineIndex]!.length
          : colLines[clue.lineIndex]!.length;
      final hide = hiddenLeft > 0 && cellsInLine >= 2;
      if (hide) hiddenLeft--;
      finalClues.add(hide ? clue.copyWith(isHidden: true) : clue);
    }

    // The tray is a palette of the faces the player places, plus one spare face
    // when the solution is too small to fill it. Levels 1 to 30 are unlimited;
    // later stacks hold the solution count plus one spare die.
    final used = <int, int>{};
    for (final value in solution.values) {
      used.update(value, (count) => count + 1, ifAbsent: () => 1);
    }
    final trayValues = used.keys.toList()..sort();
    if (trayValues.length < LevelDefinition.minPaletteValues) {
      for (var value = 1; value <= params.maxValue; value++) {
        if (!trayValues.contains(value)) {
          trayValues.add(value);
          break;
        }
      }
      trayValues.sort();
    }

    final level = LevelDefinition(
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
            value: DieValue(board[position]!),
            isLocked: true,
          ),
      },
      clues: finalClues,
      tray: [
        for (final value in trayValues)
          if (levelNumber <= 30)
            TrayStack.unlimited(value: DieValue(value))
          else
            TrayStack(
              value: DieValue(value),
              count: (used[value] ?? 0) + 1,
            ),
      ],
      moveLimit: params.moveLimit,
      parMoves: solution.length,
      solution: solution,
      tags: [
        if ((levelNumber - 1) % 5 == 4) 'peak',
      ],
    );
    return level;
  }

  /// Picks the cells that hold a die, covering every playable cell by a clued
  /// row or column (R5).
  Set<Position> _pickFilled(
    LevelParams params,
    XorShift32 rng,
    List<Position> cells,
    Map<int, List<Position>> rowLines,
    Map<int, List<Position>> colLines,
  ) {
    final pool = cells.toList()..shuffle(_Rng(rng));
    final filled = <Position>{};
    final linesOf = <Position, List<List<Position>>>{};
    for (final position in cells) {
      linesOf[position] = [
        rowLines[position.row]!,
        colLines[position.col]!,
      ];
    }

    bool covered(Position position) => linesOf[position]!.any(
      (line) => line.any(filled.contains),
    );

    while (cells.any((position) => !covered(position))) {
      Position? best;
      var bestCover = 0;
      for (final position in pool) {
        if (filled.contains(position)) continue;
        final before = cells.where((cell) => !covered(cell)).length;
        filled.add(position);
        final after = cells.where((cell) => !covered(cell)).length;
        filled.remove(position);
        final cover = before - after;
        if (cover > bestCover) {
          bestCover = cover;
          best = position;
        }
      }
      if (best == null) return const {};
      filled.add(best);
      if (filled.length > params.filled) return const {};
    }

    while (filled.length < params.filled) {
      final spare = [
        for (final position in pool)
          if (!filled.contains(position)) position,
      ];
      if (spare.isEmpty) return const {};
      filled.add(spare[rng.nextBelow(spare.length)]);
    }
    return filled;
  }

  /// Givens that leave one line with a single placement, so the first move is
  /// obvious.
  Set<Position> _pickLocked(
    LevelParams params,
    XorShift32 rng,
    List<Position> filledCells,
    List<List<Position>> lines,
    Map<Position, int> board,
  ) {
    final filledSet = filledCells.toSet();
    final pairs = <List<Position>>[
      for (final line in lines)
        if (line.where(filledSet.contains).length == 2)
          [
            for (final position in line)
              if (filledSet.contains(position)) position,
          ],
    ];
    if (pairs.isEmpty) return const {};
    pairs.shuffle(_Rng(rng));
    final pair = pairs.first;
    final locked = <Position>{pair[rng.nextBelow(2)]};

    final rest = [
      for (final position in filledCells)
        if (!locked.contains(position) && position != pair[0] && position != pair[1])
          position,
    ]..shuffle(_Rng(rng));
    for (final position in rest) {
      if (locked.length >= params.locked) break;
      locked.add(position);
    }
    return locked.length == params.locked ? locked : const {};
  }

  int _sum(Map<Position, int> board, List<Position> cells) {
    var total = 0;
    for (final position in cells) {
      total += board[position] ?? 0;
    }
    return total;
  }

  /// Grows a compact blob of exactly `params.dice` cells inside the level box.
  _Shape? _growShape(LevelParams params, XorShift32 rng) {
    final start = Position(params.rows ~/ 2, params.cols ~/ 2);
    final cells = <Position>{start};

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
    if (rows < 1 || cols < 1) return null;

    final shifted = <Position>{
      for (final position in cells)
        Position(position.row - minRow, position.col - minCol),
    };
    return _Shape(rows: rows, cols: cols, cells: shifted);
  }

  /// The faces the finished board uses: a palette of 2 to 4 small values, at
  /// most one face above 4, and that only after level 10.
  List<int> _values(LevelParams params, XorShift32 rng, int count) {
    final paletteSize = count <= 3 ? 2 : (count <= 6 ? 3 : 4);
    final palette = <int>{};
    while (palette.length < paletteSize) {
      palette.add(rng.pickWeighted(params.valueWeights));
    }
    final values = <int>[];
    while (values.length < count) {
      values.add(
        rng.pickWeighted([
          for (var i = 0; i < params.valueWeights.length; i++)
            palette.contains(i + 1) ? params.valueWeights[i] : 0,
        ]),
      );
    }

    // Keep big faces rare: one at most, and only after level 10.
    final highAllowance = params.levelNumber >= 10 ? 1 : 0;
    var high = 0;
    for (var i = 0; i < values.length; i++) {
      if (values[i] < 5) continue;
      high++;
      if (high > highAllowance) {
        final small = [
          for (final value in palette)
            if (value <= 4) value,
        ];
        values[i] = small.isEmpty ? 1 : small[rng.nextBelow(small.length)];
      }
    }
    values.shuffle(_Rng(rng));
    return values;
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

/// Lets [List.shuffle] use the level's own random source, so a level stays the
/// same on every run.
class _Rng implements Random {
  const _Rng(this.source);

  final XorShift32 source;

  @override
  bool nextBool() => source.nextBool();

  @override
  double nextDouble() => source.nextDouble();

  @override
  int nextInt(int max) => source.nextBelow(max);
}

/// A grown shape, already shifted so its bounding box starts at (0, 0).
class _Shape {
  const _Shape({required this.rows, required this.cols, required this.cells});

  final int rows;
  final int cols;
  final Set<Position> cells;
}
