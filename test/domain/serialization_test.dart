import 'dart:convert';

import 'package:disedoku/features/game/data/sample_levels.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'level_fixtures.dart';

Map<String, Object?> roundTripJson(Map<String, Object?> json) =>
    jsonDecode(jsonEncode(json)) as Map<String, Object?>;

void main() {
  group('LevelDefinition', () {
    test('every sample survives a JSON round trip', () {
      for (final level in SampleLevels.all) {
        final decoded = LevelDefinition.fromJson(roundTripJson(level.toJson()));
        expect(decoded.toJson(), level.toJson(), reason: level.id);
        expect(decoded.validate, returnsNormally);
      }
    });

    test('keeps holes, givens, clues and the solution', () {
      final level = SampleLevels.all[2];
      final decoded = LevelDefinition.fromJson(roundTripJson(level.toJson()));
      expect(decoded.holes, level.holes);
      expect(decoded.lockedDice, level.lockedDice);
      expect(decoded.clues, level.clues);
      expect(decoded.solution, level.solution);
      expect(decoded.moveLimit, level.moveLimit);
      expect(decoded.parMoves, level.parMoves);
    });

    test('a hidden clue keeps its flag', () {
      final level = hiddenLevel();
      final decoded = LevelDefinition.fromJson(roundTripJson(level.toJson()));
      expect(decoded.clues.first.isHidden, isTrue);
    });
  });

  group('GameState', () {
    test('a fresh state survives a round trip', () {
      final state = const GameEngine().newGame(simple2());
      final decoded = GameState.fromJson(roundTripJson(state.toJson()));
      expect(decoded.toJson(), state.toJson());
      expect(decoded.status, GameStatus.playing);
      expect(decoded.movesLeft, state.movesLeft);
    });

    test('a played state keeps the board, tray, moves and history', () {
      var state = const GameEngine().newGame(decoyLevel());
      state = state.copyWith();
      final engine = const GameEngine();
      state = engine
          .placeFromTray(state, DieValue.six, const Position(1, 1), isDecoy: true)
          .$1;
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      state = engine.reveal(state).$1;

      final decoded = GameState.fromJson(roundTripJson(state.toJson()));

      expect(decoded.toJson(), state.toJson());
      expect(decoded.dice, state.dice);
      expect(decoded.tray, state.tray);
      expect(decoded.movesUsed, state.movesUsed);
      expect(decoded.revealedClueIds, state.revealedClueIds);
      expect(decoded.history, hasLength(state.history.length));
      expect(decoded.status, state.status);
    });

    test('a won state keeps its status', () {
      final state = solve(const GameEngine(), tinyWin());
      final decoded = GameState.fromJson(roundTripJson(state.toJson()));
      expect(decoded.status, GameStatus.won);
      expect(decoded.isWon, isTrue);
    });

    test('a snapshot survives a round trip', () {
      final snapshot = GameSnapshot(
        dice: {
          Position(0, 0): PlacedDie(value: DieValue.four, isDecoy: true),
        },
        tray: const [TrayStack(value: DieValue.one, count: 2, isDecoy: true)],
        movesUsed: 7,
      );
      expect(
        GameSnapshot.fromJson(roundTripJson(snapshot.toJson())),
        snapshot,
      );
    });

    test('the level travels with the state', () {
      final state = const GameEngine().newGame(SampleLevels.all[3]);
      final decoded = GameState.fromJson(roundTripJson(state.toJson()));
      expect(decoded.level.id, SampleLevels.all[3].id);
      expect(decoded.level.clues, SampleLevels.all[3].clues);
    });
  });
}
