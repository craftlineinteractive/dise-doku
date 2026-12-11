import '../../../game/domain/domain.dart';

/// What a solver run found.
class SolveResult {
  const SolveResult({
    required this.solutions,
    required this.nodes,
    required this.complete,
    required this.timedOut,
  });

  /// Empty when the board cannot be finished from the given position.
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

  @override
  String toString() =>
      'solutions ${solutions.length}, nodes $nodes, '
      '${timedOut ? 'timed out' : (complete ? 'complete' : 'stopped')}';
}

/// Backtracking solver over the engine model.
///
/// The variables are the empty playable cells. The tray gives the values that
/// are still available. A clue line prunes the search as soon as its partial
/// sum is over the target or cannot reach it with the largest dice left.
class LevelSolver {
  const LevelSolver({
    this.maxNodes = 20000,
    this.budget = const Duration(milliseconds: 50),
  });

  /// A hard cap, so a pathological level cannot hang the caller.
  final int maxNodes;

  /// The default time budget.
  final Duration budget;

  /// Solves [level] from its starting position.
  SolveResult solve(
    LevelDefinition level, {
    int limit = 1,
    Duration? budget,
  }) {
    final fixed = <Position, int>{
      for (final entry in level.lockedDice.entries)
        entry.key: entry.value.value.value,
    };
    return search(
      level,
      fixed: fixed,
      available: _trayCounts(level.tray),
      limit: limit,
      budget: budget,
    );
  }

  /// Solves from the board as the player left it.
  SolveResult solveState(
    GameState state, {
    int limit = 1,
    Duration? budget,
  }) {
    final fixed = <Position, int>{
      for (final entry in state.dice.entries)
        entry.key: entry.value.value.value,
    };
    return search(
      state.level,
      fixed: fixed,
      available: _trayCounts(state.tray),
      limit: limit,
      budget: budget,
    );
  }

  /// The core search. [fixed] holds the dice already on the board, [available]
  /// the dice still in the tray per value.
  SolveResult search(
    LevelDefinition level, {
    required Map<Position, int> fixed,
    required Map<int, int> available,
    int limit = 1,
    Duration? budget,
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

    final variables = <Position>[
      for (final position in level.playablePositions)
        if (!fixed.containsKey(position)) position,
    ];

    final remaining = Map<int, int>.of(available);
    final values = remaining.keys.toList()..sort();
    final assigned = <Position, int>{};
    final solutions = <Map<Position, int>>[];

    var nodes = 0;
    var stop = false;
    var timedOut = false;

    bool lineCanStillMatch(int clue) {
      final target = level.clues[clue].target;
      if (target == null) return true;
      if (sums[clue] > target) return false;
      final missing = empties[clue];
      if (missing <= 0) return sums[clue] == target;
      // The largest dice still in the tray are the most the line can gain.
      var reach = 0;
      var slots = missing;
      for (var i = values.length - 1; i >= 0 && slots > 0; i--) {
        final count = remaining[values[i]] ?? 0;
        if (count <= 0) continue;
        final take = count < slots ? count : slots;
        reach += values[i] * take;
        slots -= take;
      }
      return sums[clue] + reach >= target;
    }

    List<int> lineValues(int clue) => [
      for (final position in clueCells[clue])
        fixed[position] ?? assigned[position]!,
    ];

    void visit() {
      if (stop) return;
      if (watch.elapsed > deadline) {
        stop = true;
        timedOut = true;
        return;
      }
      if (nodes > maxNodes) {
        stop = true;
        return;
      }

      // Most constrained cell first.
      Position? next;
      var tightest = 1 << 30;
      for (final position in variables) {
        if (assigned.containsKey(position)) continue;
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
        for (var clue = 0; clue < level.clues.length; clue++) {
          if (clueCells[clue].isEmpty) continue;
          if (!level.clues[clue].constraint.isSatisfied(lineValues(clue))) {
            return;
          }
        }
        solutions.add(Map<Position, int>.of(assigned));
        if (solutions.length >= limit) stop = true;
        return;
      }

      final touched = cluesOfPosition[next] ?? const <int>[];
      for (final value in values) {
        if ((remaining[value] ?? 0) <= 0) continue;
        nodes++;
        remaining[value] = remaining[value]! - 1;
        assigned[next] = value;
        for (final clue in touched) {
          sums[clue] += value;
          empties[clue]--;
        }

        var possible = true;
        for (final clue in touched) {
          if (!lineCanStillMatch(clue)) {
            possible = false;
            break;
          }
        }
        if (possible) visit();

        for (final clue in touched) {
          sums[clue] -= value;
          empties[clue]++;
        }
        assigned.remove(next);
        remaining[value] = remaining[value]! + 1;
        if (stop) return;
      }
    }

    visit();

    return SolveResult(
      solutions: solutions,
      nodes: nodes,
      complete: !stop,
      timedOut: timedOut,
    );
  }

  static Map<int, int> _trayCounts(List<TrayStack> tray) {
    final counts = <int, int>{};
    for (final stack in tray) {
      if (stack.isDecoy || stack.count <= 0) continue;
      counts.update(
        stack.value.value,
        (count) => count + stack.count,
        ifAbsent: () => stack.count,
      );
    }
    return counts;
  }
}
