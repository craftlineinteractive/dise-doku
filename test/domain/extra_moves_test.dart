import 'package:disedoku/features/game/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'level_fixtures.dart';

void main() {
  const engine = GameEngine();

  LevelDefinition bonusLevel({int moveLimit = 2}) => levelFrom(
    id: 'bonus',
    rows: const ['42'],
    clues: const [(ClueSide.left, 0)],
    moveLimit: moveLimit,
    parMoves: 2,
  );

  GameState lostState() {
    final start = engine.newGame(bonusLevel());
    final (placed, _) = engine.placeFromTray(
      start,
      DieValue.four,
      const Position(0, 0),
    );
    final (next, moved) = engine.moveDie(
      placed,
      const Position(0, 0),
      const Position(0, 1),
    );
    expect(moved, isA<Moved>());
    expect(next.movesLeft, 0);
    expect(next.isLost, isTrue);
    return next;
  }

  test('addMoves restores a lost level with exactly n moves and playing', () {
    final lost = lostState();
    expect(lost.movesLeft, 0);
    final (next, result) = engine.addMoves(lost, 3);
    expect(result, isA<MovesAdded>());
    expect(next.movesLeft, 3);
    expect(next.status, GameStatus.playing);
    expect(next.isLost, isFalse);
    expect(next.isOver, isFalse);
  });

  test('addMoves keeps the board and tray, clears undo history', () {
    final lost = lostState();
    expect(lost.history, isNotEmpty);
    final (next, _) = engine.addMoves(lost, 3);
    expect(next.dice, lost.dice);
    expect(next.tray, lost.tray);
    expect(next.movesUsed, lost.movesUsed);
    expect(next.history, isEmpty);
    expect(next.canUndo, isFalse);
    final (afterUndo, undoResult) = engine.undo(next);
    expect(undoResult, isA<Rejected>());
    expect(identical(afterUndo, next), isTrue);
  });

  test('a move after addMoves spends one of the bonus moves', () {
    final lost = lostState();
    final (revived, _) = engine.addMoves(lost, 3);
    final (next, result) = engine.moveDie(
      revived,
      const Position(0, 1),
      const Position(0, 0),
    );
    expect(result, isA<Moved>());
    expect(next.movesLeft, 2);
    expect(next.status, GameStatus.playing);
  });

  test('running out again loses again', () {
    final lost = lostState();
    final (revived, _) = engine.addMoves(lost, 1);
    final (again, result) = engine.moveDie(
      revived,
      const Position(0, 1),
      const Position(0, 0),
    );
    expect(result, isA<Moved>());
    expect(again.movesLeft, 0);
    expect(again.isLost, isTrue);
  });

  test('addMoves rejects zero, a played state, a won state and unlimited', () {
    final lost = lostState();
    expect(engine.addMoves(lost, 0).$2, isA<Rejected>());
    expect(engine.addMoves(lost, -2).$2, isA<Rejected>());
    final playing = engine.newGame(tinyWin());
    final rejected = engine.addMoves(playing, 3);
    expect(rejected.$2, isA<Rejected>());
    expect(
      (rejected.$2 as Rejected).reason,
      RejectReason.cannotAddMoves,
    );
    final won = engine.newGame(bonusLevel());
    final (wonState, _) = engine.placeFromTray(
      won,
      DieValue.four,
      const Position(0, 0),
    );
    final (wonState2, _) = engine.placeFromTray(
      wonState,
      DieValue.two,
      const Position(0, 1),
    );
    final wonFinal = wonState2;
    expect(wonFinal.isWon, isTrue);
    expect(engine.addMoves(wonFinal, 3).$2, isA<Rejected>());
    final endless = engine.newGame(
      levelFrom(id: 'endless', rows: const ['12', '34'], unlimited: true),
    );
    expect(engine.addMoves(endless, 3).$2, isA<Rejected>());
  });

  test('serialization keeps bonusMoves and the restored game works', () {
    final lost = lostState();
    final (revived, _) = engine.addMoves(lost, 3);
    final json = revived.toJson();
    expect(json['bonusMoves'], 3);
    final back = GameState.fromJson(json);
    expect(back.bonusMoves, 3);
    expect(back.movesLeft, 3);
    expect(back.status, GameStatus.playing);
    expect(back, revived);
  });

  test('old saved states without bonusMoves load with zero bonus', () {
    final fresh = engine.newGame(tinyWin());
    final json = fresh.toJson()..remove('bonusMoves');
    final back = GameState.fromJson(json);
    expect(back.bonusMoves, 0);
    expect(back.movesLeft, fresh.movesLeft);
  });
}
