import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/storage/memory_json_store.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/data/level_repository.dart';
import 'package:disedoku/features/game/data/in_progress_store.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/level_fixtures.dart';
import '../pages/pages_test_helpers.dart';

ProviderContainer _containerFor(MemoryJsonStore store, {LevelDefinition? level}) {
  return ProviderContainer(
    overrides: [
      storeProvider.overrideWithValue(store),
      levelRepositoryProvider.overrideWithValue(
        SampleLevelRepository(level == null ? null : [level]),
      ),
    ],
  );
}

Future<void> _flush(ProviderContainer c) =>
    c.read(writeQueueProvider).flushNow();

void main() {
  group('resume through the GameController', () {
    test('a saved board is restored without undo history', () async {
      final store = MemoryJsonStore();
      final first = _containerFor(store);
      addTearDown(first.dispose);
      final c1 = first.read(gameControllerProvider.notifier);
      expect(await c1.start(12), isNull);
      final game = first.read(gameControllerProvider).game!;
      final target = game.level.solution.keys.first;
      c1.placeAt(DieValue(game.level.solution[target]!), target);
      c1.useHint();
      first.read(gameControllerProvider.notifier).setTutorialFlags(
        level1TutorialActive: false,
        clearDecoysTutorialActive: false,
      );
      await _flush(first);
      expect(first.read(gameControllerProvider).game!.movesUsed, greaterThan(0));

      // A fresh app on the same store resumes the same level.
      final second = _containerFor(store);
      addTearDown(second.dispose);
      final c2 = second.read(gameControllerProvider.notifier);
      final resumed = await c2.start(12);
      expect(resumed, isNotNull);
      expect(resumed!.level, 12);
      final restored = second.read(gameControllerProvider).game!;
      expect(restored.dieAt(target), isNotNull);
      expect(restored.movesUsed, game.movesUsed + 1);
      expect(restored.history, isEmpty);
      expect(restored.canUndo, isFalse);
      expect(second.read(gameControllerProvider).hintsUsed, 1);
    });

    test('restart deletes the save and starts a fresh board', () async {
      final store = MemoryJsonStore();
      final container = _containerFor(store, level: simple2());
      addTearDown(container.dispose);
      final controller = container.read(gameControllerProvider.notifier);
      await controller.start(1);
      final game = container.read(gameControllerProvider).game!;
      final target = game.level.solution.keys.first;
      controller.placeAt(DieValue(game.level.solution[target]!), target);
      await _flush(container);
      expect((await container.read(inProgressStoreProvider).load()), isNotNull);

      await controller.restart();
      expect((await container.read(inProgressStoreProvider).load()), isNull);
      final fresh = container.read(gameControllerProvider).game!;
      expect(fresh.dieAt(target), isNull);
      expect(fresh.movesUsed, 0);
    });

    test('a save with a different level id is ignored and deleted', () async {
      final store = MemoryJsonStore();
      final first = _containerFor(store);
      addTearDown(first.dispose);
      final c1 = first.read(gameControllerProvider.notifier);
      await c1.start(12);
      final game = first.read(gameControllerProvider).game!;
      final target = game.level.solution.keys.first;
      c1.placeAt(DieValue(game.level.solution[target]!), target);
      await _flush(first);
      expect(await store.read(InProgressStore.name), isNotNull);

      // Same number, but the repository now gives a different level id.
      final second = _containerFor(store, level: simple2());
      addTearDown(second.dispose);
      final resumed = await second.read(gameControllerProvider.notifier).start(12);
      expect(resumed, isNull);
      expect(await store.read(InProgressStore.name), isNull);
    });

    test('a corrupt save is dropped and the level starts fresh', () async {
      final store = MemoryJsonStore({
        InProgressStore.name: {'schemaVersion': 1, 'level': 12, 'game': 'x'},
      });
      final container = _containerFor(store);
      addTearDown(container.dispose);
      final controller = container.read(gameControllerProvider.notifier);
      expect(await controller.start(12), isNull);
      expect(container.read(gameControllerProvider).game, isNotNull);
      expect(await store.read(InProgressStore.name), isNull);
    });

    test('the free hint and free clear flags survive a resume', () async {
      final store = MemoryJsonStore();
      final first = _containerFor(store, level: decoyLevel());
      addTearDown(first.dispose);
      final c1 = first.read(gameControllerProvider.notifier);
      await c1.start(1);
      c1.useHint();
      c1.useClearDecoys(free: true);
      await _flush(first);

      final second = _containerFor(store, level: decoyLevel());
      addTearDown(second.dispose);
      final resumed = await second.read(gameControllerProvider.notifier).start(1);
      expect(resumed, isNotNull);
      expect(second.read(gameControllerProvider).hintsUsed, 1);
      expect(second.read(gameControllerProvider).clearUsedFree, isTrue);
    });
  });

  group('Home and NoHeartsDialog layouts with hearts running low', () {
    const sizes = <Size>[
      Size(360, 640),
      Size(390, 844),
      Size(430, 932),
    ];
    final t0 = DateTime.utc(2026, 12, 15, 12);

    for (final size in sizes) {
      testWidgets(
        'Home with 4 hearts and a countdown fits at '
        '${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
          await pumpRoute(
            tester,
            AppRoutes.homePath,
            size: size,
            frames: 6,
            overrides: [
              clockProvider.overrideWithValue(TestClockSource(t0).clock),
              initialProfileProvider.overrideWithValue(
                testProfile(
                  currentLevel: 12,
                  hearts: 4,
                  heartState: heartsWithTimer(4, t0),
                ),
              ),
            ],
          );
          expect(find.text('4/5'), findsOneWidget);
          await tester.pump(const Duration(seconds: 1));
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(milliseconds: 400));
        },
      );

      testWidgets(
        'NoHeartsDialog at 0 hearts fits at '
        '${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
          await pumpRoute(
            tester,
            AppRoutes.homePath,
            size: size,
            frames: 6,
            overrides: [
              clockProvider.overrideWithValue(TestClockSource(t0).clock),
              initialProfileProvider.overrideWithValue(
                testProfile(
                  currentLevel: 11,
                  hearts: 0,
                  heartState: heartsWithTimer(0, t0),
                ),
              ),
            ],
          );
          await tester.tap(find.text('PLAY').first);
          await pumpDialog(tester);
          expect(find.text('Out of hearts'), findsOneWidget);
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(milliseconds: 400));
        },
      );
    }
  });
}
