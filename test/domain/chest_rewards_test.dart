import 'package:disedoku/features/rewards/data/chest_rewards.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a chest comes with every 10th level from 20', () {
    expect(ChestRewards.isChestLevel(19), isFalse);
    for (final level in const [20, 30, 40, 10000]) {
      expect(ChestRewards.isChestLevel(level), isTrue, reason: '$level');
      expect(ChestRewards.numberFor(level), level ~/ 10 - 1);
    }
  });

  test('the first bar fills from level 11 to level 20', () {
    expect(ChestRewards.fillFor(10), 0);
    expect(ChestRewards.fillFor(11), closeTo(0.1, 1e-9));
    expect(ChestRewards.fillFor(15), closeTo(0.5, 1e-9));
    expect(ChestRewards.fillFor(19), closeTo(0.9, 1e-9));
    expect(ChestRewards.fillFor(20), 1);
    expect(ChestRewards.fillFor(20, opened: true), 0);
    expect(ChestRewards.fillFor(21), closeTo(0.1, 1e-9));
  });

  test('levels to the chest count down and reset', () {
    expect(ChestRewards.levelsToChest(11), 9);
    expect(ChestRewards.levelsToChest(19), 1);
    expect(ChestRewards.levelsToChest(20), 0);
    expect(ChestRewards.levelsToChest(25), 5);
  });

  test('the chest reward table follows the chest number', () {
    final first = ChestRewards.forChest(1);
    expect(first.coins, 120);
    expect(first.undo, 1);
    expect(first.clearDecoys, 0);
    expect(first.reveal, 0);

    final second = ChestRewards.forChest(2);
    expect(second.coins, 140);
    expect(second.undo, 1);
    expect(second.clearDecoys, 1);
    expect(second.reveal, 0);

    final third = ChestRewards.forChest(3);
    expect(third.coins, 160);
    expect(third.undo, 1);
    expect(third.clearDecoys, 1);
    expect(third.reveal, 1);
  });
}
