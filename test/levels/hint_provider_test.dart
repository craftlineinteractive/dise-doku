import 'package:disedoku/features/game/data/sample_levels.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/levels/domain/generator/level_generator.dart';
import 'package:disedoku/features/levels/domain/solver/hint_provider.dart';
import 'package:disedoku/features/levels/domain/solver/level_solver.dart';
import 'package:flutter_test/flutter_test.dart';

const generator = LevelGenerator();
const engine = GameEngine();

void main() {
  Iterable<LevelDefinition> playableLevels() => [
    for (var n = 1; n <= 40; n++) generator.generate(n),
  ];

  group('a hint is a correct placement', () {
    test('it points at an empty cell the tray can fill', () {
      for (final level in playableLevels()) {
        final state = engine.newGame(level);
        final hint = HintProvider.suggest(state);
        expect(hint, isA<PlaceSuggestion>(), reason: level.id);
        final place = hint! as PlaceSuggestion;
        expect(state.dieAt(place.position), isNull);
        expect(level.isHole(place.position), isFalse);
        expect(level.lockedDice.containsKey(place.position), isFalse);
        expect(state.trayCanPlace(DieValue(place.value)), isTrue);
      }
    });

    test('it never points at a locked die', () {
      for (final level in playableLevels()) {
        final hint = HintProvider.suggest(engine.newGame(level));
        expect(hint, isNotNull);
        expect(level.lockedDice.containsKey(hint!.position), isFalse);
      }
    });

    test('it keeps the board solvable', () {
      for (final level in playableLevels()) {
        var state = engine.newGame(level);
        for (var step = 0; step < 40; step++) {
          if (state.isOver) break;
          final hint = HintProvider.suggest(state);
          if (hint is! PlaceSuggestion) break;
          final (next, result) = engine.placeFromTray(
            state,
            DieValue(hint.value),
            hint.position,
          );
          expect(result, isA<Placed>(), reason: level.id);
          state = next;
          expect(
            const LevelSolver().solveState(state).hasSolution ||
                state.isWon,
            isTrue,
            reason: '${level.id} after placing at ${hint.position}',
          );
        }
        expect(state.isWon, isTrue, reason: level.id);
      }
    });

    test('following the hint wins inside the move limit', () {
      for (final level in playableLevels()) {
        final result = _playWithHints(level);
        expect(result.isWon, isTrue, reason: level.id);
        final limit = level.moveLimit;
        if (limit != null) {
          expect(result.movesUsed, lessThanOrEqualTo(limit));
        }
      }
    });

    test('the samples work too', () {
      for (final level in SampleLevels.all) {
        final hint = HintProvider.suggest(engine.newGame(level));
        expect(hint, isNotNull, reason: level.id);
      }
    });
  });

  group('a dead end', () {
    test('asks for the wrong die back', () {
      final level = generator.generate(6);
      var state = engine.newGame(level);
      final wrongValue = _blockingValue(level, state);
      final position = level.emptyPositions.first;
      final (next, result) = engine.placeFromTray(state, wrongValue, position);
      expect(result, isA<Placed>());
      state = next;

      final hint = HintProvider.suggest(state);
      expect(hint, isA<RemoveSuggestion>());
      final remove = hint! as RemoveSuggestion;
      expect(state.dieAt(remove.position), isNotNull);
      expect(state.dieAt(remove.position)!.isLocked, isFalse);
      expect(level.lockedDice.containsKey(remove.position), isFalse);
    });

    test('a locked die is never the one to remove', () {
      for (final level in playableLevels()) {
        var state = engine.newGame(level);
        // Place every tray die in the worst cell we can find: the first
        // empty one, in order.
        for (final value in [6, 5, 4, 3, 2, 1]) {
          while (state.trayCanPlace(DieValue(value)) && !state.isOver) {
            final free = state.level.emptyPositions.where(
              (position) => state.dieAt(position) == null,
            );
            if (free.isEmpty) break;
            final (next, result) = engine.placeFromTray(
              state,
              DieValue(value),
              free.first,
            );
            if (result is! Placed) break;
            state = next;
          }
        }
        final hint = HintProvider.suggest(state);
        if (hint is RemoveSuggestion) {
          expect(level.lockedDice.containsKey(hint.position), isFalse);
        }
      }
    });

    test('a finished game has no hint', () {
      final level = generator.generate(3);
      final solution = const LevelSolver().solve(level).solutions.first;
      var state = engine.newGame(level);
      for (final position in solution.keys.toList()..sort()) {
        final (next, _) = engine.placeFromTray(
          state,
          DieValue(solution[position]!),
          position,
        );
        state = next;
      }
      expect(state.isWon, isTrue);
      expect(HintProvider.suggest(state), isNull);
    });

    test('a full board has no hint', () {
      final level = generator.generate(2);
      var state = engine.newGame(level);
      for (final value in [1, 2, 3, 4, 5, 6]) {
        while (state.trayCanPlace(DieValue(value)) && !state.isOver) {
          final free = state.level.emptyPositions.where(
            (position) => state.dieAt(position) == null,
          );
          if (free.isEmpty) break;
          final (next, result) = engine.placeFromTray(
            state,
            DieValue(value),
            free.first,
          );
          if (result is! Placed) break;
          state = next;
        }
      }
      if (state.level.emptyPositions.every((p) => state.dieAt(p) != null)) {
        expect(HintProvider.suggest(state), isNull);
      }
    });
  });

  group('cost', () {
    test('a hint answers well inside its budget', () {
      final levels = [for (var n = 1; n <= 60; n++) generator.generate(n)];
      final watch = Stopwatch()..start();
      for (final level in levels) {
        HintProvider.suggest(engine.newGame(level));
      }
      watch.stop();
      final average = watch.elapsedMicroseconds / levels.length;
      expect(average, lessThan(20000), reason: 'average ${average}us');
    });
  });
}

GameState _playWithHints(LevelDefinition level) {
  var state = engine.newGame(level);
  for (var step = 0; step < 60; step++) {
    if (state.isOver) break;
    final hint = HintProvider.suggest(state);
    if (hint is! PlaceSuggestion) break;
    final (next, result) = engine.placeFromTray(
      state,
      DieValue(hint.value),
      hint.position,
    );
    if (result is! Placed) break;
    state = next;
  }
  return state;
}

/// A tray value that cannot go on the first empty cell of [level].
DieValue _blockingValue(LevelDefinition level, GameState state) {
  final position = level.emptyPositions.first;
  final wanted = level.solutionValue(position);
  for (final stack in state.tray) {
    if (stack.isDecoy || !stack.hasLeft) continue;
    if (stack.value.value != wanted) return stack.value;
  }
  return DieValue(wanted == 6 ? 5 : wanted + 1);
}
