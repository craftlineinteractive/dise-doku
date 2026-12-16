import 'package:clock/clock.dart';

import 'ads_config.dart';

/// Exponential backoff for ad loads: 2 s, 4 s, 8 s ... max 60 s.
///
/// Both the clock and the delay are injectable so unit tests never wait.
class AdRetry {
  AdRetry({
    this.clock = const Clock(),
    Future<void> Function(Duration)? delay,
    this.base = AdsConfig.retryBase,
    this.max = AdsConfig.retryMax,
  }) : _delay = delay ?? Future<void>.delayed;

  final Clock clock;
  final Future<void> Function(Duration) _delay;
  final Duration base;
  final Duration max;
  int _attempt = 0;

  int get attempt => _attempt;

  /// The next wait, then the attempt counter goes up.
  Duration nextDelay() {
    var wait = base;
    for (var i = 0; i < _attempt; i++) {
      wait *= 2;
      if (wait >= max) {
        wait = max;
        break;
      }
    }
    _attempt++;
    return wait > max ? max : wait;
  }

  void reset() => _attempt = 0;

  Future<void> waitNext({bool Function()? shouldWait}) async {
    final wait = nextDelay();
    if (shouldWait != null && !shouldWait()) return;
    await _delay(wait);
  }

  DateTime nowUtc() => clock.now().toUtc();
}
