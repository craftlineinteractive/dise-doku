import 'dart:convert';

import 'package:disedoku/features/game/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

/// A 1x3 palette level: clue 5, one locked 2, place a 3 and leave the last
/// cell empty.
LevelDefinition emptyCellLevel() => LevelDefinition(
  id: 'empty-cells',
  rows: 1,
  cols: 3,
  lockedDice: {const Position(0, 0): const PlacedDie(value: DieValue.two, isLocked: true)},
  clues: const [
    Clue(
      id: 'left-0',
      side: ClueSide.left,
      lineIndex: 0,
      constraint: SumConstraint(5),
    ),
  ],
  tray: const [
    TrayStack.unlimited(value: DieValue.two),
    TrayStack.unlimited(value: DieValue.three),
  ],
  moveLimit: null,
  parMoves: 1,
  solution: {const Position(0, 1): 3},
);

void main() {
  const engine = GameEngine();

  group('R1 empty cells', () {
    test('a level is won with empty cells left on the board', () {
      var state = engine.newGame(emptyCellLevel());
      expect(state.level.emptyPositions, hasLength(2));

      state = engine.placeFromTray(state, DieValue.three, const Position(0, 1)).$1;

      expect(state.isWon, isTrue);
      expect(state.dieAt(const Position(0, 2)), isNull);
      expect(state.movesUsed, 1);
    });

    test('a win is not blocked by dice left in the tray', () {
      var state = engine.newGame(emptyCellLevel());
      state = engine.placeFromTray(state, DieValue.three, const Position(0, 1)).$1;

      expect(state.isWon, isTrue);
      expect(state.trayCanPlace(DieValue.two), isTrue);
      expect(state.trayCanPlace(DieValue.three), isTrue);
    });

    test('a partial board is not a loss while moves are unlimited', () {
      final state = engine.newGame(emptyCellLevel());
      expect(state.status, GameStatus.playing);
      expect(state.movesLeft, isNull);
      expect(engine.isLost(state), isFalse);
    });
  });

  group('R2 palette', () {
    test('the same value is placed many times from one stack', () {
      final level = LevelDefinition(
        id: 'repeat',
        rows: 1,
        cols: 3,
        clues: const [
          Clue(
            id: 'left-0',
            side: ClueSide.left,
            lineIndex: 0,
            constraint: SumConstraint(6),
          ),
        ],
        tray: const [
          TrayStack.unlimited(value: DieValue.two),
          TrayStack.unlimited(value: DieValue.one),
        ],
        moveLimit: 10,
        parMoves: 3,
        solution: {
          const Position(0, 0): 2,
          const Position(0, 1): 2,
          const Position(0, 2): 2,
        },
      );
      var state = engine.newGame(level);
      for (var col = 0; col < 3; col++) {
        state = engine.placeFromTray(state, DieValue.two, Position(0, col)).$1;
      }

      expect(state.isWon, isTrue);
      expect(state.movesUsed, 3);
      // The stack is unlimited, so it never runs out.
      expect(state.trayCount(DieValue.two), isNull);
      expect(state.trayCanPlace(DieValue.two), isTrue);
    });

    test('returning a die to an unlimited stack changes nothing', () {
      final level = emptyCellLevel();
      var state = engine.newGame(level);
      state = engine.placeFromTray(state, DieValue.two, const Position(0, 1)).$1;
      final before = state.tray;
      state = engine.removeToTray(state, const Position(0, 1)).$1;

      expect(state.tray, before);
      expect(state.dieAt(const Position(0, 1)), isNull);
    });

    test('a limited stack decrements and undo restores it', () {
      final level = LevelDefinition(
        id: 'limited',
        rows: 1,
        cols: 2,
        clues: const [
          Clue(
            id: 'left-0',
            side: ClueSide.left,
            lineIndex: 0,
            constraint: SumConstraint(3),
          ),
        ],
        tray: const [
          TrayStack(value: DieValue.one, count: 2),
          TrayStack(value: DieValue.two, count: 4),
        ],
        moveLimit: 4,
        parMoves: 2,
        solution: {const Position(0, 0): 1, const Position(0, 1): 2},
      );
      var state = engine.newGame(level);
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      expect(state.trayCount(DieValue.one), 1);

      state = engine.undo(state).$1;
      expect(state.trayCount(DieValue.one), 2);
      expect(state.dieAt(const Position(0, 0)), isNull);
    });

    test('a dry limited stack refuses the placement', () {
      final level = LevelDefinition(
        id: 'dry',
        rows: 1,
        cols: 3,
        clues: const [
          Clue(
            id: 'left-0',
            side: ClueSide.left,
            lineIndex: 0,
            constraint: SumConstraint(6),
          ),
        ],
        tray: const [
          TrayStack(value: DieValue.one, count: 1),
          TrayStack(value: DieValue.two, count: 4),
        ],
        moveLimit: 6,
        parMoves: 3,
        solution: {
          const Position(0, 0): 2,
          const Position(0, 1): 2,
          const Position(0, 2): 2,
        },
      );
      var state = engine.newGame(level);
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      expect(state.trayCanPlace(DieValue.one), isFalse);
      final (_, result) = engine.placeFromTray(
        state,
        DieValue.one,
        const Position(0, 1),
      );
      expect(result, isA<Rejected>());
    });
  });

  group('R3 moves', () {
    test('the level reports unlimited moves', () {
      final state = engine.newGame(emptyCellLevel());
      expect(state.isUnlimitedMoves, isTrue);
      expect(state.movesLeft, isNull);
      expect(state.level.isUnlimitedMoves, isTrue);
    });

    test('a limited level still loses when the budget runs out', () {
      final level = levelWithLimit(2);
      var state = engine.newGame(level);
      // Two wasted moves: a wrong die in, the same die back out.
      state = engine.placeFromTray(state, DieValue.two, const Position(0, 0)).$1;
      expect(state.movesLeft, 1);
      state = engine.removeToTray(state, const Position(0, 0)).$1;
      expect(state.movesLeft, 0);
      expect(state.isLost, isTrue);
    });

    test('the clock counts moves even when the limit is unlimited', () {
      var state = engine.newGame(emptyCellLevel());
      state = engine.placeFromTray(state, DieValue.three, const Position(0, 1)).$1;
      expect(state.movesUsed, 1);
      state = engine.undo(state).$1;
      expect(state.movesUsed, 0);
    });
  });

  group('JSON', () {
    test('the level writes and reads the short v2 keys', () {
      final level = emptyCellLevel();
      final json = level.toJson();
      expect(json['moveLimit'], isNull);
      expect(json['par'], 1);
      expect((json['tray']! as List).first, {'v': 2});

      final again = LevelDefinition.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, Object?>,
      );
      again.validate();
      expect(again, level);
    });

    test('a limited stack writes its count, an unlimited one does not', () {
      final limited = TrayStack(value: DieValue.four, count: 3).toJson();
      expect(limited, {'v': 4, 'n': 3});
      final unlimited = TrayStack.unlimited(value: DieValue.four).toJson();
      expect(unlimited, {'v': 4});
      expect(TrayStack.fromJson(unlimited).isUnlimited, isTrue);
    });

    test('game state carries schema version 2 and refuses other versions', () {
      final state = engine.newGame(emptyCellLevel());
      final json = jsonDecode(jsonEncode(state.toJson())) as Map<String, Object?>;
      expect(json['schemaVersion'], LevelDefinition.schemaVersion);
      expect(GameState.fromJson(json), state);

      json['schemaVersion'] = 1;
      expect(() => GameState.fromJson(json), throwsFormatException);
    });
  });

  group('stars and the palette (R2)', () {
    test('three stars up to par plus three placements', () {
      expect(LevelScore.stars(movesUsed: 1, parMoves: 1), 3);
      expect(LevelScore.stars(movesUsed: 4, parMoves: 1), 3);
      expect(LevelScore.stars(movesUsed: 5, parMoves: 1), 1);
      expect(LevelScore.stars(movesUsed: 8, parMoves: 5), 3);
      expect(LevelScore.stars(movesUsed: 40, parMoves: 5), 1);
    });

    test('the star thresholds do not depend on the move limit', () {
      final unlimited = engine.newGame(emptyCellLevel());
      final limited = engine.newGame(levelWithLimit(6));
      expect(unlimited.isUnlimitedMoves, isTrue);
      expect(limited.isUnlimitedMoves, isFalse);
      expect(unlimited.level.moveLimit, isNull);
      expect(limited.level.moveLimit, 6);
    });

    test('a limited stack must keep one spare die for the solution', () {
      final short = LevelDefinition(
        id: 'short',
        rows: 1,
        cols: 2,
        clues: const [
          Clue(
            id: 'left-0',
            side: ClueSide.left,
            lineIndex: 0,
            constraint: SumConstraint(3),
          ),
        ],
        tray: const [
          TrayStack(value: DieValue.one, count: 1),
          TrayStack(value: DieValue.two, count: 3),
        ],
        moveLimit: null,
        parMoves: 1,
        solution: {const Position(0, 0): 1},
      );
      expect(short.validate, throwsA(isA<LevelException>()));
    });

    test('a palette with one value is refused', () {
      final single = LevelDefinition(
        id: 'single',
        rows: 1,
        cols: 2,
        clues: const [
          Clue(
            id: 'left-0',
            side: ClueSide.left,
            lineIndex: 0,
            constraint: SumConstraint(3),
          ),
        ],
        tray: const [TrayStack.unlimited(value: DieValue.one)],
        moveLimit: null,
        parMoves: 1,
        solution: {const Position(0, 0): 1},
      );
      expect(single.validate, throwsA(isA<LevelException>()));
    });

    test('a limited stack goes down on a place and back up on undo', () {
      var state = engine.newGame(levelWithLimit(4));
      expect(state.tray.first.count, 2);
      state = engine.placeFromTray(state, DieValue.one, const Position(0, 0)).$1;
      expect(state.tray.first.count, 1);
      state = engine.undo(state).$1;
      expect(state.tray.first.count, 2);
    });

    test('an unlimited stack never runs out', () {
      var state = engine.newGame(emptyCellLevel());
      for (var i = 0; i < 20; i++) {
        state = engine.placeFromTray(state, DieValue.three, const Position(0, 1)).$1;
        if (state.isOver) break;
        state = engine.removeToTray(state, const Position(0, 1)).$1;
      }
      expect(state.trayCanPlace(DieValue.three), isTrue);
      expect(state.tray.first.count, isNull);
    });

    test('a cell the tray cannot fill is refused', () {
      final state = engine.newGame(emptyCellLevel());
      final (next, result) = engine.placeFromTray(
        state,
        DieValue.six,
        const Position(0, 1),
      );
      expect(result, isA<Rejected>());
      expect(next, same(state));
    });
  });
}

LevelDefinition levelWithLimit(int limit) => LevelDefinition(
  id: 'limited-$limit',
  rows: 1,
  cols: 2,
  clues: const [
    Clue(
      id: 'left-0',
      side: ClueSide.left,
      lineIndex: 0,
      constraint: SumConstraint(3),
    ),
  ],
  tray: const [
    TrayStack(value: DieValue.one, count: 2),
    TrayStack(value: DieValue.two, count: 3),
  ],
  moveLimit: limit,
  parMoves: 2,
  solution: {const Position(0, 0): 1, const Position(0, 1): 2},
);
