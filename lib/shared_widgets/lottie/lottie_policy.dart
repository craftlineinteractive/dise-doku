import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'lottie_role.dart';

/// At most this many Lottie animations play at the same time (loops count).
const int kMaxConcurrentLottie = 2;

/// What [GameLottie] should show right now.
enum LottiePlan {
  /// Existing code-drawn fallback widget.
  fallback,

  /// A still first frame (loop role under reduce motion, or paused).
  stillFrame,

  /// A still final frame (once role under reduce motion, or no slot).
  finalFrame,

  /// Playing with its own controller.
  play,
}

/// Pure decision: fallback, static frame, or play.
LottiePlan planLottie({
  required LottieRole role,
  required bool hasComposition,
  required bool forceFallback,
  required bool reduceMotion,
  required bool admitted,
  bool play = true,
}) {
  if (!hasComposition || forceFallback) return LottiePlan.fallback;
  if (reduceMotion) {
    return role.isLoop ? LottiePlan.stillFrame : LottiePlan.finalFrame;
  }
  if (!play) return LottiePlan.stillFrame;
  if (!admitted) return LottiePlan.finalFrame;
  return LottiePlan.play;
}

/// Progress of a static frame, or null when the plan is not static.
double? staticProgressFor(LottiePlan plan) => switch (plan) {
      LottiePlan.stillFrame => 0.0,
      LottiePlan.finalFrame => 1.0,
      _ => null,
    };

/// Global counter of playing animations, capped at [kMaxConcurrentLottie].
///
/// A plain object behind a Riverpod provider: releasing a slot from a widget's
/// `dispose` must not change provider state during tree finalization.
class LottiePolicy {
  final ValueNotifier<int> _active = ValueNotifier<int>(0);
  bool _disposed = false;

  /// Live count for the lab and tests.
  ValueListenable<int> get activeListenable => _active;

  int get activeCount => _active.value;

  /// Reserves a play slot. Returns false when both slots are busy.
  bool acquire() {
    if (_disposed) return false;
    if (_active.value >= kMaxConcurrentLottie) return false;
    _active.value = _active.value + 1;
    return true;
  }

  /// Releases one slot; ignores a release at zero or after scope disposal.
  void release() {
    if (_disposed || _active.value <= 0) return;
    _active.value = _active.value - 1;
  }

  /// Test helper: back to zero.
  void reset() {
    if (!_disposed) _active.value = 0;
  }

  void dispose() {
    _disposed = true;
    _active.dispose();
  }
}

final Provider<LottiePolicy> lottiePolicyProvider = Provider<LottiePolicy>(
  (ref) {
    final policy = LottiePolicy();
    ref.onDispose(policy.dispose);
    return policy;
  },
);
