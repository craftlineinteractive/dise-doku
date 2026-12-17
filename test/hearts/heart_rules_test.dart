import 'package:disedoku/features/hearts/domain/heart_rules.dart';
import 'package:disedoku/features/hearts/domain/heart_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 15, 10);
  DateTime at(int minutes, [int seconds = 0]) =>
      t0.add(Duration(minutes: minutes, seconds: seconds));

  group('sync', () {
    test('full hearts have no timer', () {
      final state = HeartRules.sync(const HeartState.full(), t0);
      expect(state.count, 5);
      expect(state.nextRefillAtUtc, isNull);
      expect(state.lastSeenUtc, t0.millisecondsSinceEpoch);
    });

    test('a partial state with no timer starts the timer now', () {
      final state = HeartRules.sync(
        const HeartState(count: 2),
        t0,
      );
      expect(state.count, 2);
      expect(
        state.nextRefillAtUtc,
        t0.millisecondsSinceEpoch + 30 * 60 * 1000,
      );
    });

    test('grants one heart after exactly 30 minutes', () {
      final start = HeartRules.loseHeart(const HeartState.full(), t0);
      expect(start.count, 4);
      final at2999 = HeartRules.sync(start, at(29, 59));
      expect(at2999.count, 4, reason: 'not at 29:59');
      expect(at2999.nextRefillAtUtc, start.nextRefillAtUtc);
      final at30 = HeartRules.sync(start, at(30));
      expect(at30.count, 5);
      expect(at30.nextRefillAtUtc, isNull, reason: 'cap clears the timer');
    });

    test('several intervals grant several hearts and carry the remainder', () {
      final start = HeartRules.loseHeart(const HeartState.full(), t0);
      // 4 hearts at t0, next at t0+30. At t0+75 two hearts are due.
      final state = HeartRules.sync(start, at(75));
      expect(state.count, 5 < 4 + 2 ? 5 : 4 + 2); // capped at 5
      // Start lower to see the remainder.
      final low = HeartState(
        count: 0,
        nextRefillAtUtc: t0.millisecondsSinceEpoch + 30 * 60 * 1000,
        lastSeenUtc: t0.millisecondsSinceEpoch,
      );
      final after75 = HeartRules.sync(low, at(75));
      expect(after75.count, 2);
      expect(
        after75.nextRefillAtUtc,
        t0.millisecondsSinceEpoch + 90 * 60 * 1000,
        reason: 'next heart at t0+90 carries the 15 minute remainder',
      );
      final after119 = HeartRules.sync(after75, at(119));
      expect(after119.count, 3, reason: 'the t0+90 heart arrived');
      expect(
        after119.nextRefillAtUtc,
        t0.millisecondsSinceEpoch + 120 * 60 * 1000,
      );
      final after120 = HeartRules.sync(after119, at(120));
      expect(after120.count, 4);
      expect(
        after120.nextRefillAtUtc,
        t0.millisecondsSinceEpoch + 150 * 60 * 1000,
      );
    });

    test('cap at 5 clears the timer', () {
      final low = HeartState(
        count: 1,
        nextRefillAtUtc: t0.millisecondsSinceEpoch + 30 * 60 * 1000,
      );
      final state = HeartRules.sync(low, at(150));
      expect(state.count, 5);
      expect(state.nextRefillAtUtc, isNull);
    });

    test('losing at zero hearts does nothing', () {
      final zero = HeartState(
        count: 0,
        nextRefillAtUtc: t0.millisecondsSinceEpoch + 30 * 60 * 1000,
        lastSeenUtc: t0.millisecondsSinceEpoch,
      );
      final after = HeartRules.loseHeart(zero, at(5));
      expect(after, zero);
    });

    test('losing the first heart sets the timer to now + 30 minutes', () {
      final state = HeartRules.loseHeart(const HeartState.full(), at(10));
      expect(state.count, 4);
      expect(
        state.nextRefillAtUtc,
        at(10).millisecondsSinceEpoch + 30 * 60 * 1000,
      );
    });

    test('losing another heart keeps the running timer', () {
      final first = HeartRules.loseHeart(const HeartState.full(), at(0));
      final second = HeartRules.loseHeart(first, at(10));
      expect(second.count, 3);
      expect(second.nextRefillAtUtc, first.nextRefillAtUtc);
    });

    test('clock rollback grants nothing and does not shift the timer', () {
      final start = HeartRules.loseHeart(const HeartState.full(), t0);
      final back = HeartRules.sync(start, t0.subtract(const Duration(hours: 1)));
      expect(back.count, 4);
      expect(back.nextRefillAtUtc, start.nextRefillAtUtc);
      expect(back.lastSeenUtc, start.lastSeenUtc);
    });

    test('time moving forward again resumes correctly', () {
      final start = HeartRules.loseHeart(const HeartState.full(), t0);
      // Rolled back to t0-60, then real time at t0+31.
      final back = HeartRules.sync(start, at(-60));
      expect(back.lastSeenUtc, start.lastSeenUtc);
      final forward = HeartRules.sync(back, at(31));
      expect(forward.count, 5);
      expect(forward.nextRefillAtUtc, isNull);
    });

    test('rollback before the timer does not push it earlier', () {
      final start = HeartRules.loseHeart(const HeartState.full(), t0);
      final state = HeartRules.sync(
        start.copyWith(lastSeenUtc: at(10).millisecondsSinceEpoch),
        at(5),
      );
      expect(state.nextRefillAtUtc, start.nextRefillAtUtc);
      expect(state.lastSeenUtc, at(10).millisecondsSinceEpoch);
    });

    test('unlimited hearts are not lost', () {
      final unlimited = HeartState(
        count: 0,
        nextRefillAtUtc: t0.millisecondsSinceEpoch + 30 * 60 * 1000,
        unlimitedUntilUtc: at(60).millisecondsSinceEpoch,
      );
      expect(unlimited.isUnlimitedAt(t0), isTrue);
      final after = HeartRules.loseHeart(unlimited, t0);
      expect(after, unlimited);
      expect(HeartRules.canStartLevel(unlimited, 50, t0), isTrue);
      // After the window ends, hearts work normally again.
      final later = at(61);
      expect(unlimited.isUnlimitedAt(later), isFalse);
    });

    test('unlimited hearts freeze the refill timer and resume at expiry', () {
      final lost = HeartRules.loseHeart(const HeartState.full(), t0);
      // 4 hearts, timer at t0+30. Buy unlimited at t0+10 for one hour.
      final boughtAt = at(10);
      final until = at(70); // t0+10 + 60 min
      var state = lost.copyWith(
        unlimitedUntilUtc: until.millisecondsSinceEpoch,
      );
      state = HeartRules.sync(state, boughtAt);
      final frozenNext = state.nextRefillAtUtc!;
      // 20 minutes remain. A tick at t0+40 must not refill or advance count.
      state = HeartRules.sync(state, at(40));
      expect(state.count, 4);
      expect(state.nextRefillAtUtc, frozenNext);
      // Still unlimited at t0+69.
      state = HeartRules.sync(state, at(69));
      expect(state.count, 4);
      expect(HeartRules.timeToNext(state, at(69)), isNull);
      // Expiry at t0+70, timer still has 20 minutes left (t0+90).
      state = HeartRules.sync(state, until);
      expect(state.isUnlimitedAt(until), isFalse);
      expect(state.unlimitedUntilUtc, isNull);
      expect(state.count, 4);
      expect(state.nextRefillAtUtc, at(90).millisecondsSinceEpoch);
      // One heart arrives at t0+90.
      final refilled = HeartRules.sync(state, at(90));
      expect(refilled.count, 5);
    });

    test('unlimited hearts expiring while the app is closed resume frozen', () {
      final lost = HeartRules.loseHeart(const HeartState.full(), t0);
      // Timer at t0+30. Unlimited from t0+10 to t0+70.
      var state = lost.copyWith(
        unlimitedUntilUtc: at(70).millisecondsSinceEpoch,
      );
      state = HeartRules.sync(state, at(10));
      // Closed after t0+20 (10 min left on timer). Reopen t0+75.
      state = HeartRules.sync(state, at(20));
      final reopened = HeartRules.sync(state, at(75));
      // Timer was frozen with 20 min left at expiry t0+70 -> t0+90.
      expect(reopened.count, 4);
      expect(reopened.unlimitedUntilUtc, isNull);
      expect(reopened.nextRefillAtUtc, at(90).millisecondsSinceEpoch);
      // Reopen much later: only time after t0+90 counts (t0+120 = +1 heart).
      final later = HeartRules.sync(reopened, at(115));
      expect(later.count, 5);
      expect(later.nextRefillAtUtc, isNull);
    });

    test('clock rollback does not extend unlimited or grant hearts', () {
      var state = HeartState(
        count: 3,
        nextRefillAtUtc: at(30).millisecondsSinceEpoch,
        lastSeenUtc: at(20).millisecondsSinceEpoch,
        unlimitedUntilUtc: at(70).millisecondsSinceEpoch,
      );
      final back = HeartRules.sync(state, at(5));
      expect(back, state, reason: 'rollback is a no-op');
      // Moving forward to expiry still uses the original window.
      state = HeartRules.sync(state, at(70));
      expect(state.unlimitedUntilUtc, isNull);
      expect(state.nextRefillAtUtc, at(80).millisecondsSinceEpoch);
    });

    test('stacking unlimited extends from the current end', () {
      final base = HeartState(
        count: 0,
        lastSeenUtc: t0.millisecondsSinceEpoch,
        unlimitedUntilUtc: at(60).millisecondsSinceEpoch,
      );
      final nowMs = at(10).millisecondsSinceEpoch;
      final current = base.unlimitedUntilUtc!;
      final extended = (current > nowMs ? current : nowMs) + 60 * 60 * 1000;
      final stacked = base.copyWith(unlimitedUntilUtc: extended);
      expect(stacked.isUnlimitedAt(at(119)), isTrue);
      expect(HeartRules.loseHeart(stacked, at(30)), stacked);
    });

    test('JSON round trip', () {
      final state = HeartState(
        count: 3,
        nextRefillAtUtc: 123456,
        lastSeenUtc: 100,
        unlimitedUntilUtc: 999,
      );
      expect(HeartState.fromJson(state.toJson()), state);
      expect(
        HeartState.fromJson(const {}).count,
        5,
      );
    });
  });

  group('level start rules', () {
    test('levels 1 to 10 always start, even at 0 hearts', () {
      const zero = HeartState(count: 0);
      expect(HeartRules.canStartLevel(zero, 1, t0), isTrue);
      expect(HeartRules.canStartLevel(zero, 10, t0), isTrue);
      expect(HeartRules.canStartLevel(zero, 11, t0), isFalse);
      expect(HeartRules.canStartLevel(zero, 100, t0), isFalse);
    });

    test('level 11 starts with 1 heart', () {
      expect(
        HeartRules.canStartLevel(const HeartState(count: 1), 11, t0),
        isTrue,
      );
    });
  });

  group('addHeart, refillAll and timeToNext', () {
    test('addHeart adds one and clears the timer at the cap', () {
      final state = HeartRules.addHeart(
        const HeartState(count: 4, nextRefillAtUtc: 999),
        t0,
      );
      expect(state.count, 5);
      expect(state.nextRefillAtUtc, isNull);
    });

    test('addHeart starts the timer when a partial state had none', () {
      final state = HeartRules.addHeart(const HeartState(count: 0), t0);
      expect(state.count, 1);
      expect(state.nextRefillAtUtc, isNotNull);
    });

    test('refillAll fills to the max and clears the timer', () {
      final state = HeartRules.refillAll(
        const HeartState(count: 1, nextRefillAtUtc: 123),
        t0,
      );
      expect(state.count, 5);
      expect(state.nextRefillAtUtc, isNull);
    });

    test('timeToNext is null when full and counts down otherwise', () {
      expect(HeartRules.timeToNext(const HeartState.full(), t0), isNull);
      final lost = HeartRules.loseHeart(const HeartState.full(), t0);
      expect(
        HeartRules.timeToNext(lost, t0),
        const Duration(minutes: 30),
      );
      expect(
        HeartRules.timeToNext(lost, at(10)),
        const Duration(minutes: 20),
      );
      expect(HeartRules.timeToNext(lost, at(31)), Duration.zero);
    });

    test('formatCountdown uses Western mm:ss digits', () {
      expect(HeartRules.formatCountdown(const Duration(minutes: 30)), '30:00');
      expect(
        HeartRules.formatCountdown(const Duration(minutes: 9, seconds: 5)),
        '09:05',
      );
      expect(
        HeartRules.formatCountdown(const Duration(seconds: -5)),
        '00:00',
      );
    });
  });
}
