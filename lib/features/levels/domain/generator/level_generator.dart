import 'dart:math' show Random, max, min;

import '../../../game/domain/domain.dart';
import '../solver/level_solver.dart';
import 'section_mix.dart';
import 'tier_spec.dart';
import 'xorshift32.dart';

/// A level the generator could not place. The repository catches this and
/// serves a hand-made level instead, so the UI never sees it.
class LevelGenerationException implements Exception {
  const LevelGenerationException(this.levelNumber);

  final int levelNumber;

  @override
  String toString() =>
      'LevelGenerationException: no level for level $levelNumber';
}

/// One generated level plus what it took to make it. The game only reads
/// [level]; the rest is for the level lab and the tests.
class GeneratedLevel {
  const GeneratedLevel({
    required this.level,
    required this.tier,
    required this.attempts,
    required this.solverNodes,
    required this.solutionCount,
    required this.difficulty,
    required this.elapsed,
    required this.usedRelaxedParams,
  });

  final LevelDefinition level;
  final GameTier tier;
  final int attempts;
  final int solverNodes;
  final int solutionCount;
  final int difficulty;
  final Duration elapsed;
  final bool usedRelaxedParams;

  int get lockedCount => level.lockedDice.length;

  bool get hasDecoy => level.tray.any((stack) => stack.isDecoy);

  bool get hasHidden => level.clues.any((clue) => clue.isHidden);

  @override
  String toString() =>
      '${level.id}: ${tier.name}, $attempts attempts, $solverNodes nodes, '
      '$solutionCount solutions, difficulty $difficulty, '
      '${elapsed.inMicroseconds} us';
}

/// Builds a solvable level for any level number.
///
/// The same number always gives the same level: the seed is a hash of a fixed
/// salt and the number, and the random source is [XorShift32]. The tier of a
/// level comes from [SectionDifficultyMix], and [TierSpec] holds the numbers of
/// each tier.
class LevelGenerator {
  /// The solver has no time limit here: the node cap bounds the search, so a
  /// slow machine cannot change which level a number gives.
  const LevelGenerator({
    this.solver = const LevelSolver(budget: null, maxNodes: 20000),
    this.mix = SectionDifficultyMix.standard,
  });

  final LevelSolver solver;
  final SectionDifficultyMix mix;

  /// The fixed salt. Change it and every level changes.
  static const int salt = 0x5EEDC0DE;

  /// No clue may ask for more than this (R6).
  static const int maxTarget = LevelDefinition.maxTarget;

  /// A level fills at most this share of its playable cells.
  static const double maxFilledRatio = 0.6;

  /// More solutions than this and the board feels random.
  static const int maxSolutions = 12;

  LevelDefinition generate(int levelNumber) =>
      generateWithReport(levelNumber).level;

  GeneratedLevel generateWithReport(int levelNumber) {
    final number = levelNumber < 1 ? 1 : levelNumber;
    final watch = Stopwatch()..start();
    final tier = mix.tierFor(number);
    final spec = TierSpec.forLevel(tier, number);

    var attempts = 0;
    for (var round = 0; round < 8; round++) {
      final relaxed = round >= 5;
      for (var attempt = 0; attempt < 12; attempt++) {
        attempts++;
        final rng = XorShift32(seedFor(number, attempts));
        final level = _build(number, spec, rng, relaxed: relaxed);
        if (level == null) continue;

        try {
          level.validate();
        } on LevelException {
          continue;
        }

        final result = solver.solve(
          level,
          limit: spec.maxSolutions + 1,
          maxPlacements: level.parMoves,
        );
        if (!result.hasSolution || !result.complete) continue;
        if (result.solutionCount > spec.maxSolutions) continue;
        final smallest = result.smallest;
        if (smallest == null || smallest.length < level.parMoves) continue;
        if (result.nodes > spec.nodeCap) continue;
        if (!hasObviousStep(level)) continue;
        if (level.solution.length + level.lockedDice.length >
            level.playablePositions.length * maxFilledRatio) {
          continue;
        }
        if (level.tray.any((stack) => stack.isDecoy) &&
            !_decoyIsUnusable(level, spec)) {
          continue;
        }

        final difficulty = _score(level, result.nodes);
        return GeneratedLevel(
          level: level,
          tier: tier,
          attempts: attempts,
          solverNodes: result.nodes,
          solutionCount: result.solutionCount,
          difficulty: difficulty,
          elapsed: watch.elapsed,
          usedRelaxedParams: relaxed,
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

  /// True when no complete solution of [level] uses the decoy face.
  bool _decoyIsUnusable(LevelDefinition level, TierSpec spec) {
    final decoyValue = level.tray
        .firstWhere((stack) => stack.isDecoy)
        .value
        .value;
    if (level.solution.values.contains(decoyValue)) return false;

    final supply = LevelSolver.traySupply(level.tray);
    for (final stack in level.tray) {
      if (!stack.isDecoy) continue;
      supply.update(
        stack.value.value,
        (count) => count + (stack.count ?? 1),
        ifAbsent: () => stack.count ?? 1,
      );
    }
    final result = solver.search(
      level,
      fixed: {
        for (final entry in level.lockedDice.entries)
          entry.key: entry.value.value.value,
      },
      available: supply,
      limit: 60,
      maxPlacements: level.parMoves,
    );
    if (!result.complete) return false;
    for (final solution in result.solutions) {
      if (solution.values.contains(decoyValue)) return false;
    }
    return true;
  }

  static int _score(LevelDefinition level, int nodes) {
    final hidden = level.clues.where((clue) => clue.isHidden).length;
    final decoys = level.tray.where((stack) => stack.isDecoy).length;
    final total =
        level.parMoves * 6 +
        level.playablePositions.length +
        (nodes / 40).round() +
        level.lockedDice.length * 3 +
        decoys * 2 +
        hidden * 2;
    return total.clamp(0, 100);
  }

  // ---- Building -----------------------------------------------------------

  LevelDefinition? _build(
    int levelNumber,
    TierSpec spec,
    XorShift32 rng, {
    required bool relaxed,
  }) {
    final parMax = relaxed ? max(spec.minPar, spec.maxPar - 1) : spec.maxPar;
    final par = spec.minPar + rng.nextBelow(parMax - spec.minPar + 1);

    var lockedCount = 0;
    if (!relaxed && spec.maxLocked > 0 && rng.nextDouble() < spec.lockedChance) {
      lockedCount = 1 + rng.nextBelow(spec.maxLocked);
    }
    final filledCount = par + lockedCount;

    final rows = spec.minRows + rng.nextBelow(spec.maxRows - spec.minRows + 1);
    final cols = spec.minCols + rng.nextBelow(spec.maxCols - spec.minCols + 1);
    final area = rows * cols;
    final minCells = (filledCount / maxFilledRatio).ceil();
    if (minCells > area) return null;
    final spareRoom = area - minCells;
    final cells = minCells + (spareRoom <= 0 ? 0 : rng.nextBelow(min(spareRoom, 3) + 1));

    final shape = _growShape(rows, cols, cells, rng);
    if (shape == null) return null;
    if (shape.rows < spec.minRows || shape.cols < spec.minCols) return null;

    final cellsList = shape.cells.toList()..sort();
    final rowLines = <int, List<Position>>{};
    final colLines = <int, List<Position>>{};
    for (final position in cellsList) {
      rowLines.putIfAbsent(position.row, () => <Position>[]).add(position);
      colLines.putIfAbsent(position.col, () => <Position>[]).add(position);
    }
    final filled = _pickFilled(filledCount, cellsList, rowLines, colLines, rng);
    if (filled.length != filledCount) return null;
    final filledCells = filled.toList()..sort();

    final palette = _palette(spec, levelNumber, rng);
    if (palette.isEmpty) return null;

    final values = _assignValues(palette, filledCells.length, rng);
    final board = <Position, int>{
      for (var i = 0; i < filledCells.length; i++) filledCells[i]: values[i],
    };

    final locked = <Position>{};
    if (lockedCount > 0) {
      final candidates = filledCells.toList()..shuffle(_Rng(rng));
      for (final position in candidates) {
        if (locked.length >= lockedCount) break;
        locked.add(position);
      }
      if (locked.length != lockedCount) return null;
    }

    final solution = <Position, int>{
      for (final position in filledCells)
        if (!locked.contains(position)) position: board[position]!,
    };
    if (solution.length != par) return null;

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

    final used = <int, int>{};
    for (final value in solution.values) {
      used.update(value, (count) => count + 1, ifAbsent: () => 1);
    }
    final trayValues = used.keys.toList()..sort();
    if (trayValues.length < LevelDefinition.minPaletteValues) {
      for (var value = 1; value <= spec.maxFace; value++) {
        if (!trayValues.contains(value)) {
          trayValues.add(value);
          break;
        }
      }
      trayValues.sort();
    }
    if (trayValues.length > LevelDefinition.maxPaletteValues) return null;

    final spareChance = rng.nextDouble() < 0.3;
    final tray = <TrayStack>[
      for (final value in trayValues)
        TrayStack(
          value: DieValue(value),
          count: (used[value] ?? 1) + (spareChance ? 1 : 0),
        ),
    ];

    // Decoys: one stack of a face no valid solution can use. Levels 11 and 12
    // always carry one, as the tutorial.
    final decoyWanted =
        !relaxed &&
        levelNumber >= 11 &&
        (levelNumber <= 12 || rng.nextDouble() < spec.decoyChance);
    if (decoyWanted && tray.length < LevelDefinition.maxPaletteValues) {
      final taken = {for (final stack in tray) stack.value.value};
      final candidates = [
        for (var value = 6; value >= 1; value--)
          if (!taken.contains(value) && value <= DieValue.max) value,
      ];
      if (candidates.isNotEmpty) {
        final value = candidates[rng.nextBelow(candidates.length)];
        final count = spec.maxDecoyStacks > 1 && rng.nextBool() ? 2 : 1;
        tray.add(
          TrayStack(value: DieValue(value), count: count, isDecoy: true),
        );
      }
    }

    // One hidden clue from level 16, at the tier's rate.
    var finalClues = clues;
    if (!relaxed &&
        levelNumber >= 16 &&
        clues.length >= 3 &&
        rng.nextDouble() < spec.hiddenChance) {
      final candidates = [
        for (final clue in clues)
          if (_lineLength(clue, rowLines, colLines) >= 2) clue,
      ];
      if (candidates.isNotEmpty) {
        final chosen = candidates[rng.nextBelow(candidates.length)];
        finalClues = [
          for (final clue in clues)
            clue == chosen ? clue.copyWith(isHidden: true) : clue,
        ];
      }
    }

    return LevelDefinition(
      id: 'generated_$levelNumber',
      tierName: spec.tier.name,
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
      tray: tray,
      moveLimit: spec.moveLimitFor(par, levelNumber),
      parMoves: solution.length,
      solution: solution,
    );
  }

  /// The faces of the solution: the tier allows a small palette, and some
  /// levels force a face so every section covers every value.
  List<int> _palette(TierSpec spec, int levelNumber, XorShift32 rng) {
    final forced = <int>{};
    if (spec.tier == GameTier.hard) {
      forced.add(levelNumber % 2 == 0 ? 6 : 5);
    } else if (spec.tier == GameTier.medium && levelNumber % 3 == 0) {
      forced.add(5);
    } else if (spec.tier == GameTier.easy && levelNumber % 4 == 0) {
      forced.add(4);
    }
    final size = spec.minValues +
        rng.nextBelow(spec.maxPaletteValues - spec.minValues + 1);
    final palette = <int>{};
    for (final value in forced) {
      if (value <= spec.maxFace) palette.add(value);
      if (palette.length >= size) break;
    }
    var guard = 0;
    while (palette.length < size && guard++ < 40) {
      final value = rng.pickWeighted(spec.valueWeights);
      if (value <= spec.maxFace) palette.add(value);
    }
    final values = palette.toList()..sort();
    return values;
  }

  /// Gives every filled cell a face, with every palette face used at least once.
  List<int> _assignValues(List<int> palette, int count, XorShift32 rng) {
    final values = <int>[];
    for (var i = 0; i < count; i++) {
      values.add(palette[i % palette.length]);
    }
    values.shuffle(_Rng(rng));
    return values;
  }

  /// Picks the cells that hold a die, covering every playable cell by a clued
  /// row or column (R5).
  Set<Position> _pickFilled(
    int target,
    List<Position> cells,
    Map<int, List<Position>> rowLines,
    Map<int, List<Position>> colLines,
    XorShift32 rng,
  ) {
    final pool = cells.toList()..shuffle(_Rng(rng));
    final filled = <Position>{};
    final linesOf = <Position, List<List<Position>>>{
      for (final position in cells)
        position: [rowLines[position.row]!, colLines[position.col]!],
    };

    bool covered(Position position) =>
        linesOf[position]!.any((line) => line.any(filled.contains));

    var guard = 0;
    while (cells.any((position) => !covered(position)) && guard++ < cells.length * 3) {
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
      if (filled.length > target) return const {};
    }

    while (filled.length < target) {
      final spare = [
        for (final position in pool)
          if (!filled.contains(position)) position,
      ];
      if (spare.isEmpty) return const {};
      filled.add(spare[rng.nextBelow(spare.length)]);
    }
    return filled;
  }

  int _lineLength(
    Clue clue,
    Map<int, List<Position>> rowLines,
    Map<int, List<Position>> colLines,
  ) =>
      (clue.side.isRow
          ? rowLines[clue.lineIndex]?.length
          : colLines[clue.lineIndex]?.length) ??
      0;

  int _sum(Map<Position, int> board, List<Position> cells) {
    var total = 0;
    for (final position in cells) {
      total += board[position] ?? 0;
    }
    return total;
  }

  /// Grows a compact blob of [count] cells inside the level box, then shifts it
  /// so its bounding box starts at (0, 0).
  _Shape? _growShape(int rows, int cols, int count, XorShift32 rng) {
    final start = Position(rows ~/ 2, cols ~/ 2);
    final cells = <Position>{start};

    while (cells.length < count) {
      final candidates = <Position>[];
      for (final position in cells) {
        for (final next in _neighbours(position)) {
          if (!next.isInside(rows, cols)) continue;
          if (cells.contains(next) || candidates.contains(next)) continue;
          candidates.add(next);
        }
      }
      if (candidates.isEmpty) return null;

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

    var minRow = rows;
    var minCol = cols;
    var maxRow = 0;
    var maxCol = 0;
    for (final position in cells) {
      if (position.row < minRow) minRow = position.row;
      if (position.col < minCol) minCol = position.col;
      if (position.row > maxRow) maxRow = position.row;
      if (position.col > maxCol) maxCol = position.col;
    }
    final height = maxRow - minRow + 1;
    final width = maxCol - minCol + 1;
    if (height < 1 || width < 1) return null;

    return _Shape(
      rows: height,
      cols: width,
      cells: {
        for (final position in cells)
          Position(position.row - minRow, position.col - minCol),
      },
    );
  }

  static Iterable<Position> _neighbours(Position position) => [
    Position(position.row - 1, position.col),
    Position(position.row + 1, position.col),
    Position(position.row, position.col - 1),
    Position(position.row, position.col + 1),
  ];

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
