import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/data/in_progress_store.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/game/domain/level_attempt.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/level_fixtures.dart';

Map<String, Object?> _oldSave(LevelDefinition level, GameState game) {
  final json = InProgressGame(level: 1, game: game).toJson();
  json.remove('actionsAccepted');
  json.remove('heartCharged');
  return json;
}

void main() {
  group('LevelAttempt', () {
    test('defaults: not started, not charged', () {
      const attempt = LevelAttempt(level: 11, attemptId: 'a1');
      expect(attempt.actionsAccepted, 0);
      expect(attempt.hasStarted, isFalse);
      expect(attempt.heartCharged, isFalse);
    });

    test('acceptAction increments and starts the attempt', () {
      const attempt = LevelAttempt(level: 11, attemptId: 'a1');
      final started = attempt.acceptAction().acceptAction();
      expect(started.actionsAccepted, 2);
      expect(started.hasStarted, isTrue);
    });

    test('copyWith changes only the named fields', () {
      const attempt = LevelAttempt(
        level: 12,
        attemptId: 'a2',
        actionsAccepted: 2,
        heartCharged: true,
      );
      final next = attempt.copyWith(heartCharged: false);
      expect(next.level, 12);
      expect(next.attemptId, 'a2');
      expect(next.actionsAccepted, 2);
      expect(next.heartCharged, isFalse);
    });

    test('JSON round trip', () {
      const attempt = LevelAttempt(
        level: 30,
        attemptId: 'x',
        actionsAccepted: 4,
        heartCharged: true,
      );
      expect(LevelAttempt.fromJson(attempt.toJson()), attempt);
    });
  });

  group('game_in_progress.json migration for old saves', () {
    test('a fresh old save with no action loads as not started', () {
      final level = simple2();
      final game = GameController.engine.newGame(level);
      final saved = InProgressGame.fromJson(_oldSave(level, game));
      expect(saved.actionsAccepted, 0);
      expect(saved.heartCharged, isFalse);
    });

    test('an old save with a placed die loads as started', () {
      final level = simple2();
      final fresh = GameController.engine.newGame(level);
      final target = level.solution.keys.first;
      final (placed, _) = GameController.engine.placeFromTray(
        fresh,
        DieValue(level.solution[target]!),
        target,
      );
      final saved = InProgressGame.fromJson(_oldSave(level, placed));
      expect(saved.actionsAccepted, 1);
      expect(saved.heartCharged, isFalse);
    });

    test('an old save with movesUsed > 0 loads as started', () {
      final level = simple2();
      final fresh = GameController.engine.newGame(level).copyWith(movesUsed: 1);
      final saved = InProgressGame.fromJson(_oldSave(level, fresh));
      expect(saved.actionsAccepted, 1);
    });

    test('locked dice alone do not count as a player action', () {
      final level = lockedLevel();
      final fresh = GameController.engine.newGame(level);
      expect(fresh.dice.values.any((die) => die.isLocked), isTrue);
      final saved = InProgressGame.fromJson(_oldSave(level, fresh));
      expect(saved.actionsAccepted, 0);
    });

    test('an old save with history but no dice loads as started', () {
      final level = simple2();
      final fresh = GameController.engine.newGame(level);
      final snapshot = GameSnapshot(
        dice: fresh.dice,
        tray: fresh.tray,
        movesUsed: 0,
      );
      final old = _oldSave(level, fresh);
      final rawGame = Map<String, Object?>.from(old['game']! as Map);
      rawGame['history'] = [snapshot.toJson()];
      old['game'] = rawGame;
      final saved = InProgressGame.fromJson(old);
      expect(saved.actionsAccepted, 1);
    });

    test('new fields round trip through the save', () {
      final level = simple2();
      final game = GameController.engine.newGame(level).copyWith(movesUsed: 2);
      final original = InProgressGame(
        level: 1,
        game: game,
        attemptId: 'abc',
        actionsAccepted: 3,
        heartCharged: true,
      );
      final restored = InProgressGame.fromJson(original.toJson());
      expect(restored.actionsAccepted, 3);
      expect(restored.heartCharged, isTrue);
      expect(restored.attemptId, 'abc');
    });
  });
}
