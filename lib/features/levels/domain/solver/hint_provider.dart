import '../../../game/domain/domain.dart';
import 'level_solver.dart';

/// What a hint asks the player to do.
sealed class HintSuggestion {
  const HintSuggestion();

  Position get position;
}

/// Put [value] from the tray on an empty cell.
class PlaceSuggestion extends HintSuggestion {
  const PlaceSuggestion({required this.position, required this.value});

  @override
  final Position position;

  final int value;

  @override
  String toString() => 'place $value at $position';
}

/// Take a wrong die back to the tray.
class RemoveSuggestion extends HintSuggestion {
  const RemoveSuggestion({required this.position, this.value});

  @override
  final Position position;

  final int? value;

  @override
  String toString() => 'remove ${value ?? '?'} at $position';
}

/// The hint the booster applies: one die and one cell. [returned] is the cell
/// of the player die that goes back to the tray to make room, if any.
class HintPlan {
  const HintPlan({
    required this.position,
    required this.value,
    this.returned,
  });

  final Position position;
  final int value;
  final Position? returned;

  @override
  String toString() => 'hint $value at $position'
      '${returned == null ? '' : ' (returns $returned)'}';
}

/// A hint that is worked out from the board as it is now.
///
/// The solver runs on the live state, so a hint always fits the dice the player
/// already placed. If the board is a dead end the hint asks for a wrong die back
/// instead of pointing at a cell that cannot work.
abstract final class HintProvider {
  /// How long the solver may think before the hint falls back to the stored
  /// solution. The UI must not wait on a hint.
  static const Duration budget = Duration(milliseconds: 20);

  /// The plan for the hint booster: solve from the live board with the locked
  /// and hint dice fixed, choose the solution that moves the fewest player
  /// dice, and take one cell from it.
  ///
  /// The die comes from the tray; when that stack is used up, a player die of
  /// the same value is taken back off the board instead.
  static HintPlan? plan(
    GameState state, {
    LevelSolver solver = const LevelSolver(),
    Duration budget = const Duration(milliseconds: 40),
  }) {
    if (state.isOver) return null;

    final fixed = <Position, int>{};
    final supply = LevelSolver.traySupply(state.tray);
    for (final entry in state.dice.entries) {
      final die = entry.value;
      if (die.isFixed) {
        fixed[entry.key] = die.value.value;
      } else {
        // A player die can go back to the tray, so its face is available.
        supply.update(
          die.value.value,
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }
    }

    final result = solver.search(
      state.level,
      fixed: fixed,
      available: supply,
      limit: 24,
      budget: budget,
      maxPlacements: state.level.parMoves + 2,
    );

    Map<Position, int>? best;
    var fewest = 1 << 30;
    for (final solution in result.solutions) {
      var disturbed = 0;
      for (final entry in state.dice.entries) {
        if (entry.value.isFixed) continue;
        if (solution[entry.key] != entry.value.value.value) disturbed++;
      }
      if (disturbed < fewest) {
        fewest = disturbed;
        best = solution;
      }
    }

    if (best != null) {
      final cells = best.keys.toList()..sort();
      // An empty cell first: the hint then sends nothing back.
      for (final position in cells) {
        if (state.dice.containsKey(position)) continue;
        final value = best[position]!;
        if (!_canSource(state, value, skip: position)) continue;
        return HintPlan(position: position, value: value);
      }
      // Then a cell with a wrong player die on it.
      for (final position in cells) {
        final die = state.dice[position];
        if (die == null || die.isFixed) continue;
        final value = best[position]!;
        if (die.value.value == value) continue;
        if (!_canSource(state, value, skip: position)) continue;
        return HintPlan(position: position, value: value, returned: position);
      }
    }

    // The solver found nothing (a dead end or a slow search): fall back to the
    // stored solution on a free cell.
    final stored = state.level.solution.keys.toList()..sort();
    for (final position in stored) {
      if (state.dice.containsKey(position)) continue;
      final value = state.level.solution[position]!;
      if (!_canSource(state, value, skip: position)) continue;
      return HintPlan(position: position, value: value);
    }
    return null;
  }

  /// True when the hint can take a die of [value] from the tray, or from a
  /// player die already on the board.
  static bool _canSource(
    GameState state,
    int value, {
    Position? skip,
  }) {
    if (state.trayCanPlace(DieValue(value))) return true;
    for (final entry in state.dice.entries) {
      if (entry.key == skip) continue;
      if (entry.value.isFixed) continue;
      if (entry.value.value.value == value) return true;
    }
    return false;
  }

  static HintSuggestion? suggest(
    GameState state, {
    LevelSolver solver = const LevelSolver(),
  }) {
    if (state.isOver) return null;

    final empty = [
      for (final position in state.level.emptyPositions)
        if (state.dieAt(position) == null) position,
    ];
    if (empty.isEmpty) return null;

    final result = solver.solveState(state, budget: budget);
    final solution = result.solutions.isEmpty ? null : result.solutions.first;
    if (solution != null) {
      final positions = solution.keys.toList()..sort();
      for (final position in positions) {
        final value = solution[position]!;
        if (!state.trayCanPlace(DieValue(value))) continue;
        return PlaceSuggestion(position: position, value: value);
      }
    }

    if (!result.timedOut && !result.hasSolution) {
      final wrong = _wrongDie(state);
      if (wrong != null) return wrong;
    }

    // Slow or unsolved: the stored solution is still a good guess, as long as
    // its value is in the tray and the cell is free.
    final stored = state.level.solution;
    final positions = stored.keys.toList()..sort();
    for (final position in positions) {
      if (state.dieAt(position) != null) continue;
      final value = stored[position]!;
      if (!state.trayCanPlace(DieValue(value))) continue;
      return PlaceSuggestion(position: position, value: value);
    }
    return null;
  }

  /// The die most likely to block the board: a placed die that is not the
  /// stored solution, preferring one on a line that is already over its target.
  static RemoveSuggestion? _wrongDie(GameState state) {
    final placed = [
      for (final entry in state.dice.entries)
        if (!entry.value.isLocked) entry,
    ];
    if (placed.isEmpty) return null;
    placed.sort((a, b) => a.key.compareTo(b.key));

    for (final entry in placed) {
      final value = entry.value.value.value;
      final stored = state.level.solution[entry.key];
      if (stored != null && stored != value) {
        return RemoveSuggestion(position: entry.key, value: value);
      }
    }
    for (final entry in placed) {
      final value = entry.value.value.value;
      for (final clue in state.level.clues) {
        final cells = state.level.linePositions(clue.side, clue.lineIndex);
        if (!cells.contains(entry.key)) continue;
        var sum = 0;
        for (final position in cells) {
          final die = state.dieAt(position);
          if (die != null) sum += die.value.value;
        }
        if (clue.target != null && sum > clue.target!) {
          return RemoveSuggestion(position: entry.key, value: value);
        }
      }
    }
    final first = placed.first;
    return RemoveSuggestion(
      position: first.key,
      value: first.value.value.value,
    );
  }
}
