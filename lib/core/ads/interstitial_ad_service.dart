import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;

import '../audio/audio_service.dart';
import 'ad_retry.dart';
import 'ad_sdk.dart';
import 'ads_config.dart';
import 'ads_mode.dart';

/// Interstitial ads: preload one, show once when the page asks.
abstract interface class InterstitialService {
  bool get isReady;

  Future<void> preload();

  /// Shows the loaded ad and completes after dismissal or failure.
  Future<void> show();

  void handleLifecycle(AppLifecycleState state);

  void dispose();
}

/// Used by fake mode and tests that do not show an interstitial.
class NoopInterstitialService implements InterstitialService {
  const NoopInterstitialService();

  @override
  bool get isReady => false;

  @override
  Future<void> preload() async {}

  @override
  Future<void> show() async {}

  @override
  void handleLifecycle(AppLifecycleState state) {}

  @override
  void dispose() {}
}

/// Real interstitial implementation. Audio is suspended for the show and
/// resumed on every exit path; the ad is disposed after one show.
class AdmobInterstitialService implements InterstitialService {
  AdmobInterstitialService({
    required this.mode,
    required this.ids,
    required this.sdk,
    required this.canShow,
    required this.audio,
    Clock clock = const Clock(),
    AdRetry? retry,
    Future<void> Function(Duration)? delay,
    this.onWarning,
  }) : _clock = clock,
       _delay = delay ?? Future<void>.delayed,
       retry = retry ?? AdRetry(clock: clock, delay: delay);

  final AdsMode mode;
  final AdUnitIds ids;
  final AdSdk sdk;
  final bool Function() canShow;
  final AudioService audio;
  final AdRetry retry;
  final Future<void> Function(Duration) _delay;
  final Clock _clock;
  final void Function(String message)? onWarning;

  InterstitialAdHandle? _handle;
  DateTime? _loadedAt;
  bool _loading = false;
  bool _showing = false;
  bool _foreground = true;
  bool _disposed = false;
  int _retryToken = 0;

  @override
  bool get isReady => _handle != null && !_isStale() && !_showing;

  bool _isStale() {
    final at = _loadedAt;
    if (at == null) return true;
    return _clock.now().toUtc().difference(at) > AdsConfig.rewardedStaleAfter;
  }

  @override
  Future<void> preload() async {
    if (mode == AdsMode.fake || _disposed || !_foreground) return;
    if (_handle != null) {
      if (!_isStale()) return;
      await _discard();
    }
    if (_loading || !canShow()) return;
    final id = ids.interstitial;
    if (id == null) return;
    _loading = true;
    InterstitialAdHandle? loaded;
    try {
      loaded = await sdk.loadInterstitial(id).timeout(
        AdsConfig.rewardedLoadTimeout,
      );
    } catch (error) {
      _warn('Interstitial load failed: $error');
    }
    _loading = false;
    if (_disposed || !_foreground) {
      await loaded?.dispose();
      return;
    }
    if (loaded == null) {
      _scheduleRetry();
      return;
    }
    _handle = loaded;
    _loadedAt = _clock.now().toUtc();
    retry.reset();
  }

  void _scheduleRetry() {
    if (_disposed || !_foreground) return;
    final token = ++_retryToken;
    final wait = retry.nextDelay();
    _delay(wait).then((_) {
      if (_disposed || !_foreground || token != _retryToken) return;
      if (_handle == null && !_loading) unawaited(preload());
    });
  }

  Future<void> _discard() async {
    final old = _handle;
    _handle = null;
    _loadedAt = null;
    if (old != null) {
      try {
        await old.dispose();
      } catch (_) {}
    }
  }

  @override
  Future<void> show() async {
    if (_showing || _disposed) return;
    final handle = _handle;
    if (handle == null || _isStale()) {
      if (handle != null) await _discard();
      return;
    }
    _showing = true;
    _handle = null;
    _loadedAt = null;
    audio.suspend();
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    try {
      await handle.show(onDismissed: finish, onFailed: finish);
      await done.future;
    } catch (error) {
      _warn('Interstitial show failed: $error');
    } finally {
      try {
        await handle.dispose();
      } catch (_) {}
      audio.resume();
      _showing = false;
      unawaited(preload());
    }
  }

  @override
  void handleLifecycle(AppLifecycleState state) {
    if (_disposed) return;
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) {
      ++_retryToken;
      return;
    }
    if (_handle == null && !_loading && !_showing) unawaited(preload());
  }

  @override
  void dispose() {
    _disposed = true;
    ++_retryToken;
    unawaited(_discard());
  }

  void _warn(String message) {
    onWarning?.call(message);
    debugPrint(message);
  }
}
