import 'package:disedoku/core/config/game_economy_config.dart';
import 'package:disedoku/core/storage/memory_json_store.dart';
import 'package:disedoku/core/storage/write_queue.dart';
import 'package:disedoku/features/map/domain/lucky_spots.dart';
import 'package:disedoku/features/map/domain/map_config.dart';
import 'package:disedoku/features/map/domain/path_geometry.dart';
import 'package:disedoku/features/profile/data/profile_repository.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:disedoku/features/profile/domain/profile_migrations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LuckySpots', () {
    test('3 deterministic spots for every section 1..100', () {
      for (var section = 1; section <= 100; section++) {
        final a = LuckySpots.spotsForSection(section);
        final b = LuckySpots.spotsForSection(section);
        expect(a.length, 3, reason: 'section $section');
        expect(a.map((s) => s.id).toList(), b.map((s) => s.id).toList());
        expect(
          a.map((s) => s.segment).toList(),
          b.map((s) => s.segment).toList(),
        );
        for (var i = 0; i < 3; i++) {
          final spot = a[i];
          expect(spot.section, section);
          expect(spot.spotIndex, i);
          expect(spot.segment, inInclusiveRange(5, 93));
          expect(spot.levelBefore, (section - 1) * 100 + 1 + spot.segment);
          expect(spot.levelAfter, spot.levelBefore + 1);
          expect(spot.id, 's$section-$i');
          expect(spot.grantId, 'lucky-$section-$i');
          // Spots sit wholly inside one chunk so drawing never clips one.
          expect(spot.levelBefore, isNot(0));
          expect(
            PathGeometry.chunkOf(spot.levelBefore),
            PathGeometry.chunkOf(spot.levelAfter),
          );
        }
        // Not adjacent.
        for (var i = 1; i < a.length; i++) {
          expect(
            (a[i].segment - a[i - 1].segment).abs(),
            greaterThanOrEqualTo(2),
          );
        }
      }
    });

    test('reward is 30 coins, 60 on every 10th section', () {
      for (var section = 1; section <= 100; section++) {
        final expected = section % 10 == 0 ? 60 : 30;
        expect(LuckySpots.spotsForSection(section).first.reward, expected);
        expect(MapConfig.luckySpotReward(section), expected);
      }
    });

    test('unlocked only when both neighbouring levels are playable', () {
      final spot = LuckySpots.spotsForSection(1).first;
      expect(spot.isUnlockedAt(spot.levelAfter - 1), isFalse);
      expect(spot.isUnlockedAt(spot.levelAfter), isTrue);
      expect(spot.isUnlockedAt(spot.levelAfter + 50), isTrue);
    });

    test('ids validate and out-of-range sections clamp', () {
      expect(LuckySpots.isValidId('s1-0'), isTrue);
      expect(LuckySpots.isValidId('s100-2'), isTrue);
      expect(LuckySpots.isValidId('s0-0'), isTrue);
      expect(LuckySpots.isValidId('s1-3'), isFalse);
      expect(LuckySpots.isValidId('lucky-1-0'), isFalse);
      expect(LuckySpots.spotsForSection(0).first.section, 1);
      expect(LuckySpots.spotsForSection(101).first.section, 100);
    });
  });

  group('profile schema v4', () {
    test('config version is 4', () {
      expect(GameEconomyConfig.schemaVersion, 4);
    });

    test('fresh defaults have no lucky spots and mapSeenLevel 1', () {
      final p = PlayerProfile.fresh(DateTime.utc(2026, 12, 18));
      expect(p.luckySpotsFound, isEmpty);
      expect(p.mapSeenLevel, 1);
      expect(p.toJson()['luckySpots'], '');
      expect(p.toJson()['mapSeenLevel'], 1);
    });

    test('v3 fixture migrates to v4 without a long walk', () {
      final migrated = ProfileMigrations.migrate({
        'schemaVersion': 3,
        'currentLevel': 52,
        'highestCompleted': 51,
        'coins': 240,
      });
      expect(migrated['schemaVersion'], 4);
      expect(migrated['luckySpots'], '');
      expect(migrated['mapSeenLevel'], 52);
      final profile = PlayerProfile.fromJson(migrated);
      expect(profile.schemaVersion, 4);
      expect(profile.mapSeenLevel, 52);
      expect(profile.luckySpotsFound, isEmpty);
    });

    test('mapSeenLevel clamps to currentLevel and the map range', () {
      final ahead = ProfileMigrations.migrate({
        'schemaVersion': 3,
        'currentLevel': 20,
        'highestCompleted': 25,
      });
      expect(ahead['mapSeenLevel'], 20);
      final done = ProfileMigrations.migrate({
        'schemaVersion': 3,
        'currentLevel': 10001,
        'highestCompleted': 10000,
      });
      expect(done['mapSeenLevel'], 10000);
      final none = ProfileMigrations.migrate({'schemaVersion': 3});
      expect(none['mapSeenLevel'], 1);
    });

    test('lucky spots round trip compactly and tolerate bad data', () {
      final p = PlayerProfile.fresh(
        DateTime.utc(2026),
      ).copyWith(luckySpotsFound: {'s2-1', 's1-0', 's100-2'}, mapSeenLevel: 42);
      final json = p.toJson();
      expect(json['luckySpots'], 's1-0,s100-2,s2-1');
      final back = PlayerProfile.fromJson(json);
      expect(back.luckySpotsFound, {'s2-1', 's1-0', 's100-2'});
      expect(back.mapSeenLevel, 42);
      final bad = PlayerProfile.fromJson({
        'luckySpots': 42,
        'mapSeenLevel': -5,
        'currentLevel': 7,
      });
      expect(bad.luckySpotsFound, isEmpty);
      expect(bad.mapSeenLevel, 7);
      final big = PlayerProfile.fromJson({'mapSeenLevel': 99999});
      expect(big.mapSeenLevel, 10000);
      final list = PlayerProfile.fromJson({
        'luckySpots': ['s1-0', '', 3, 's1-2'],
      });
      expect(list.luckySpotsFound, {'s1-0', 's1-2'});
    });

    test('reset progress clears lucky spots and mapSeenLevel', () async {
      final store = MemoryJsonStore();
      final queue = WriteQueue(store);
      addTearDown(queue.dispose);
      final repo = ProfileRepository(store, queue);
      final dirty = PlayerProfile.fresh(DateTime.utc(2026)).copyWith(
        currentLevel: 55,
        highestCompleted: 54,
        luckySpotsFound: {'s1-0'},
        mapSeenLevel: 55,
      );
      await repo.saveNow(dirty);
      final fresh = repo.defaults();
      await repo.saveNow(fresh);
      final loaded = await repo.load();
      expect(loaded.luckySpotsFound, isEmpty);
      expect(loaded.mapSeenLevel, 1);
      expect(loaded.currentLevel, 1);
    });

    test('collected lucky spots persist across a restart', () async {
      final store = MemoryJsonStore();
      final q1 = WriteQueue(store);
      final repo1 = ProfileRepository(store, q1);
      final dirty = PlayerProfile.fresh(DateTime.utc(2026)).copyWith(
        currentLevel: 30,
        highestCompleted: 29,
        luckySpotsFound: {'s1-0', 's1-2'},
        mapSeenLevel: 30,
        recentGrants: ['lucky-1-0', 'lucky-1-2'],
      );
      await repo1.saveNow(dirty);
      q1.dispose();
      final q2 = WriteQueue(store);
      addTearDown(q2.dispose);
      final repo2 = ProfileRepository(store, q2);
      final loaded = await repo2.load();
      expect(loaded.luckySpotsFound, {'s1-0', 's1-2'});
      expect(loaded.mapSeenLevel, 30);
      expect(loaded.hasGrant('lucky-1-0'), isTrue);
    });
  });
}
