import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/game_economy_config.dart';
import '../../../core/feedback/app_game_events.dart';
import '../../../core/time/clock_provider.dart';
import '../../profile/application/profile_controller.dart';
import '../domain/heart_rules.dart';
import '../domain/heart_state.dart';

/// The live hearts state. Every change runs [HeartRules.sync] first, then
/// commits to the profile (which saves it).
class HeartsController extends Notifier<HeartState> {
  @override
  HeartState build() {
    final profile = ref.watch(profileProvider);
    return profile.hearts;
  }

  DateTime get _nowUtc => ref.read(clockProvider).now().toUtc();

  void _commit(HeartState next, {bool flush = true}) {
    if (next == state) return;
    final profile = ref.read(profileProvider);
    ref.read(profileProvider.notifier).commit(profile.copyWith(hearts: next));
    if (flush) ref.read(profileProvider.notifier).flush();
  }

  /// Applies refill rules from timestamps. Call on start, resume and ticks.
  ///
  /// [announceRefill] is true only from the foreground ticker, so
  /// `heartRefilled` never fires at startup or on a resume sync.
  HeartState sync({bool announceRefill = false}) {
    final before = state;
    final next = HeartRules.sync(before, _nowUtc);
    _commit(next, flush: false);
    if (announceRefill && next.count > before.count) {
      ref.read(gameEventsProvider).heartRefilled();
    }
    return next;
  }

  /// Loses one heart now. Returns true when a heart was lost.
  bool loseHeart() {
    final synced = HeartRules.sync(state, _nowUtc);
    final next = HeartRules.loseHeart(synced, _nowUtc);
    if (next == synced) return false;
    _commit(next);
    return true;
  }

  /// Adds hearts (rewarded ad: 1 heart). Returns true when a heart was added.
  /// With [grantId], the same grant pays only once.
  bool addHeart({int amount = 1, String? grantId}) {
    final profile = ref.read(profileProvider);
    if (grantId != null && profile.hasGrant(grantId)) return false;
    final synced = HeartRules.sync(state, _nowUtc);
    final next = HeartRules.addHeart(synced, _nowUtc, amount: amount);
    if (next == synced) return false;
    if (grantId == null) {
      _commit(next);
      return true;
    }
    final grants = [...profile.recentGrants, grantId];
    if (grants.length > GameEconomyConfig.recentGrantsLimit) {
      grants.removeRange(
        0,
        grants.length - GameEconomyConfig.recentGrantsLimit,
      );
    }
    ref
        .read(profileProvider.notifier)
        .commit(profile.copyWith(hearts: next, recentGrants: grants));
    ref.read(profileProvider.notifier).flush();
    return true;
  }

  /// Refunds one heart with a one-time grant id. Never exceeds the maximum;
  /// the grant is recorded even when the heart count is already full.
  bool refundHeart({required String grantId}) {
    final profile = ref.read(profileProvider);
    if (profile.hasGrant(grantId)) return false;
    final synced = HeartRules.sync(state, _nowUtc);
    final next = HeartRules.addHeart(synced, _nowUtc);
    final grants = [...profile.recentGrants, grantId];
    if (grants.length > GameEconomyConfig.recentGrantsLimit) {
      grants.removeRange(
        0,
        grants.length - GameEconomyConfig.recentGrantsLimit,
      );
    }
    ref
        .read(profileProvider.notifier)
        .commit(profile.copyWith(hearts: next, recentGrants: grants));
    ref.read(profileProvider.notifier).flush();
    return true;
  }

  /// Deducts one heart for leaving a started attempt. Idempotent through the
  /// grant id `leave-<level>-<attemptId>`; also records the grant when hearts
  /// are already 0 (no negative hearts). The profile is flushed before the
  /// caller deletes the saved game. Returns true when the charge is persisted
  /// (or was already recorded), false when the profile save failed.
  Future<bool> chargeForLeave(int level, String attemptId) async {
    final grantId = 'leave-$level-$attemptId';
    final profile = ref.read(profileProvider);
    if (profile.hasGrant(grantId)) return true;
    final now = _nowUtc;
    final synced = HeartRules.sync(state, now);
    final next = HeartRules.loseHeart(synced, now);
    final grants = [...profile.recentGrants, grantId];
    if (grants.length > GameEconomyConfig.recentGrantsLimit) {
      grants.removeRange(
        0,
        grants.length - GameEconomyConfig.recentGrantsLimit,
      );
    }
    ref
        .read(profileProvider.notifier)
        .commit(profile.copyWith(hearts: next, recentGrants: grants));
    final queue = ref.read(writeQueueProvider);
    final errorsBefore = queue.writeErrors;
    await queue.flushNow();
    if (queue.writeErrors != errorsBefore) {
      // The save failed: roll the in-memory profile back and keep the saved
      // game, so the attempt is not lost silently and is not charged twice.
      ref.read(profileProvider.notifier).commit(profile);
      return false;
    }
    return true;
  }

  /// The lose path: deducts 1 heart and records this attempt as charged
  /// (`leave-<level>-<attemptId>`) in one profile commit and flush. Unchanged
  /// hearts (unlimited or 0) still record the grant, so a later leave of the
  /// same attempt never deducts again.
  bool loseHeartForAttempt(int level, String attemptId) {
    final grantId = 'leave-$level-$attemptId';
    final profile = ref.read(profileProvider);
    final now = _nowUtc;
    final synced = HeartRules.sync(state, now);
    final next = HeartRules.loseHeart(synced, now);
    final lost = next.count < synced.count;
    var grants = profile.recentGrants;
    if (!profile.hasGrant(grantId)) {
      grants = [...grants, grantId];
      if (grants.length > GameEconomyConfig.recentGrantsLimit) {
        grants = grants.sublist(
          grants.length - GameEconomyConfig.recentGrantsLimit,
        );
      }
    }
    ref
        .read(profileProvider.notifier)
        .commit(profile.copyWith(hearts: next, recentGrants: grants));
    ref.read(profileProvider.notifier).flush();
    return lost;
  }

  /// The "+3 moves" refund re-opens the attempt: drop its charged marker so a
  /// later leave can charge again. The refund's own grant is untouched.
  void reopenAttempt(int level, String attemptId) {
    final grantId = 'leave-$level-$attemptId';
    final profile = ref.read(profileProvider);
    if (!profile.hasGrant(grantId)) return;
    final grants = [...profile.recentGrants]..remove(grantId);
    ref
        .read(profileProvider.notifier)
        .commit(profile.copyWith(recentGrants: grants));
  }

  /// Refills to the maximum.
  void refillAll() {
    final next = HeartRules.refillAll(state, _nowUtc);
    _commit(next);
  }

  /// True when [level] may start: levels 1 to 10 always, else 1 heart or
  /// unlimited hearts.
  bool canStartLevel(int level) {
    final synced = HeartRules.sync(state, _nowUtc);
    return HeartRules.canStartLevel(synced, level, _nowUtc);
  }

  /// Countdown text to the next heart, or null when hearts are full.
  String? countdownText() {
    final remaining = HeartRules.timeToNext(state, _nowUtc);
    return remaining == null ? null : HeartRules.formatCountdown(remaining);
  }
}

final NotifierProvider<HeartsController, HeartState> heartsProvider =
    NotifierProvider<HeartsController, HeartState>(HeartsController.new);

/// Ticks once per second, only while a widget listens and the app is in the
/// foreground. On resume it syncs hearts from timestamps at once.
class HeartTicker extends Notifier<int> with WidgetsBindingObserver {
  Timer? _timer;
  bool _listening = false;
  AppLifecycleState _lifecycle = AppLifecycleState.resumed;

  @override
  int build() {
    WidgetsBinding.instance.addObserver(this);
    _lifecycle =
        WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed;
    ref.onResume(() {
      _listening = true;
      // Life-cycle callbacks must not touch other providers directly.
      Future<void>.microtask(_onResume);
    });
    ref.onCancel(() {
      _listening = false;
      _stop();
    });
    ref.onDispose(() {
      _stop();
      WidgetsBinding.instance.removeObserver(this);
    });
    // The provider is created when the first widget listens: start ticking.
    _listening = true;
    Future<void>.microtask(_onResume);
    return 0;
  }

  void _onResume() {
    if (!_listening) return;
    try {
      ref.read(heartsProvider.notifier).sync();
    } catch (_) {
      // The provider was disposed meanwhile.
      return;
    }
    _start();
  }

  void _start() {
    if (!_listening || _lifecycle != AppLifecycleState.resumed) return;
    _timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_listening) return;
      state = state + 1;
      ref.read(heartsProvider.notifier).sync(announceRefill: true);
    });
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
    if (state == AppLifecycleState.resumed) {
      _onResume();
    } else {
      _stop();
    }
  }
}

final NotifierProvider<HeartTicker, int> heartTickerProvider =
    NotifierProvider<HeartTicker, int>(HeartTicker.new);
