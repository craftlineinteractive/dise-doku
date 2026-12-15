import 'dart:async';

import 'package:clock/clock.dart';

import 'sfx.dart';
import 'sound_player.dart';

/// A round-robin pool for one [Sfx] role. It never throws: playback errors
/// are passed to [onError] and the pool keeps working.
class SfxPool {
  SfxPool({
    required this.sfx,
    required this.players,
    required this.volume,
    required this.rateLimit,
    this.clock = const Clock(),
    this.onError,
  });

  final Sfx sfx;
  final List<SoundPlayer> players;
  final double volume;
  final Duration rateLimit;
  final Clock clock;
  final void Function(Object error)? onError;

  int _next = 0;
  DateTime? _lastPlayed;
  bool _disposed = false;

  /// Picks the next player and starts it. Returns false when rate-limited,
  /// disposed, or empty.
  bool play() {
    if (_disposed || players.isEmpty) return false;
    final now = clock.now();
    final last = _lastPlayed;
    if (last != null && now.difference(last) < rateLimit) return false;
    final player = players[_next];
    _next = (_next + 1) % players.length;
    _lastPlayed = now;
    // Fire and forget: the caller is never blocked by audio.
    unawaited(
      player.play(volume: volume).catchError((Object error) {
        onError?.call(error);
      }),
    );
    return true;
  }

  Future<void> stopAll() async {
    for (final player in players) {
      try {
        await player.stop();
      } catch (error) {
        onError?.call(error);
      }
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    for (final player in players) {
      try {
        await player.dispose();
      } catch (error) {
        onError?.call(error);
      }
    }
  }
}
