import 'package:flutter/widgets.dart' show AppLifecycleState;

import 'jingle.dart';
import 'music_track.dart';
import 'sfx.dart';

/// The audio API the rest of the app uses.
abstract class AudioService {
  /// Prepares the platform context and preloads players. Safe to call twice.
  Future<void> preload();

  /// Starts a sound effect. Never blocks and never throws.
  void playSfx(Sfx sfx);

  /// Ducks music, plays the jingle, then restores the music.
  Future<void> playJingle(Jingle jingle);

  /// Cross-fades to the track for the current screen. Null fades out.
  void setScreenMusic(MusicTrack? track);

  /// Pauses music and silences SFX (for example while an ad runs).
  void suspend();

  /// Restores audio after [suspend].
  void resume();

  /// Runs [action] while audio is suspended, then resumes audio.
  Future<T> runSuspended<T>(Future<T> Function() action) async {
    suspend();
    try {
      return await action();
    } finally {
      resume();
    }
  }

  void dispose();

  /// Pause/resume entry for the app lifecycle observer.
  void handleLifecycle(AppLifecycleState state) {}

  /// True when audio is unavailable and the game runs silent.
  bool get degraded => false;

  /// Debug switch used by the Sound lab to test degraded handling.
  void simulateDegraded(bool value) {}

  /// Known jingle lengths from preload. Missing entries use the fallback.
  Map<Jingle, Duration?> get jingleDurations => const {};

  /// Seeks the active music track to [beforeEnd] before its end (Sound lab).
  Future<void> jumpMusicNearEnd(Duration beforeEnd) async {}
}

/// Silent default for tests and any host that does not start real audio.
class NoopAudioService implements AudioService {
  const NoopAudioService();

  @override
  Future<void> preload() async {}

  @override
  void playSfx(Sfx sfx) {}

  @override
  Future<void> playJingle(Jingle jingle) async {}

  @override
  void setScreenMusic(MusicTrack? track) {}

  @override
  void suspend() {}

  @override
  void resume() {}

  @override
  Future<T> runSuspended<T>(Future<T> Function() action) async {
    suspend();
    try {
      return await action();
    } finally {
      resume();
    }
  }

  @override
  void dispose() {}

  @override
  void handleLifecycle(AppLifecycleState state) {}

  @override
  bool get degraded => false;

  @override
  void simulateDegraded(bool value) {}

  @override
  Map<Jingle, Duration?> get jingleDurations => const {};

  @override
  Future<void> jumpMusicNearEnd(Duration beforeEnd) async {}
}
