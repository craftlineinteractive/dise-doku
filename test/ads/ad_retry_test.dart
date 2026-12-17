import 'package:clock/clock.dart';
import 'package:disedoku/core/ads/ad_retry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('backoff doubles from 2 s to the 60 s cap', () {
    final retry = AdRetry();
    expect(
      [for (var i = 0; i < 7; i++) retry.nextDelay()],
      const [
        Duration(seconds: 2),
        Duration(seconds: 4),
        Duration(seconds: 8),
        Duration(seconds: 16),
        Duration(seconds: 32),
        Duration(seconds: 60),
        Duration(seconds: 60),
      ],
    );
  });

  test('attempt counter goes up and reset puts it back', () {
    final retry = AdRetry();
    retry.nextDelay();
    retry.nextDelay();
    expect(retry.attempt, 2);
    retry.reset();
    expect(retry.attempt, 0);
    expect(retry.nextDelay(), const Duration(seconds: 2));
  });

  test('custom base and max are respected', () {
    final retry = AdRetry(
      base: const Duration(milliseconds: 100),
      max: const Duration(milliseconds: 250),
    );
    expect(retry.nextDelay(), const Duration(milliseconds: 100));
    expect(retry.nextDelay(), const Duration(milliseconds: 200));
    expect(retry.nextDelay(), const Duration(milliseconds: 250));
    expect(retry.nextDelay(), const Duration(milliseconds: 250));
  });

  test('waitNext passes the scheduled delay to the injected delay', () async {
    final waits = <Duration>[];
    final retry = AdRetry(delay: (d) async => waits.add(d));
    await retry.waitNext();
    await retry.waitNext();
    await retry.waitNext();
    expect(waits, const [
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
    ]);
  });

  test('waitNext skips the delay when shouldWait is false', () async {
    final waits = <Duration>[];
    final retry = AdRetry(delay: (d) async => waits.add(d));
    await retry.waitNext(shouldWait: () => false);
    expect(waits, isEmpty);
  });

  test('waitNext still advances the attempt when skipped', () async {
    final waits = <Duration>[];
    final retry = AdRetry(delay: (d) async => waits.add(d));
    await retry.waitNext(shouldWait: () => false);
    await retry.waitNext();
    expect(waits, const [Duration(seconds: 4)]);
  });

  test('nowUtc reads the injected clock in UTC', () {
    final fixed = DateTime.utc(2026, 12, 16, 12);
    final retry = AdRetry(clock: Clock.fixed(fixed));
    expect(retry.nowUtc(), fixed);
    expect(retry.nowUtc().isUtc, isTrue);
  });
}
