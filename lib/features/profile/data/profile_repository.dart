import 'package:clock/clock.dart';

import '../../../core/storage/json_store.dart';
import '../../../core/storage/write_queue.dart';
import '../domain/player_profile.dart';
import '../domain/profile_migrations.dart';

/// Loads and saves `profile.json`. A missing file gives fresh defaults.
class ProfileRepository {
  ProfileRepository(
    this._store,
    this._queue, {
    Clock clock = const Clock(),
  }) :
       // ignore: prefer_initializing_formals
       _clock = clock;

  static const String name = 'profile';

  final JsonStore _store;
  final WriteQueue _queue;
  final Clock _clock;

  /// Fresh-install defaults stamped with the current time.
  PlayerProfile defaults() => PlayerProfile.fresh(_clock.now().toUtc());

  Future<PlayerProfile> load() async {
    try {
      final raw = await _store.read(name);
      if (raw == null) return defaults();
      final migrated = ProfileMigrations.migrate(raw);
      final profile = PlayerProfile.fromJson(migrated);
      // A fresh install that never stamped its first launch gets one now.
      if (profile.firstLaunchUtcMillis <= 0) {
        return profile.copyWith(
          firstLaunchUtcMillis: _clock.now().toUtc().millisecondsSinceEpoch,
        );
      }
      return profile;
    } catch (_) {
      return defaults();
    }
  }

  /// Schedules a debounced save through the write queue.
  void save(PlayerProfile profile) {
    _queue.scheduleWrite(name, profile.toJson());
  }

  /// Writes now and waits for it.
  Future<void> saveNow(PlayerProfile profile) =>
      _queue.writeNow(name, profile.toJson());

  Future<void> flush() => _queue.flushNow();
}
