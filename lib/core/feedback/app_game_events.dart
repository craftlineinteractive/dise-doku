import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/application/settings_controller.dart';
import '../audio/audio_config.dart';
import '../audio/audio_providers.dart';
import '../audio/audio_service.dart';
import '../audio/jingle.dart';
import '../audio/sfx.dart';
import 'game_events.dart';
import 'ui_feedback.dart';
import 'ui_feedback_provider.dart';

/// Real game events: each method plays one sound (when SFX is on) and one
/// haptic (when haptics are on). Reduce motion skips the finish-hop stagger.
class AppGameEvents implements GameEvents {
  AppGameEvents({
    required this.audio,
    required this.haptics,
    required this.sfxEnabled,
    required this.hapticsEnabled,
    required this.reduceMotion,
  });

  final AudioService audio;
  final UiFeedback haptics;
  final bool sfxEnabled;
  final bool hapticsEnabled;
  final bool reduceMotion;

  final List<Timer> _timers = [];
  bool _disposed = false;
  bool _droppedThisAction = false;

  void _sfx(Sfx sfx) {
    if (sfxEnabled) audio.playSfx(sfx);
  }

  void _jingle(Jingle jingle) {
    if (sfxEnabled) unawaited(audio.playJingle(jingle));
  }

  void _light() {
    if (hapticsEnabled) haptics.lightImpact();
  }

  void _medium() {
    if (hapticsEnabled) haptics.mediumImpact();
  }

  void _heavy() {
    if (hapticsEnabled) haptics.heavyImpact();
  }

  void _selection() {
    if (hapticsEnabled) haptics.selectionClick();
  }

  void _success() {
    if (hapticsEnabled) haptics.success();
  }

  @override
  void dieLifted() {
    _sfx(Sfx.pickupDie);
    _selection();
  }

  @override
  void dieDropped() {
    _sfx(Sfx.placeDie);
    _light();
    _droppedThisAction = true;
    // Clear after the synchronous action finishes. clueMatched in the same
    // action sees the flag and keeps the one haptic from dieDropped.
    scheduleMicrotask(() => _droppedThisAction = false);
  }

  @override
  void dieReturnedToTray() {
    _sfx(Sfx.pickupDie);
    _selection();
  }

  @override
  void placeRejected() {
    _sfx(Sfx.invalid);
    _medium();
  }

  @override
  void clueMatched() {
    _sfx(Sfx.tileGreen);
    if (!_droppedThisAction) _light();
  }

  @override
  void hintPlaced() {
    _sfx(Sfx.hint);
    _medium();
  }

  @override
  void undoUsed() {
    _sfx(Sfx.undo);
    _selection();
  }

  @override
  void clearDecoysUsed() {
    _sfx(Sfx.whoosh);
    _medium();
  }

  @override
  void revealUsed() {
    _sfx(Sfx.hint);
    _selection();
  }

  @override
  void levelFinished(int diceCount) {
    _jingle(Jingle.win);
    if (reduceMotion) {
      // One success bump, no stagger.
      _heavy();
      return;
    }
    final ticks = diceCount > 12 ? (diceCount / 2).ceil() : diceCount;
    if (ticks <= 0) return;
    for (var i = 0; i < ticks; i++) {
      final last = i == ticks - 1;
      final timer = Timer(Duration(milliseconds: 40 + i * 30), () {
        if (_disposed) return;
        if (last) {
          _heavy();
        } else {
          _light();
        }
      });
      _timers.add(timer);
    }
  }

  @override
  void levelLost() {
    _jingle(Jingle.lose);
    _heavy();
    if (!sfxEnabled) return;
    _timers.add(
      Timer(AudioConfig.heartLostDelay, () {
        if (!_disposed) audio.playSfx(Sfx.heartLost);
      }),
    );
  }

  @override
  void heartRefilled() {
    _sfx(Sfx.heartRefill);
    _light();
  }

  @override
  void rewardClaimed({required bool includesCoins}) {
    _jingle(Jingle.reward);
    if (includesCoins) _sfx(Sfx.coin);
    _success();
  }

  @override
  void coinsEarned() {
    _sfx(Sfx.coin);
  }

  @override
  void restartOrHomeConfirm() {
    _sfx(Sfx.whoosh);
  }

  void dispose() {
    _disposed = true;
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
  }
}

/// Real game events, rebuilt when the sfx, haptics or reduce-motion setting
/// changes. Tests override this provider with [FakeGameEvents].
final Provider<GameEvents> gameEventsProvider = Provider<GameEvents>((ref) {
  final events = AppGameEvents(
    audio: ref.watch(audioServiceProvider),
    haptics: ref.watch(uiFeedbackProvider),
    sfxEnabled: ref.watch(settingsProvider.select((s) => s.sfx)),
    hapticsEnabled: ref.watch(settingsProvider.select((s) => s.haptics)),
    reduceMotion: ref.watch(settingsProvider.select((s) => s.reduceMotion)),
  );
  ref.onDispose(events.dispose);
  return events;
});
