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

/// A hint that is worked out from the board as it is now.
///
/// The solver runs on the live state, so a hint always fits the dice the player
/// already placed. If the board is a dead end the hint asks for a wrong die back
/// instead of pointing at a cell that cannot work.
abstract final class HintProvider {
  /// How long the solver may think before the hint falls back to the stored
  /// solution. The UI must not wait on a hint.
  static const Duration budget = Duration(milliseconds: 20);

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
        if (state.trayCount(DieValue(value)) <= 0) continue;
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
      if (state.trayCount(DieValue(value)) <= 0) continue;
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
