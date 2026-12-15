import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/data/in_progress_store.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/core/storage/memory_json_store.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/level_fixtures.dart';

void main() {
  group('InProgressGame JSON', () {
    test('round trip keeps the board, level and flags', () {
      final level = simple2();
      final engine = GameController.engine;
      var game = engine.newGame(level);
      final target = level.solution.keys.first;
      final value = level.solution[target]!;
      final (placed, _) = engine.placeFromTray(game, DieValue(value), target);
      game = placed;
      final saved = InProgressGame(
        level: 12,
        game: game,
        freeHintUsed: true,
        clearUsedFree: true,
        level1TutorialActive: false,
        clearDecoysTutorialActive: true,
      );
      final back = InProgressGame.fromJson(saved.toJson());
      expect(back.level, 12);
      expect(back.game.level.id, level.id);
      expect(back.game.dieAt(target)!.value.value, value);
      expect(back.game.movesUsed, game.movesUsed);
      expect(back.freeHintUsed, isTrue);
      expect(back.clearUsedFree, isTrue);
      expect(back.clearDecoysTutorialActive, isTrue);
      expect(back.gameWithoutHistory.history, isEmpty);
    });

    test('undo history is stripped from the saved JSON', () {
      final level = simple2();
      final engine = GameController.engine;
      var game = engine.newGame(level);
      final keys = level.solution.keys.toList();
      final v1 = level.solution[keys[0]]!;
      final (placed, _) = engine.placeFromTray(game, DieValue(v1), keys[0]);
      game = placed;
      expect(game.history, isNotEmpty);
      final saved = InProgressGame(level: 1, game: game);
      final json = saved.toJson();
      expect((json['game']! as Map)['history'], isEmpty);
      final back = InProgressGame.fromJson(json);
      expect(back.game.history, isEmpty);
      expect(back.game.canUndo, isFalse);
    });

    test('wrong schema version throws', () {
      expect(
        () => InProgressGame.fromJson({'schemaVersion': 99, 'level': 1}),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('InProgressStore', () {
    test('saves, loads and deletes through the store', () async {
      final store = MemoryJsonStore();
      final container = ProviderContainer(
        overrides: [storeProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final saves = container.read(inProgressStoreProvider);
      final game = GameController.engine.newGame(simple2());
      saves.save(InProgressGame(level: 4, game: game));
      await container.read(writeQueueProvider).flushNow();
      final loaded = await saves.load();
      expect(loaded!.level, 4);
      await saves.delete();
      expect(await saves.load(), isNull);
    });

    test('a stale save for another level is ignored and deleted', () async {
      final store = MemoryJsonStore();
      final container = ProviderContainer(
        overrides: [storeProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final saves = container.read(inProgressStoreProvider);
      saves.save(
        InProgressGame(level: 4, game: GameController.engine.newGame(simple2())),
      );
      await container.read(writeQueueProvider).flushNow();
      expect(await saves.loadFor(5), isNull);
      expect(await store.read(InProgressStore.name), isNull);
    });

    test('a corrupt save is deleted and gives null', () async {
      final store = MemoryJsonStore({
        InProgressStore.name: {
          'schemaVersion': 1,
          'level': 4,
          'game': {'broken': true},
        },
      });
      final container = ProviderContainer(
        overrides: [storeProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final saves = container.read(inProgressStoreProvider);
      expect(await saves.load(), isNull);
      expect(await store.read(InProgressStore.name), isNull);
    });
  });
}
