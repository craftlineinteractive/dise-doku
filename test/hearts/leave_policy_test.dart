import 'package:disedoku/features/game/domain/level_attempt.dart';
import 'package:disedoku/features/hearts/domain/heart_state.dart';
import 'package:disedoku/features/hearts/domain/leave_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 19, 12);

  LeaveDecision decide({
    required int level,
    int actions = 1,
    int hearts = 3,
    bool unlimited = false,
    bool heartCharged = false,
  }) {
    final heartState = HeartState(
      count: hearts,
      unlimitedUntilUtc: unlimited
          ? now.add(const Duration(hours: 1)).millisecondsSinceEpoch
          : null,
    );
    return LeavePolicy.decide(
      level: level,
      attempt: LevelAttempt(
        level: level,
        attemptId: 'a1',
        actionsAccepted: actions,
        heartCharged: heartCharged,
      ),
      heartState: heartState,
      now: now,
    );
  }

  test('unstarted attempt is free and has no dialog at every level', () {
    for (final level in const [1, 10, 11, 50]) {
      final d = decide(level: level, actions: 0);
      expect(d.needsConfirm, isFalse, reason: 'level $level');
      expect(d.chargesHeart, isFalse);
      expect(d.reasonKey, LeavePolicy.reasonNotStarted);
    }
  });

  test('levels 1 and 10: started leave confirms progress, never a heart', () {
    for (final level in const [1, 10]) {
      for (final hearts in const [0, 1, 5]) {
        final d = decide(level: level, hearts: hearts);
        expect(d.needsConfirm, isTrue);
        expect(d.chargesHeart, isFalse);
        expect(d.reasonKey, LeavePolicy.reasonProgress);
      }
    }
  });

  test('level 11 and 50 started: charges one heart when hearts >= 1', () {
    for (final level in const [11, 50]) {
      for (final hearts in const [1, 5]) {
        final d = decide(level: level, hearts: hearts);
        expect(d.needsConfirm, isTrue);
        expect(d.chargesHeart, isTrue, reason: 'level $level hearts $hearts');
        expect(d.reasonKey, LeavePolicy.reasonHeart);
      }
    }
  });

  test('level 11 started at 0 hearts: nothing charged, progress dialog', () {
    final d = decide(level: 11, hearts: 0);
    expect(d.needsConfirm, isTrue);
    expect(d.chargesHeart, isFalse);
    expect(d.reasonKey, LeavePolicy.reasonProgress);
    // The attempt is still marked charged on confirm.
    expect(
      LeavePolicy.chargeApplies(
        level: 11,
        attempt: const LevelAttempt(
          level: 11,
          attemptId: 'a1',
          actionsAccepted: 1,
        ),
        heartState: const HeartState(count: 0),
        now: now,
      ),
      isTrue,
    );
  });

  test('unlimited hearts never charge', () {
    for (final level in const [11, 50]) {
      final d = decide(level: level, unlimited: true, hearts: 0);
      expect(d.needsConfirm, isTrue);
      expect(d.chargesHeart, isFalse);
      expect(d.reasonKey, LeavePolicy.reasonProgress);
    }
  });

  test('already charged attempt never charges again', () {
    for (final level in const [11, 50]) {
      final d = decide(level: level, heartCharged: true, hearts: 5);
      expect(d.needsConfirm, isTrue);
      expect(d.chargesHeart, isFalse);
      expect(d.reasonKey, LeavePolicy.reasonProgress);
    }
  });

  test('chargeApplies truth table', () {
    bool applies({
      int level = 11,
      int actions = 1,
      int hearts = 3,
      bool unlimited = false,
      bool charged = false,
    }) => LeavePolicy.chargeApplies(
      level: level,
      attempt: LevelAttempt(
        level: level,
        attemptId: 'a',
        actionsAccepted: actions,
        heartCharged: charged,
      ),
      heartState: HeartState(
        count: hearts,
        unlimitedUntilUtc: unlimited
            ? now.add(const Duration(hours: 1)).millisecondsSinceEpoch
            : null,
      ),
      now: now,
    );

    expect(applies(level: 10), isFalse);
    expect(applies(actions: 0), isFalse);
    expect(applies(unlimited: true), isFalse);
    expect(applies(charged: true), isFalse);
    expect(applies(hearts: 0), isTrue);
    expect(applies(hearts: 1), isTrue);
    expect(applies(level: 11), isTrue);
    expect(applies(level: 50), isTrue);
  });
}
