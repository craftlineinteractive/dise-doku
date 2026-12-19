import 'package:equatable/equatable.dart';

import '../../../core/config/game_economy_config.dart';
import '../../game/domain/level_attempt.dart';
import 'heart_state.dart';

/// The result of [LeavePolicy.decide].
class LeaveDecision extends Equatable {
  const LeaveDecision({
    required this.needsConfirm,
    required this.chargesHeart,
    required this.reasonKey,
  });

  /// False only for an attempt with no accepted action: leave immediately.
  final bool needsConfirm;

  /// True when confirming deducts 1 heart (level 11+, started, not already
  /// charged, not unlimited, at least 1 heart).
  final bool chargesHeart;

  /// `leave_not_started`, `leave_progress` or `leave_heart`.
  final String reasonKey;

  @override
  List<Object?> get props => [needsConfirm, chargesHeart, reasonKey];
}

/// Pure leave policy for a level attempt.
abstract final class LeavePolicy {
  static const String reasonNotStarted = 'leave_not_started';
  static const String reasonProgress = 'leave_progress';
  static const String reasonHeart = 'leave_heart';

  /// Rules 1 to 5: an unstarted attempt is free; levels 1 to 10 and unlimited
  /// hearts are free; a started level 11+ attempt costs exactly one heart once.
  /// At 0 hearts nothing is deducted (no negative hearts) but the attempt is
  /// still marked charged by [chargeApplies].
  static LeaveDecision decide({
    required int level,
    required LevelAttempt attempt,
    required HeartState heartState,
    required DateTime now,
  }) {
    if (!attempt.hasStarted) {
      return const LeaveDecision(
        needsConfirm: false,
        chargesHeart: false,
        reasonKey: reasonNotStarted,
      );
    }
    if (chargeApplies(
      level: level,
      attempt: attempt,
      heartState: heartState,
      now: now,
    )) {
      final hasHeart = heartState.count > 0;
      return LeaveDecision(
        needsConfirm: true,
        chargesHeart: hasHeart,
        reasonKey: hasHeart ? reasonHeart : reasonProgress,
      );
    }
    return const LeaveDecision(
      needsConfirm: true,
      chargesHeart: false,
      reasonKey: reasonProgress,
    );
  }

  /// True when confirming a leave or restart must mark this attempt charged
  /// (even when hearts are already 0, so nothing is deducted).
  static bool chargeApplies({
    required int level,
    required LevelAttempt attempt,
    required HeartState heartState,
    required DateTime now,
  }) {
    if (level < GameEconomyConfig.firstHeartLevel) return false;
    if (!attempt.hasStarted) return false;
    if (attempt.heartCharged) return false;
    if (heartState.isUnlimitedAt(now)) return false;
    return true;
  }
}
