import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;

import 'audio_config.dart';
import 'audio_service.dart';
import 'jingle.dart';
import 'music_controller.dart';
import 'music_track.dart';
import 'sfx.dart';
import 'sfx_choices.dart';
import 'sfx_pool.dart';
import 'sound_player.dart';

/// Real audio service: preloads every chosen SFX variant, runs music and
/// jingles, follows settings and the app lifecycle, and degrades to silence on
/// any failure.
class AppAudioService implements AudioService {
  AppAudioService({
    required SoundPlayerFactory playerFactory,
    this.clock = const Clock(),
    this.musicEnabled = true,
    this.sfxEnabled = true,
    this.onWarning,
  }) : _factory = playerFactory;

  final SoundPlayerFactory _factory;
  final Clock clock;
  final void Function(String message)? onWarning;

  final Map<Sfx, SfxPool> _pools = {};
  final Map<Jingle, SoundPlayer> _jingles = {};
  final Map<Jingle, Duration?> _jingleDurations = {};
  MusicController? _music;

  bool musicEnabled;
  bool sfxEnabled;
  bool _initialized = false;
  bool _degraded = false;
  bool _simulatedDegraded = false;
  bool _foreground = true;
  bool _suspended = false;
  bool _disposed = false;
  bool _warned = false;
  String? _degradedReason;
  MusicTrack? _screenTrack;
  Duration? _preloadDuration;
  int _jingleToken = 0;
  Future<void>? _preloadFuture;

  bool get isInitialized => _initialized;
  bool get isSuspended => _suspended;
  Duration? get preloadDuration => _preloadDuration;
  String? get degradedReason => _degradedReason;
  @override
  bool get degraded => _degraded || _simulatedDegraded;

  @override
  Map<Jingle, Duration?> get jingleDurations =>
      Map.unmodifiable(_jingleDurations);

  bool get _canPlayMusic =>
      _initialized &&
      !degraded &&
      musicEnabled &&
      _foreground &&
      !_suspended &&
      !_disposed;

  @override
  Future<void> preload() => _preloadFuture ??= _doPreload();

  Future<void> _doPreload() async {
    final stopwatch = Stopwatch()..start();
    final created = <SoundPlayer>[];
    try {
      await _factory.configureAudioContext(
        requestsAudioFocus: AudioConfig.requestsAudioFocus,
      );
      for (final sfx in Sfx.values) {
        final players = <SoundPlayer>[];
        final path = chosenPathFor(sfx);
        final volume = AudioConfig.sfxVolume * AudioConfig.gainFor(sfx);
        for (var i = 0; i < AudioConfig.poolSizeFor(sfx); i++) {
          final player = _factory.create(kind: SoundPlayerKind.sfx);
          created.add(player);
          await player.setSource(path);
          await player.setLoop(false);
          await player.setVolume(volume);
          players.add(player);
        }
        _pools[sfx] = SfxPool(
          sfx: sfx,
          players: players,
          volume: volume,
          rateLimit: AudioConfig.rateLimitFor(sfx),
          clock: clock,
          onError: _onPlayerError,
        );
      }
      _music = MusicController(
        factory: _factory,
        musicVolume: AudioConfig.musicVolume,
        duckVolume: AudioConfig.duckVolume,
        crossfade: AudioConfig.crossfade,
        duckFade: AudioConfig.duckFade,
        stopFade: AudioConfig.musicStopFade,
        clock: clock,
        onError: _onPlayerError,
      );
      for (final jingle in Jingle.values) {
        final player = _factory.create(kind: SoundPlayerKind.jingle);
        created.add(player);
        await player.setSource(jingle.path);
        await player.setLoop(false);
        await player.setVolume(
          AudioConfig.sfxVolume * AudioConfig.gainForJingle(jingle),
        );
        Duration? duration;
        try {
          duration = await player.getDuration();
        } catch (_) {
          duration = null;
        }
        _jingles[jingle] = player;
        _jingleDurations[jingle] = duration;
      }
      _initialized = true;
    } catch (error) {
      _degraded = true;
      _degradedReason = error.toString();
      _warn('Audio disabled: $error');
      await _disposePartial(created);
    } finally {
      stopwatch.stop();
      _preloadDuration = stopwatch.elapsed;
    }
    if (_initialized && !degraded && _screenTrack != null) {
      unawaited(_music?.setTrack(_screenTrack));
    }
  }

  Future<void> _disposePartial(List<SoundPlayer> players) async {
    _pools.clear();
    _jingles.clear();
    _jingleDurations.clear();
    await _safeDispose(_music);
    _music = null;
    for (final player in players) {
      try {
        await player.dispose();
      } catch (_) {
        // Already degraded: silence is the fallback.
      }
    }
  }

  void _warn(String message) {
    if (_warned) return;
    _warned = true;
    onWarning?.call(message);
    debugPrint(message);
  }

  void _onPlayerError(Object error) {
    if (_disposed) return;
    _degraded = true;
    _degradedReason = error.toString();
    _warn('Audio disabled: $error');
  }

  @override
  void playSfx(Sfx sfx) {
    if (!_initialized ||
        degraded ||
        !sfxEnabled ||
        _suspended ||
        !_foreground ||
        _disposed) {
      return;
    }
    _pools[sfx]?.play();
  }

  @override
  Future<void> playJingle(Jingle jingle) async {
    if (!_initialized ||
        degraded ||
        !sfxEnabled ||
        _suspended ||
        !_foreground ||
        _disposed) {
      return;
    }
    final player = _jingles[jingle];
    if (player == null) return;
    final token = ++_jingleToken;
    if (_canPlayMusic) unawaited(_music?.duck());
    final done = Completer<void>();
    late StreamSubscription<SoundPlayerState> sub;
    sub = player.stateStream.listen(
      (state) {
        if (state == SoundPlayerState.completed && !done.isCompleted) {
          done.complete();
        }
      },
      onError: (_) {
        if (!done.isCompleted) done.complete();
      },
    );
    try {
      final volume = AudioConfig.sfxVolume * AudioConfig.gainForJingle(jingle);
      await player.play(volume: volume);
      final duration =
          _jingleDurations[jingle] ?? AudioConfig.jingleFallbackDuration;
      await done.future.timeout(
        duration + AudioConfig.jingleSafetyMargin,
        onTimeout: () {},
      );
    } catch (error) {
      _onPlayerError(error);
    }
    // Restore the music before waiting on subscription cleanup: the jingle is
    // over as soon as the completion event (or safety timeout) arrives.
    if (token == _jingleToken &&
        !_disposed &&
        !degraded &&
        !_suspended &&
        _foreground) {
      if (_canPlayMusic) unawaited(_music?.unduck());
    }
    await sub.cancel();
  }

  @override
  void setScreenMusic(MusicTrack? track) {
    _screenTrack = track;
    if (_canPlayMusic) unawaited(_music?.setTrack(track));
  }

  /// Applies the live settings without restarting the app.
  void setSettings({required bool music, required bool sfx}) {
    if (_disposed) return;
    if (sfx != sfxEnabled) {
      sfxEnabled = sfx;
      if (!sfx) {
        // Stop running sounds and restore music if a jingle had ducked it.
        ++_jingleToken;
        unawaited(_stopSfxAndJingles());
        if (_canPlayMusic) unawaited(_music?.unduck());
      }
    }
    if (music != musicEnabled) {
      musicEnabled = music;
      if (!_canPlayMusic) {
        unawaited(_music?.pause(fade: true));
      } else {
        _syncMusic();
      }
    }
  }

  /// Pause/resume entry for [WidgetsBindingObserver.didChangeAppLifecycleState].
  @override
  void handleLifecycle(AppLifecycleState state) {
    if (_disposed) return;
    final foreground = state == AppLifecycleState.resumed;
    if (foreground == _foreground) return;
    _foreground = foreground;
    if (!foreground) {
      ++_jingleToken;
      unawaited(_music?.pause());
      unawaited(_stopSfxAndJingles());
      if (_canPlayMusic) unawaited(_music?.unduck());
    } else if (_canPlayMusic) {
      _syncMusic();
    }
  }

  void _syncMusic() {
    final music = _music;
    if (music == null || !_canPlayMusic) return;
    unawaited(music.unduck());
    if (music.targetTrack == _screenTrack) {
      unawaited(music.resume());
    } else {
      unawaited(music.setTrack(_screenTrack));
    }
  }

  Future<void> _stopSfxAndJingles() async {
    // Snapshot first: dispose can clear the maps while a stop is awaited.
    final pools = List<SfxPool>.of(_pools.values);
    final jingles = List<SoundPlayer>.of(_jingles.values);
    for (final pool in pools) {
      await pool.stopAll();
    }
    for (final player in jingles) {
      try {
        await player.stop();
      } catch (error) {
        _onPlayerError(error);
      }
    }
  }

  @override
  void suspend() {
    if (_suspended || _disposed) return;
    _suspended = true;
    ++_jingleToken;
    unawaited(_music?.pause());
    if (_canPlayMusic) unawaited(_music?.unduck());
    unawaited(_stopSfxAndJingles());
  }

  @override
  void resume() {
    if (!_suspended || _disposed) return;
    _suspended = false;
    _syncMusic();
  }

  /// Runs [action] while audio is suspended (used around the debug fake ad).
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
  Future<void> jumpMusicNearEnd(Duration beforeEnd) async {
    if (!_canPlayMusic) return;
    await _music?.jumpNearEnd(beforeEnd);
  }

  @override
  void simulateDegraded(bool value) {
    if (_simulatedDegraded == value || _disposed) return;
    _simulatedDegraded = value;
    if (value) {
      ++_jingleToken;
      unawaited(_music?.pause());
      if (_canPlayMusic) unawaited(_music?.unduck());
      unawaited(_stopSfxAndJingles());
    } else if (_canPlayMusic) {
      _syncMusic();
    }
  }

  Future<void> _safeDispose(MusicController? music) async {
    if (music == null) return;
    try {
      await music.dispose();
    } catch (_) {
      // Disposal is best effort.
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    ++_jingleToken;
    for (final pool in _pools.values) {
      unawaited(pool.dispose());
    }
    _pools.clear();
    for (final player in _jingles.values) {
      unawaited(player.dispose().catchError((_) {}));
    }
    _jingles.clear();
    unawaited(_safeDispose(_music));
    _music = null;
  }
}
