import 'dart:async';

/// What a player is used for. SFX use low-latency playback on Android.
enum SoundPlayerKind { sfx, music, jingle }

enum SoundPlayerState { stopped, playing, paused, completed, disposed }

/// The only player API the rest of the app sees. Nothing above this file
/// imports audioplayers.
abstract interface class SoundPlayer {
  Stream<SoundPlayerState> get stateStream;

  Future<void> setSource(String assetPath);
  Future<void> play({double volume = 1.0});
  Future<void> stop();
  Future<void> pause();
  Future<void> resume();
  Future<void> setVolume(double volume);
  Future<void> setLoop(bool loop);
  Future<void> seek(Duration position);
  Future<Duration?> getDuration();
  Future<void> dispose();
}

abstract interface class SoundPlayerFactory {
  SoundPlayer create({SoundPlayerKind kind = SoundPlayerKind.sfx});

  /// Configures the platform audio context once at init.
  Future<void> configureAudioContext({required bool requestsAudioFocus});
}
