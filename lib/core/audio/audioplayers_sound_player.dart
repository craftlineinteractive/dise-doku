import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import 'sound_player.dart';

/// The only file in the app that imports audioplayers.
class AudioplayersSoundPlayerFactory implements SoundPlayerFactory {
  const AudioplayersSoundPlayerFactory();

  @override
  SoundPlayer create({SoundPlayerKind kind = SoundPlayerKind.sfx}) =>
      AudioplayersSoundPlayer(kind: kind);

  @override
  Future<void> configureAudioContext({required bool requestsAudioFocus}) {
    return AudioPlayer.global.setAudioContext(
      AudioContext(
        android: AudioContextAndroid(
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.game,
          audioFocus: requestsAudioFocus
              ? AndroidAudioFocus.gain
              : AndroidAudioFocus.none,
        ),
        iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
      ),
    );
  }
}

class AudioplayersSoundPlayer implements SoundPlayer {
  AudioplayersSoundPlayer({required SoundPlayerKind kind})
    : _player = AudioPlayer() {
    _states = StreamController<SoundPlayerState>.broadcast();
    _modeReady = _configure(kind);
    _completeSub = _player.onPlayerComplete.listen(
      (_) => _emit(SoundPlayerState.completed),
    );
  }

  final AudioPlayer _player;
  late final StreamController<SoundPlayerState> _states;
  late final Future<void> _modeReady;
  late final StreamSubscription<void> _completeSub;
  bool _disposed = false;

  Future<void> _configure(SoundPlayerKind kind) async {
    // lowLatency (SoundPool) is Android-only and has no completion, duration,
    // or seek events. Only short SFX use it.
    await _player.setPlayerMode(
      kind == SoundPlayerKind.sfx
          ? PlayerMode.lowLatency
          : PlayerMode.mediaPlayer,
    );
    await _player.setReleaseMode(ReleaseMode.stop);
  }

  void _emit(SoundPlayerState state) {
    if (!_disposed && !_states.isClosed) _states.add(state);
  }

  /// AudioCache has the default prefix `assets/`.
  String _relative(String assetPath) =>
      assetPath.startsWith('assets/') ? assetPath.substring(7) : assetPath;

  @override
  Stream<SoundPlayerState> get stateStream => _states.stream;

  @override
  Future<void> setSource(String assetPath) async {
    await _modeReady;
    await _player.setSource(AssetSource(_relative(assetPath)));
    _emit(SoundPlayerState.stopped);
  }

  @override
  Future<void> play({double volume = 1.0}) async {
    await _modeReady;
    await _player.setVolume(volume);
    await _player.resume();
    _emit(SoundPlayerState.playing);
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    _emit(SoundPlayerState.stopped);
  }

  @override
  Future<void> pause() async {
    await _player.pause();
    _emit(SoundPlayerState.paused);
  }

  @override
  Future<void> resume() async {
    await _player.resume();
    _emit(SoundPlayerState.playing);
  }

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> setLoop(bool loop) async {
    await _modeReady;
    // ReleaseMode.stop keeps the source ready for the next play; release
    // would drop it after completion.
    await _player.setReleaseMode(loop ? ReleaseMode.loop : ReleaseMode.stop);
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<Duration?> getDuration() async {
    await _modeReady;
    return _player.getDuration();
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _completeSub.cancel();
    await _player.dispose();
    await _states.close();
  }
}
