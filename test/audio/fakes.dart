import 'dart:async';

import 'package:disedoku/core/audio/audio_service.dart';
import 'package:disedoku/core/audio/jingle.dart';
import 'package:disedoku/core/audio/music_track.dart';
import 'package:disedoku/core/audio/sfx.dart';
import 'package:disedoku/core/audio/sound_player.dart';
import 'package:disedoku/core/feedback/game_events.dart';

/// Recorded player used by every audio test. No real audio starts.
class FakeSoundPlayer implements SoundPlayer {
  FakeSoundPlayer({this.kind = SoundPlayerKind.sfx, this.duration});

  final SoundPlayerKind kind;
  Duration? duration;
  final StreamController<SoundPlayerState> _states =
      StreamController<SoundPlayerState>.broadcast();

  String? source;
  final List<String> sources = [];
  bool loop = false;
  bool playing = false;
  bool paused = false;
  bool disposed = false;
  double lastVolume = 1.0;
  final List<double> volumes = [];
  int plays = 0;
  int stops = 0;
  int pauses = 0;
  int resumes = 0;
  int seeks = 0;
  Duration? lastSeek;
  bool failSetSource = false;
  bool failPlay = false;
  bool failStop = false;
  bool failPause = false;
  bool failResume = false;
  bool failDispose = false;
  bool autoCompleteOnPlay = false;

  @override
  Stream<SoundPlayerState> get stateStream => _states.stream;

  void emit(SoundPlayerState state) {
    if (!_states.isClosed) _states.add(state);
  }

  void complete() => emit(SoundPlayerState.completed);

  @override
  Future<void> setSource(String assetPath) async {
    if (failSetSource) throw StateError('setSource failed');
    source = assetPath;
    sources.add(assetPath);
  }

  @override
  Future<void> play({double volume = 1.0}) async {
    if (failPlay) throw StateError('play failed');
    plays++;
    playing = true;
    paused = false;
    lastVolume = volume;
    volumes.add(volume);
    if (autoCompleteOnPlay) emit(SoundPlayerState.completed);
  }

  @override
  Future<void> stop() async {
    if (failStop) throw StateError('stop failed');
    stops++;
    playing = false;
    paused = false;
  }

  @override
  Future<void> pause() async {
    if (failPause) throw StateError('pause failed');
    pauses++;
    playing = false;
    paused = true;
  }

  @override
  Future<void> resume() async {
    if (failResume) throw StateError('resume failed');
    resumes++;
    playing = true;
    paused = false;
  }

  @override
  Future<void> setVolume(double volume) async {
    lastVolume = volume;
    volumes.add(volume);
  }

  @override
  Future<void> setLoop(bool value) async {
    loop = value;
  }

  @override
  Future<void> seek(Duration position) async {
    seeks++;
    lastSeek = position;
  }

  @override
  Future<Duration?> getDuration() async => duration;

  @override
  Future<void> dispose() async {
    if (failDispose) throw StateError('dispose failed');
    disposed = true;
    await _states.close();
  }
}

class FakeSoundPlayerFactory implements SoundPlayerFactory {
  final List<FakeSoundPlayer> players = [];
  final List<SoundPlayerKind> kinds = [];
  int configureCalls = 0;
  bool? configuredRequestsFocus;
  bool failConfigure = false;
  final Set<String> failSourcePaths = {};
  Duration? jingleDuration = const Duration(milliseconds: 800);

  @override
  SoundPlayer create({SoundPlayerKind kind = SoundPlayerKind.sfx}) {
    final player = FakeSoundPlayer(
      kind: kind,
      duration: kind == SoundPlayerKind.jingle ? jingleDuration : null,
    );
    players.add(player);
    kinds.add(kind);
    return _WrappedPlayer(player, this);
  }

  @override
  Future<void> configureAudioContext({required bool requestsAudioFocus}) async {
    configureCalls++;
    configuredRequestsFocus = requestsAudioFocus;
    if (failConfigure) throw StateError('configure failed');
  }

  List<FakeSoundPlayer> ofKind(SoundPlayerKind kind) =>
      players.where((p) => p.kind == kind).toList();
}

class _WrappedPlayer implements SoundPlayer {
  _WrappedPlayer(this._player, this._factory);

  final FakeSoundPlayer _player;
  final FakeSoundPlayerFactory _factory;

  @override
  Stream<SoundPlayerState> get stateStream => _player.stateStream;

  @override
  Future<void> setSource(String assetPath) async {
    if (_factory.failSourcePaths.contains(assetPath)) {
      throw StateError('missing asset $assetPath');
    }
    return _player.setSource(assetPath);
  }

  @override
  Future<void> play({double volume = 1.0}) => _player.play(volume: volume);

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.resume();

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> setLoop(bool loop) => _player.setLoop(loop);

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<Duration?> getDuration() => _player.getDuration();

  @override
  Future<void> dispose() => _player.dispose();
}

/// Records every call for event and UI tests.
class FakeAudioService extends AudioService {
  final List<Sfx> sfx = [];
  final List<Jingle> jingles = [];
  final List<MusicTrack?> screenMusic = [];
  int preloads = 0;
  int suspends = 0;
  int resumes = 0;
  int disposes = 0;
  final List<Duration> musicJumps = [];
  bool _degraded = false;

  @override
  Map<Jingle, Duration?> jingleDurations = const {};

  @override
  Future<void> jumpMusicNearEnd(Duration beforeEnd) async {
    if (_degraded) return;
    musicJumps.add(beforeEnd);
  }

  @override
  bool get degraded => _degraded;

  @override
  void simulateDegraded(bool value) => _degraded = value;

  @override
  Future<void> preload() async {
    preloads++;
  }

  @override
  void playSfx(Sfx effect) {
    if (_degraded) return;
    sfx.add(effect);
  }

  @override
  Future<void> playJingle(Jingle jingle) async {
    if (_degraded) return;
    jingles.add(jingle);
  }

  @override
  void setScreenMusic(MusicTrack? track) {
    screenMusic.add(track);
  }

  @override
  void suspend() => suspends++;

  @override
  void resume() => resumes++;

  @override
  void dispose() => disposes++;
}

/// Records each game event name in call order.
class FakeGameEvents implements GameEvents {
  final List<String> log = [];

  @override
  void dieLifted() => log.add('dieLifted');

  @override
  void dieDropped() => log.add('dieDropped');

  @override
  void dieReturnedToTray() => log.add('dieReturnedToTray');

  @override
  void placeRejected() => log.add('placeRejected');

  @override
  void clueMatched() => log.add('clueMatched');

  @override
  void hintPlaced() => log.add('hintPlaced');

  @override
  void undoUsed() => log.add('undoUsed');

  @override
  void clearDecoysUsed() => log.add('clearDecoysUsed');

  @override
  void revealUsed() => log.add('revealUsed');

  @override
  void levelFinished(int diceCount) => log.add('levelFinished:$diceCount');

  @override
  void levelLost() => log.add('levelLost');

  @override
  void heartRefilled() => log.add('heartRefilled');

  @override
  void rewardClaimed({required bool includesCoins}) =>
      log.add('rewardClaimed:$includesCoins');

  @override
  void coinsEarned() => log.add('coinsEarned');

  @override
  void restartOrHomeConfirm() => log.add('restartOrHomeConfirm');
}
