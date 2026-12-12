import '../../../game/domain/domain.dart';

/// What a solver run found.
class SolveResult {
  const SolveResult({
    required this.solutions,
    required this.nodes,
    required this.complete,
    required this.timedOut,
  });

  /// Empty when the board cannot be finished from the given position. A
  /// solution holds only the cells the player must fill; the rest stay empty
  /// (R1).
  final List<Map<Position, int>> solutions;

  /// How many placements the search tried.
  final int nodes;

  /// True when the search ended because it had seen everything it looked for,
  /// not because it ran out of nodes or time.
  final bool complete;

  /// True when the time budget stopped the search.
  final bool timedOut;

  bool get hasSolution => solutions.isNotEmpty;

  int get solutionCount => solutions.length;

  /// The solution with the fewest placements, or null when there is none.
  Map<Position, int>? get smallest {
    Map<Position, int>? best;
    for (final solution in solutions) {
      if (best == null || solution.length < best.length) best = solution;
    }
    return best;
  }

  @override
  String toString() =>
      'solutions ${solutions.length}, nodes $nodes, '
      '${timedOut ? 'timed out' : (complete ? 'complete' : 'stopped')}';
}

/// Backtracking solver over the engine model.
///
/// The variables are the playable cells that hold no die yet. Each cell either
/// gets a face from the palette or stays empty (R1, R2). A clued line is
/// matched when the dice on it sum to its target; empty cells on a matched line
/// are allowed. The search prunes as soon as a line is over its target or can
/// no longer reach it with the biggest palette face.
///
/// The same face may be placed again when its stack is unlimited, so a line can
/// need the same value many times.
class LevelSolver {
  const LevelSolver({
    this.maxNodes = 20000,
    this.budget = const Duration(milliseconds: 250),
  });

  /// A hard cap, so a pathological level cannot hang the caller.
  final int maxNodes;

  /// A time budget, or null to let [maxNodes] be the only limit. The
  /// generator runs without a time limit so the same number always gives the
  /// same level, whatever the machine is doing.
  final Duration? budget;

  /// Solves [level] from its starting position.
  SolveResult solve(
    LevelDefinition level, {
    int limit = 1,
    Duration? budget,
    int? maxPlacements,
  }) {
    final fixed = <Position, int>{
      for (final entry in level.lockedDice.entries)
        entry.key: entry.value.value.value,
    };
    return search(
      level,
      fixed: fixed,
      available: traySupply(level.tray),
      limit: limit,
      budget: budget,
      maxPlacements: maxPlacements,
    );
  }

  /// Solves from the board as the player left it.
  SolveResult solveState(
    GameState state, {
    int limit = 1,
    Duration? budget,
    int? maxPlacements,
  }) {
    final fixed = <Position, int>{
      for (final entry in state.dice.entries)
        entry.key: entry.value.value.value,
    };
    return search(
      state.level,
      fixed: fixed,
      available: traySupply(state.tray),
      limit: limit,
      budget: budget,
      maxPlacements: maxPlacements,
    );
  }

  /// The core search. [fixed] holds the dice already on the board, [available]
  /// how many dice of each face the tray can still give.
  SolveResult search(
    LevelDefinition level, {
    required Map<Position, int> fixed,
    required Map<int, int> available,
    int limit = 1,
    Duration? budget,
    int? maxPlacements,
  }) {
    final watch = Stopwatch()..start();
    final deadline = budget ?? this.budget;

    final clueCells = <List<Position>>[
      for (final clue in level.clues)
        level.linePositions(clue.side, clue.lineIndex),
    ];
    final cluesOfPosition = <Position, List<int>>{};
    for (var i = 0; i < level.clues.length; i++) {
      for (final position in clueCells[i]) {
        cluesOfPosition.putIfAbsent(position, () => <int>[]).add(i);
      }
    }

    final sums = List<int>.filled(clueCells.length, 0);
    final empties = List<int>.filled(clueCells.length, 0);
    for (var i = 0; i < clueCells.length; i++) {
      var sum = 0;
      var empty = 0;
      for (final position in clueCells[i]) {
        final value = fixed[position];
        if (value == null) {
          empty++;
        } else {
          sum += value;
        }
      }
      sums[i] = sum;
      empties[i] = empty;
    }

    final remaining = Map<int, int>.of(available);
    final values = <int>[
      for (final entry in remaining.entries)
        if (entry.value > 0) entry.key,
    ]..sort();
    var maxFace = 0;
    for (final value in values) {
      if (value > maxFace) maxFace = value;
    }

    final open = <Position>{
      for (final position in level.playablePositions)
        if (!fixed.containsKey(position)) position,
    };
    final assigned = <Position, int>{};
    final solutions = <Map<Position, int>>[];

    var nodes = 0;
    var placed = 0;
    var stop = false;
    var timedOut = false;

    int? targetOf(int clue) => level.clues[clue].target;

    /// True while the line can still reach its target with the palette.
    bool lineCanReach(int clue) {
      final target = targetOf(clue);
      if (target == null) return true;
      if (sums[clue] > target) return false;
      if (empties[clue] <= 0) return sums[clue] == target;
      return sums[clue] + empties[clue] * maxFace >= target;
    }

    void visit() {
      if (stop) return;
      if (deadline != null && watch.elapsed > deadline) {
        stop = true;
        timedOut = true;
        return;
      }
      if (nodes > maxNodes) {
        stop = true;
        return;
      }
      for (var clue = 0; clue < sums.length; clue++) {
        if (!lineCanReach(clue)) return;
      }

      // Most constrained cell first: the one on the tightest open line.
      Position? next;
      var tightest = 1 << 30;
      for (final position in open) {
        var lineCount = 1 << 30;
        for (final clue in cluesOfPosition[position] ?? const <int>[]) {
          if (empties[clue] < lineCount) lineCount = empties[clue];
        }
        if (lineCount < tightest) {
          tightest = lineCount;
          next = position;
        }
      }
      if (next == null) {
        for (var clue = 0; clue < sums.length; clue++) {
          if (targetOf(clue) != null && sums[clue] != targetOf(clue)) return;
        }
        if (solutions.length < limit) {
          solutions.add(Map<Position, int>.of(assigned));
        }
        if (solutions.length >= limit) stop = true;
        return;
      }

      open.remove(next);
      final touched = cluesOfPosition[next] ?? const <int>[];

      // An empty cell is free, as long as no line still needs a die here.
      var mustPlace = false;
      for (final clue in touched) {
        final target = targetOf(clue);
        if (target == null) continue;
        if (sums[clue] + (empties[clue] - 1) * maxFace < target) {
          mustPlace = true;
          break;
        }
      }
      if (!mustPlace) {
        for (final clue in touched) {
          empties[clue]--;
        }
        visit();
        for (final clue in touched) {
          empties[clue]++;
        }
        if (stop) {
          open.add(next);
          return;
        }
      }

      for (final value in values) {
        if ((remaining[value] ?? 0) <= 0) continue;
        if (maxPlacements != null && placed + 1 > maxPlacements) break;
        nodes++;
        var possible = true;
        for (final clue in touched) {
          final target = targetOf(clue);
          if (target != null && sums[clue] + value > target) {
            possible = false;
            break;
          }
        }
        if (possible) {
          remaining[value] = remaining[value]! - 1;
          placed++;
          assigned[next] = value;
          for (final clue in touched) {
            sums[clue] += value;
            empties[clue]--;
          }
          visit();
          for (final clue in touched) {
            sums[clue] -= value;
            empties[clue]++;
          }
          assigned.remove(next);
          placed--;
          remaining[value] = remaining[value]! + 1;
        }
        if (stop) break;
      }
      open.add(next);
    }

    visit();

    return SolveResult(
      solutions: solutions,
      nodes: nodes,
      complete: !stop,
      timedOut: timedOut,
    );
  }

  /// How many dice of each face the palette can give. An unlimited stack gets
  /// [unlimitedSupply], big enough for any board this game makes.
  static const int unlimitedSupply = 64;

  /// The dice a palette can give, per face. Decoy stacks are left out.
  static Map<int, int> traySupply(List<TrayStack> tray) {
    final counts = <int, int>{};
    for (final stack in tray) {
      if (stack.isDecoy || !stack.hasLeft) continue;
      final count = stack.count ?? unlimitedSupply;
      counts.update(
        stack.value.value,
        (existing) => existing + count,
        ifAbsent: () => count,
      );
    }
    return counts;
  }
}
