import 'package:clock/clock.dart';
import 'package:disedoku/core/feedback/app_game_events.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/hearts/application/hearts_controller.dart';
import 'package:disedoku/features/hearts/domain/heart_state.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late DateTime now;
  late FakeGameEvents events;

  ProviderContainer makeContainer() {
    final start = DateTime.utc(2026, 12, 15, 12);
    now = start;
    events = FakeGameEvents();
    final profile = PlayerProfile.fresh(start).copyWith(
      hearts: HeartState(
        count: 3,
        nextRefillAtUtc: start
            .add(const Duration(minutes: 30))
            .millisecondsSinceEpoch,
        lastSeenUtc: start.millisecondsSinceEpoch,
      ),
    );
    final container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(Clock(() => now)),
        initialProfileProvider.overrideWithValue(profile),
        gameEventsProvider.overrideWithValue(events),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('startup and resume syncs never fire heartRefilled', () {
    final container = makeContainer();
    final hearts = container.read(heartsProvider.notifier);

    now = now.add(const Duration(minutes: 31));
    final synced = hearts.sync();
    expect(synced.count, 4);
    expect(events.log, isEmpty);
  });

  test('a foreground ticking sync fires heartRefilled once when a heart arrives', () {
    final container = makeContainer();
    final hearts = container.read(heartsProvider.notifier);
    // Build the state before advancing time.
    expect(container.read(heartsProvider).count, 3);

    now = now.add(const Duration(minutes: 30));
    final synced = hearts.sync(announceRefill: true);
    expect(synced.count, 4);
    expect(events.log, ['heartRefilled']);

    hearts.sync(announceRefill: true);
    expect(events.log, ['heartRefilled']);
  });

  test('a ticking sync with no new heart stays silent', () {
    final container = makeContainer();
    final hearts = container.read(heartsProvider.notifier);
    now = now.add(const Duration(minutes: 29));
    expect(hearts.sync(announceRefill: true).count, 3);
    expect(events.log, isEmpty);
  });

  test('a later tick fires again for the next heart', () {
    final container = makeContainer();
    final hearts = container.read(heartsProvider.notifier);
    now = now.add(const Duration(minutes: 30));
    hearts.sync(announceRefill: true);
    now = now.add(const Duration(minutes: 30));
    hearts.sync(announceRefill: true);
    expect(container.read(heartsProvider).count, 5);
    expect(events.log, ['heartRefilled', 'heartRefilled']);
  });
}
