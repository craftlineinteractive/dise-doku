import 'package:disedoku/core/config/game_economy_config.dart';
import 'package:disedoku/features/map/domain/map_node_state.dart';
import 'package:disedoku/features/profile/domain/level_stars_codec.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PlayerProfile profile({
    int currentLevel = 1,
    int highestCompleted = 0,
    Map<int, int> childStars = const {},
  }) {
    var code = '';
    childStars.forEach((level, stars) {
      code = LevelStarsCodec.withBest(code, level, stars);
    });
    return PlayerProfile(
      currentLevel: currentLevel,
      highestCompleted: highestCompleted,
      bestStars: code,
    );
  }

  test('locked, current and completed states follow currentLevel', () {
    final p = profile(currentLevel: 21, highestCompleted: 20);
    expect(nodeStateFor(1, p).status, MapNodeStatus.completed);
    expect(nodeStateFor(20, p).status, MapNodeStatus.completed);
    expect(nodeStateFor(21, p).status, MapNodeStatus.current);
    expect(nodeStateFor(21, p).isCurrent, isTrue);
    expect(nodeStateFor(22, p).status, MapNodeStatus.locked);
    expect(nodeStateFor(22, p).isLocked, isTrue);
    expect(nodeStateFor(10000, p).status, MapNodeStatus.locked);
    expect(nodeStateFor(10000, p).isPlayable, isFalse);
  });

  test('completed nodes carry 0 to 3 stars from the profile codec', () {
    final p = profile(
      currentLevel: 5,
      highestCompleted: 4,
      childStars: {1: 3, 2: 2, 3: 1},
    );
    expect(nodeStateFor(1, p).stars, 3);
    expect(nodeStateFor(2, p).stars, 2);
    expect(nodeStateFor(3, p).stars, 1);
    expect(nodeStateFor(4, p).stars, 0);
    expect(nodeStateFor(5, p).stars, 0);
    expect(nodeStateFor(6, p).stars, 0);
  });

  test('chest badge shows on every chest level from 20', () {
    final p = profile(currentLevel: 1);
    expect(nodeStateFor(10, p).hasChest, isFalse);
    expect(nodeStateFor(20, p).hasChest, isTrue);
    expect(nodeStateFor(30, p).hasChest, isTrue);
    expect(nodeStateFor(40, p).hasChest, isTrue);
    expect(nodeStateFor(21, p).hasChest, isFalse);
    expect(nodeStateFor(10000, p).hasChest, isTrue);
    expect(nodeStateFor(101, p).hasChest, isFalse);
  });

  test('section starts at 101, 201 and not at level 1', () {
    final p = profile(currentLevel: 250, highestCompleted: 249);
    expect(nodeStateFor(1, p).isSectionStart, isFalse);
    expect(nodeStateFor(101, p).isSectionStart, isTrue);
    expect(nodeStateFor(102, p).isSectionStart, isFalse);
    expect(nodeStateFor(201, p).isSectionStart, isTrue);
    expect(nodeStateFor(100, p).isSectionStart, isFalse);
    expect(nodeStateFor(10000, p).isSectionStart, isFalse);
  });

  test('level 10000 is current, then completed when all levels are done', () {
    final p = profile(currentLevel: 10000, highestCompleted: 9999);
    expect(nodeStateFor(10000, p).status, MapNodeStatus.current);
    expect(nodeStateFor(10000, p).isCurrent, isTrue);

    final done = profile(
      currentLevel: 10001,
      highestCompleted: 10000,
      childStars: {10000: 3},
    );
    expect(nodeStateFor(10000, done).status, MapNodeStatus.completed);
    expect(nodeStateFor(10000, done).stars, 3);
    expect(nodeStateFor(10000, done).isCurrent, isFalse);
    expect(allLevelsDone(done), isTrue);
    expect(allLevelsDone(p), isFalse);
    // Level 10001 means all done; the node clamps to 10000.
    expect(nodeStateFor(10001, done).level, GameEconomyConfig.totalLevels);
    expect(nodeStateFor(10001, done).status, MapNodeStatus.completed);
  });

  test('a weird save with highestCompleted ahead of currentLevel', () {
    final p = profile(currentLevel: 10, highestCompleted: 15);
    expect(nodeStateFor(12, p).status, MapNodeStatus.completed);
    expect(nodeStateFor(15, p).status, MapNodeStatus.completed);
    expect(nodeStateFor(10, p).isCurrent, isFalse);
    expect(nodeStateFor(16, p).status, MapNodeStatus.locked);
  });
}
