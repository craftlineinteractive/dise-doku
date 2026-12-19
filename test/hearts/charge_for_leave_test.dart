import 'package:clock/clock.dart';
import 'package:disedoku/core/storage/memory_json_store.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/data/in_progress_store.dart';
import 'package:disedoku/features/hearts/application/hearts_controller.dart';
import 'package:disedoku/features/hearts/domain/heart_state.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/level_fixtures.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 19, 12);

  ProviderContainer makeContainer(
    MemoryJsonStore store, {
    int hearts = 3,
    int? nextRefillAtUtc,
  }) {
    final container = ProviderContainer(
      overrides: [
        storeProvider.overrideWithValue(store),
        clockProvider.overrideWithValue(Clock(() => t0)),
        initialProfileProvider.overrideWithValue(
          PlayerProfile(
            hearts: HeartState(
              count: hearts,
              nextRefillAtUtc: nextRefillAtUtc,
              lastSeenUtc: t0.millisecondsSinceEpoch,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test(
    'chargeForLeave deducts one heart, starts the timer and records the grant',
    () async {
      final store = MemoryJsonStore();
      final c = makeContainer(store);
      final hearts = c.read(heartsProvider.notifier);

      final ok = await hearts.chargeForLeave(11, 'a1');
      expect(ok, isTrue);
      final profile = c.read(profileProvider);
      expect(profile.hearts.count, 2);
      expect(
        profile.hearts.nextRefillAtUtc,
        t0.millisecondsSinceEpoch + 30 * 60 * 1000,
      );
      expect(profile.hasGrant('leave-11-a1'), isTrue);
      expect(store.writeLog, contains('profile'));
    },
  );

  test('chargeForLeave is idempotent for the same attempt', () async {
    final store = MemoryJsonStore();
    final c = makeContainer(store);
    final hearts = c.read(heartsProvider.notifier);

    expect(await hearts.chargeForLeave(11, 'a1'), isTrue);
    expect(await hearts.chargeForLeave(11, 'a1'), isTrue);
    expect(c.read(profileProvider).hearts.count, 2);
    expect(
      c.read(profileProvider).recentGrants.where((g) => g == 'leave-11-a1'),
      hasLength(1),
    );

    // A new attempt on the same level charges again.
    expect(await hearts.chargeForLeave(11, 'a2'), isTrue);
    expect(c.read(profileProvider).hearts.count, 1);
  });

  test('chargeForLeave keeps an existing refill timer unchanged', () async {
    final store = MemoryJsonStore();
    final existing = t0.add(const Duration(minutes: 10)).millisecondsSinceEpoch;
    final c = makeContainer(store, nextRefillAtUtc: existing);
    await c.read(heartsProvider.notifier).chargeForLeave(11, 'a1');
    expect(c.read(profileProvider).hearts.count, 2);
    expect(c.read(profileProvider).hearts.nextRefillAtUtc, existing);
  });

  test(
    'at 0 hearts nothing is deducted but the attempt is marked charged',
    () async {
      final store = MemoryJsonStore();
      final timer = t0.add(const Duration(minutes: 5)).millisecondsSinceEpoch;
      final c = makeContainer(store, hearts: 0, nextRefillAtUtc: timer);
      final hearts = c.read(heartsProvider.notifier);

      expect(await hearts.chargeForLeave(11, 'a1'), isTrue);
      expect(c.read(profileProvider).hearts.count, 0);
      expect(c.read(profileProvider).hearts.nextRefillAtUtc, timer);
      expect(c.read(profileProvider).hasGrant('leave-11-a1'), isTrue);
    },
  );

  test(
    'crash order: a failed profile save keeps the saved game and rolls back',
    () async {
      final store = MemoryJsonStore();
      final c = makeContainer(store);
      final level = simple2();
      final game = GameController.engine.newGame(level);
      c
          .read(inProgressStoreProvider)
          .save(InProgressGame(level: 11, game: game, attemptId: 'a1'));
      await c.read(writeQueueProvider).flushNow();
      expect(await store.read(InProgressStore.name), isNotNull);

      store.failWrites = true;
      final ok = await c.read(heartsProvider.notifier).chargeForLeave(11, 'a1');
      expect(ok, isFalse, reason: 'profile flush failed');
      expect(c.read(profileProvider).hearts.count, 3, reason: 'rolled back');
      expect(c.read(profileProvider).hasGrant('leave-11-a1'), isFalse);
      expect(
        await store.read(InProgressStore.name),
        isNotNull,
        reason: 'caller keeps the saved game when the profile did not save',
      );

      store.failWrites = false;
      final retry = await c
          .read(heartsProvider.notifier)
          .chargeForLeave(11, 'a1');
      expect(retry, isTrue);
      expect(c.read(profileProvider).hearts.count, 2);
      // The profile write is on disk before the saved game is deleted.
      await c.read(inProgressStoreProvider).delete();
      final profileIndex = store.writeLog.lastIndexOf('profile');
      final deleteIndex = store.writeLog.indexOf(
        'delete:${InProgressStore.name}',
      );
      expect(profileIndex, isNonNegative);
      expect(deleteIndex, greaterThan(profileIndex));
      expect(await store.read(InProgressStore.name), isNull);
    },
  );

  test(
    'lose then leave never double charges; refund re-opens the attempt',
    () async {
      final store = MemoryJsonStore();
      final c = makeContainer(store, hearts: 3);
      final hearts = c.read(heartsProvider.notifier);

      final lost = hearts.loseHeartForAttempt(13, 'a1');
      expect(lost, isTrue);
      expect(c.read(profileProvider).hearts.count, 2);
      expect(c.read(profileProvider).hasGrant('leave-13-a1'), isTrue);

      // Leaving the same attempt again (after a loss) does not charge.
      await hearts.chargeForLeave(13, 'a1');
      expect(c.read(profileProvider).hearts.count, 2);

      // +3 moves refund re-opens the attempt: a later leave charges once.
      hearts.reopenAttempt(13, 'a1');
      expect(c.read(profileProvider).hasGrant('leave-13-a1'), isFalse);
      expect(await hearts.chargeForLeave(13, 'a1'), isTrue);
      expect(c.read(profileProvider).hearts.count, 1);
      expect(await hearts.chargeForLeave(13, 'a1'), isTrue);
      expect(c.read(profileProvider).hearts.count, 1);
    },
  );

  test(
    'loseHeartForAttempt records the grant at 0 hearts without going negative',
    () {
      final store = MemoryJsonStore();
      final c = makeContainer(store, hearts: 0);
      final hearts = c.read(heartsProvider.notifier);
      expect(hearts.loseHeartForAttempt(13, 'a1'), isFalse);
      expect(c.read(profileProvider).hearts.count, 0);
      expect(c.read(profileProvider).hasGrant('leave-13-a1'), isTrue);
    },
  );
}
