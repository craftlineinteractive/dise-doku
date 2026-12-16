import 'dart:async';

import 'package:clock/clock.dart';

import 'music_track.dart';
import 'sound_player.dart';

class _Fade {
  _Fade({
    required this.player,
    required this.from,
    required this.to,
    required this.start,
    required this.duration,
    this.onDone,
  });

  final SoundPlayer player;
  final double from;
  final double to;
  final DateTime start;
  final Duration duration;
  final void Function()? onDone;
}

/// Loops music on two players with a cross-fade, duck/unduck, pause/resume,
/// and a fade-out stop. It never throws.
class MusicController {
  MusicController({
    required SoundPlayerFactory factory,
    required this.musicVolume,
    required this.duckVolume,
    required this.crossfade,
    required this.duckFade,
    required this.stopFade,
    this.clock = const Clock(),
    this.onError,
  }) : _players = [
         factory.create(kind: SoundPlayerKind.music),
         factory.create(kind: SoundPlayerKind.music),
       ] {
    for (final player in _players) {
      _volumes[player] = 0;
    }
  }

  static const Duration _tick = Duration(milliseconds: 16);

  final double musicVolume;
  final double duckVolume;
  final Duration crossfade;
  final Duration duckFade;
  final Duration stopFade;
  final Clock clock;
  final void Function(Object error)? onError;
  final List<SoundPlayer> _players;
  final Map<SoundPlayer, double> _volumes = {};
  final List<_Fade> _fades = [];

  Timer? _timer;
  int _active = 0;
  int _generation = 0;
  bool _paused = false;
  bool _ducked = false;
  bool _disposed = false;
  bool _hasSource = false;
  MusicTrack? _target;
  MusicTrack? _current;
  double _activeVolume = 0;

  MusicTrack? get targetTrack => _target;
  MusicTrack? get currentTrack => _current;
  bool get isPaused => _paused;
  double get activeVolume => _activeVolume;
  SoundPlayer get _activePlayer => _players[_active];
  SoundPlayer get _inactivePlayer => _players[1 - _active];
  double get _targetVolume => _ducked ? duckVolume : musicVolume;

  Future<void> setTrack(MusicTrack? track) async {
    if (_disposed) return;
    if (track == null) {
      await _fadeOutStop();
      return;
    }
    if (track == _target && track == _current && _hasSource) {
      // Same track: keep playing, never restart.
      return;
    }
    _target = track;
    final generation = ++_generation;
    final incoming = _inactivePlayer;
    final outgoing = _activePlayer;
    final hadOutgoing = _hasSource && _current != null;
    _cancelFadesFor(incoming);
    await _guard(() => incoming.stop());
    await _guard(() => incoming.setSource(track.path));
    await _guard(() => incoming.setLoop(true));
    if (_disposed || generation != _generation) return;
    final startVolume = _ducked ? duckVolume : 0.0;
    _volumes[incoming] = startVolume;
    await _guard(() => incoming.setVolume(startVolume));
    await _guard(() => incoming.play(volume: startVolume));
    if (_disposed || generation != _generation) {
      _fire(incoming.stop);
      return;
    }
    _current = track;
    _hasSource = true;
    _active = 1 - _active;
    _activeVolume = startVolume;
    _paused = false;
    _fade(incoming, _targetVolume, crossfade, updateActive: true);
    if (hadOutgoing) {
      _fade(
        outgoing,
        0,
        crossfade,
        onDone: () {
          if (outgoing != _activePlayer) _fire(outgoing.stop);
        },
      );
    } else {
      _cancelFadesFor(outgoing);
      _fire(outgoing.stop);
    }
  }

  Future<void> _fadeOutStop() async {
    _target = null;
    final generation = ++_generation;
    final outgoing = _activePlayer;
    _current = null;
    if (!_hasSource) return;
    _fade(
      outgoing,
      0,
      stopFade,
      updateActive: true,
      onDone: () {
        if (_disposed || generation != _generation) return;
        _hasSource = false;
        _fire(outgoing.stop);
      },
    );
  }

  /// Pauses music. With [fade], the active track fades out first.
  Future<void> pause({bool fade = false}) async {
    if (_disposed) return;
    if (_paused) return;
    _paused = true;
    ++_generation; // stops an in-flight setTrack from starting audio
    final active = _activePlayer;
    final inactive = _inactivePlayer;
    if (fade) {
      _cancelFadesFor(inactive);
      _fire(inactive.stop);
      _fade(
        active,
        0,
        stopFade,
        updateActive: true,
        onDone: () {
          if (!_disposed) _fire(active.pause);
        },
      );
    } else {
      _clearFades();
      _fire(active.pause);
      _fire(inactive.stop);
    }
  }

  Future<void> resume() async {
    if (_disposed || !_paused) return;
    _paused = false;
    final target = _target;
    if (target == null) return;
    if (!_hasSource || _current != target) {
      await setTrack(target);
      return;
    }
    _cancelFadesFor(_inactivePlayer);
    _fire(_inactivePlayer.stop);
    await _guard(() => _activePlayer.resume());
    if (_disposed || _paused) return;
    _fade(_activePlayer, _targetVolume, stopFade, updateActive: true);
  }

  /// Seeks the active track to [beforeEnd] before its end. Does nothing when
  /// no track plays or the player does not report a duration.
  Future<void> jumpNearEnd(Duration beforeEnd) async {
    if (_disposed || !_hasSource || _paused) return;
    try {
      final duration = await _activePlayer.getDuration();
      if (duration == null) return;
      final target = duration - beforeEnd;
      await _activePlayer.seek(
        target < Duration.zero ? Duration.zero : target,
      );
    } catch (error) {
      onError?.call(error);
    }
  }

  Future<void> duck() async {
    if (_disposed) return;
    _ducked = true;
    if (!_paused && _hasSource) {
      _fade(_activePlayer, duckVolume, duckFade, updateActive: true);
    }
  }

  Future<void> unduck() async {
    if (_disposed) return;
    _ducked = false;
    if (!_paused && _hasSource) {
      _fade(_activePlayer, musicVolume, duckFade, updateActive: true);
    }
  }

  void _fade(
    SoundPlayer player,
    double to,
    Duration duration, {
    bool updateActive = false,
    void Function()? onDone,
  }) {
    _cancelFadesFor(player);
    final current = _volumes[player] ?? 0.0;
    if (duration <= Duration.zero) {
      _setVolume(player, to, updateActive: updateActive);
      onDone?.call();
      return;
    }
    _fades.add(
      _Fade(
        player: player,
        from: current,
        to: to,
        start: clock.now(),
        duration: duration,
        onDone: onDone,
      ),
    );
    _ensureTimer();
  }

  void _setVolume(
    SoundPlayer player,
    double volume, {
    bool updateActive = false,
  }) {
    _volumes[player] = volume;
    if (updateActive && player == _activePlayer) _activeVolume = volume;
    _fire(() => player.setVolume(volume));
  }

  void _ensureTimer() {
    _timer ??= Timer.periodic(_tick, (_) => _onTick());
  }

  void _onTick() {
    if (_fades.isEmpty) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    final now = clock.now();
    final done = <_Fade>[];
    for (final fade in List<_Fade>.of(_fades)) {
      final total = fade.duration.inMicroseconds;
      final elapsed = now.difference(fade.start).inMicroseconds;
      final t = total <= 0 ? 1.0 : (elapsed / total).clamp(0.0, 1.0);
      final volume = fade.from + (fade.to - fade.from) * t;
      _setVolume(
        fade.player,
        volume,
        updateActive: fade.player == _activePlayer,
      );
      if (t >= 1.0) done.add(fade);
    }
    for (final fade in done) {
      _fades.remove(fade);
      fade.onDone?.call();
    }
    if (_fades.isEmpty) {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _cancelFadesFor(SoundPlayer player) {
    _fades.removeWhere((fade) => fade.player == player);
    if (_fades.isEmpty) {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _clearFades() {
    _fades.clear();
    _timer?.cancel();
    _timer = null;
  }

  void _fire(Future<void> Function() action) {
    try {
      unawaited(
        action().catchError((Object error) {
          onError?.call(error);
        }),
      );
    } catch (error) {
      onError?.call(error);
    }
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      onError?.call(error);
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    ++_generation;
    _clearFades();
    for (final player in _players) {
      try {
        await player.dispose();
      } catch (error) {
        onError?.call(error);
      }
    }
  }
}
