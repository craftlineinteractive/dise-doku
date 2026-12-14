import 'package:disedoku/features/rewards/data/mock/daily_reward_mock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the 7 day table is fixed', () {
    final days = DailyRewardTable.days;
    expect(days, hasLength(7));

    expect(days[0].kind, DailyRewardKind.coins);
    expect(days[0].amount, 50);

    expect(days[1].kind, DailyRewardKind.undo);
    expect(days[1].amount, 1);

    expect(days[2].kind, DailyRewardKind.coins);
    expect(days[2].amount, 100);

    expect(days[3].kind, DailyRewardKind.clearDecoys);
    expect(days[3].amount, 1);

    expect(days[4].kind, DailyRewardKind.coins);
    expect(days[4].amount, 150);

    expect(days[5].kind, DailyRewardKind.reveal);
    expect(days[5].amount, 1);

    expect(days[6].kind, DailyRewardKind.chest);
    expect(days[6].amount, 1);
    expect(days[6].coins, 300);
  });

  test('claiming moves to the next day', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(dailyRewardMockProvider.notifier);
    final claimed = notifier.claimToday();
    expect(claimed, isNotNull);
    expect(claimed!.day, 3);
    expect(claimed.reward.kind, DailyRewardKind.coins);
    expect(claimed.reward.amount, 100);
    expect(notifier.state.today!.day, 4);
    expect(notifier.state.days[2].state, RewardDayState.claimed);
  });
}
