import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

import '../audio/audio_config.dart';
import '../audio/audio_service.dart';
import 'ad_retry.dart';
import 'ad_sdk.dart';
import 'ads_config.dart';
import 'ads_mode.dart';
import 'ads_providers.dart';
import 'rewarded_ad_service.dart';

/// Real rewarded service: one preloaded ad at a time, grant only on
/// `onUserEarnedReward`, audio suspended around every attempt.
class AdmobRewardedAdService implements RewardedAdService {
  AdmobRewardedAdService({
    required this.mode,
    required this.ids,
    required this.sdk,
    required this.canShow,
    required this.audio,
    Clock clock = const Clock(),
    this.loading,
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
  final AdLoadingController? loading;
  final AdRetry retry;
  final Future<void> Function(Duration) _delay;
  final Clock _clock;
  final void Function(String message)? onWarning;

  RewardedAdHandle? _handle;
  DateTime? _loadedAt;
  bool _busy = false;
  bool _foreground = true;
  bool _disposed = false;
  bool _loadingAd = false;
  Future<void>? _loadFuture;
  int _retryToken = 0;
  DateTime? _lastEndedUtc;
  Completer<void>? _cancelWait;

  @override
  DateTime? get lastEndedUtc => _lastEndedUtc;

  @override
  Future<void> preload() {
    if (mode == AdsMode.fake || _disposed || !_foreground) {
      return Future<void>.value();
    }
    return _preload(force: false);
  }

  Future<void> _preload({required bool force}) async {
    if (_disposed) return;
    if (!force) {
      if (_handle != null) {
        if (!_isStale()) return;
        await _discardHandle();
      }
      if (_loadFuture != null) return _loadFuture;
    }
    final id = ids.rewarded;
    if (id == null) {
      _warnOnce('Rewarded ad unavailable: no ad unit ID');
      return;
    }
    if (!canShow()) return;

    _loadingAd = true;
    final done = Completer<void>();
    _loadFuture = done.future;
    RewardedAdHandle? loaded;
    try {
      loaded = await sdk.loadRewarded(id).timeout(AdsConfig.rewardedLoadTimeout);
    } catch (error) {
      loaded = null;
      _warn('Rewarded load failed: $error');
    }
    _loadingAd = false;
    _loadFuture = null;
    if (_disposed || !_foreground) {
      await loaded?.dispose();
      if (!done.isCompleted) done.complete();
      return;
    }
    if (loaded == null) {
      if (_foreground) _scheduleRetry();
      if (!done.isCompleted) done.complete();
      return;
    }
    _handle = loaded;
    _loadedAt = _clock.now().toUtc();
    retry.reset();
    if (!done.isCompleted) done.complete();
  }

  bool _isStale() {
    final loaded = _loadedAt;
    if (loaded == null) return true;
    return _clock.now().toUtc().difference(loaded) >
        AdsConfig.rewardedStaleAfter;
  }

  Future<void> _discardHandle() async {
    final handle = _handle;
    _handle = null;
    _loadedAt = null;
    if (handle != null) {
      try {
        await handle.dispose();
      } catch (_) {}
    }
  }

  void _scheduleRetry() {
    if (_disposed || !_foreground) return;
    final token = ++_retryToken;
    final wait = retry.nextDelay();
    _delay(wait).then((_) {
      if (_disposed || !_foreground || token != _retryToken) return;
      if (_handle == null && !_loadingAd) unawaited(_preload(force: false));
    });
  }

  @override
  Future<bool> showRewarded(RewardPlacement placement) async {
    if (mode == AdsMode.fake) {
      audio.suspend();
      try {
        await _delay(AudioConfig.debugAdDuration);
        return true;
      } finally {
        audio.resume();
      }
    }
    if (_busy || _disposed) return false;
    if (!canShow()) return false;
    if (ids.rewarded == null) return false;

    _busy = true;
    audio.suspend();
    try {
      final handle = await _obtainHandle();
      if (handle == null || _disposed) return false;

      final result = Completer<bool>();
      var earned = false;
      var finished = false;
      void finish(bool value) {
        if (finished) return;
        finished = true;
        if (!result.isCompleted) result.complete(value);
      }

      try {
        await handle.show(
          onEarned: () {
            earned = true;
          },
          onDismissed: () => finish(earned),
          onFailed: () => finish(false),
        );
        // Some SDK paths return from show() before callbacks arrive.
        final shown = await result.future;
        _lastEndedUtc = _clock.now().toUtc();
        return shown;
      } catch (error) {
        _warn('Rewarded show failed: $error');
        return false;
      } finally {
        _handle = null;
        _loadedAt = null;
        try {
          await handle.dispose();
        } catch (_) {}
        _lastEndedUtc ??= _clock.now().toUtc();
        // Reload right away after an attempt; failures back off.
        unawaited(_preload(force: true));
      }
    } finally {
      audio.resume();
      _busy = false;
    }
  }

  Future<RewardedAdHandle?> _obtainHandle() async {
    if (_handle != null && !_isStale()) return _handle;
    if (_handle != null) await _discardHandle();

    var cancelled = false;
    final cancel = Completer<void>();
    _cancelWait = cancel;
    loading?.show(
      onCancel: () {
        cancelled = true;
        if (!cancel.isCompleted) cancel.complete();
      },
    );
    try {
      // Start or join a load.
      final loadFuture = _preload(force: false);
      await Future.any<void>([
        loadFuture,
        cancel.future,
        _delay(AdsConfig.rewardedShowWait),
      ]).timeout(AdsConfig.rewardedShowWait, onTimeout: () {});
      if (cancelled || _disposed) return null;
      if (_handle != null && !_isStale()) return _handle;
      _warn('Rewarded ad not ready in time');
      return null;
    } finally {
      _cancelWait = null;
      loading?.hide();
    }
  }

  @override
  void handleLifecycle(bool foreground) {
    if (_disposed) return;
    _foreground = foreground;
    if (!foreground) {
      ++_retryToken;
      return;
    }
    if (_handle == null && !_busy && !_loadingAd) {
      unawaited(_preload(force: false));
    }
  }

  @override
  void dispose() {
    _disposed = true;
    ++_retryToken;
    final cancel = _cancelWait;
    if (cancel != null && !cancel.isCompleted) cancel.complete();
    unawaited(_discardHandle());
  }

  bool _warned = false;
  void _warnOnce(String message) {
    if (_warned) return;
    _warned = true;
    _warn(message);
  }

  void _warn(String message) {
    onWarning?.call(message);
    debugPrint(message);
  }
}
