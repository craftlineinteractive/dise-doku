import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ads/interstitial_policy.dart';
import '../../../core/storage/json_store.dart';
import '../../../core/storage/memory_json_store.dart';
import '../../../core/storage/write_queue.dart';
import '../../../core/time/clock_provider.dart';
import '../../game/data/in_progress_store.dart';
import '../data/profile_repository.dart';
import '../domain/player_profile.dart';

/// The one JSON store. Tests use the memory store; bootstrap overrides it with
/// the file store.
final Provider<JsonStore> storeProvider = Provider<JsonStore>(
  (ref) => MemoryJsonStore(),
);

/// The single writer for every store write.
final Provider<WriteQueue> writeQueueProvider = Provider<WriteQueue>((ref) {
  final queue = WriteQueue(ref.watch(storeProvider));
  ref.onDispose(queue.dispose);
  return queue;
});

final Provider<ProfileRepository> profileRepositoryProvider =
    Provider<ProfileRepository>((ref) {
      final Clock clock = ref.watch(clockProvider);
      return ProfileRepository(
        ref.watch(storeProvider),
        ref.watch(writeQueueProvider),
        clock: clock,
      );
    });

/// Loaded before `runApp` by bootstrap. Tests override it directly.
final Provider<PlayerProfile> initialProfileProvider =
    Provider<PlayerProfile>((ref) {
      final clock = ref.watch(clockProvider);
      return PlayerProfile.fresh(clock.now().toUtc());
    });

/// The live profile. Every change is one atomic commit and a queued save.
class ProfileController extends Notifier<PlayerProfile> {
  @override
  PlayerProfile build() => ref.watch(initialProfileProvider);

  /// Replaces the profile and schedules its save.
  void commit(PlayerProfile next) {
    state = next;
    ref.read(profileRepositoryProvider).save(next);
  }

  void markLevel1TutorialSeen() {
    if (state.level1TutorialSeen) return;
    commit(state.copyWith(level1TutorialSeen: true));
  }

  void markClearDecoysTutorialSeen() {
    if (state.clearDecoysTutorialSeen) return;
    commit(state.copyWith(clearDecoysTutorialSeen: true));
  }

  /// Marks the first-ever free Clear Decoys use. False when already used.
  bool markClearDecoysFreeUsed() {
    if (state.clearDecoysFreeUsed) return false;
    commit(state.copyWith(clearDecoysFreeUsed: true));
    return true;
  }

  /// Saves now, for a win, loss, purchase or spend.
  Future<void> flush() => ref.read(writeQueueProvider).flushNow();

  /// Records one shown interstitial: resets the completed counter and bumps
  /// the per-day count for the local date of [nowUtc].
  Future<void> recordInterstitial(DateTime nowUtc) async {
    final date = localDateKey(nowUtc.toUtc());
    final p = state;
    final today = p.interstitialsDate == date ? p.interstitialsToday + 1 : 1;
    commit(
      p.copyWith(
        lastInterstitialUtcMillis: nowUtc.toUtc().millisecondsSinceEpoch,
        completedSinceInterstitial: 0,
        interstitialsToday: today,
        interstitialsDate: date,
      ),
    );
    await flush();
  }

  /// Reset progress: fresh profile defaults (hearts full), game in progress
  /// deleted. Settings and language stay in `settings.json`.
  Future<void> resetProgress() async {
    final fresh = ref.read(profileRepositoryProvider).defaults();
    commit(fresh);
    await ref.read(inProgressStoreProvider).delete();
    await ref.read(writeQueueProvider).flushNow();
  }
}

final NotifierProvider<ProfileController, PlayerProfile> profileProvider =
    NotifierProvider<ProfileController, PlayerProfile>(ProfileController.new);

/// Progression is linear: the player always plays their current level.
final Provider<int> currentLevelProvider = Provider<int>(
  (ref) =>
      ref.watch(profileProvider.select((profile) => profile.currentLevel)),
);
