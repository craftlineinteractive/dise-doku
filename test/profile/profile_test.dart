import 'dart:convert';
import 'dart:io';

import 'package:disedoku/core/config/game_economy_config.dart';
import 'package:disedoku/core/storage/memory_json_store.dart';
import 'package:disedoku/core/storage/write_queue.dart';
import 'package:disedoku/core/purchases/purchase_models.dart';
import 'package:disedoku/features/hearts/domain/heart_state.dart';
import 'package:disedoku/features/profile/data/profile_repository.dart';
import 'package:disedoku/features/profile/domain/booster_kind.dart';
import 'package:disedoku/features/profile/domain/level_stars_codec.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:disedoku/features/profile/domain/profile_migrations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 15, 10);

  group('PlayerProfile', () {
    test('fresh defaults match the config', () {
      final p = PlayerProfile.fresh(now);
      expect(p.schemaVersion, 4);
      expect(p.adsRemoved, isFalse);
      expect(p.processedPurchaseIds, isEmpty);
      expect(p.entitlementsOwned, isEmpty);
      expect(p.purchaseCount, 0);
      expect(p.currentLevel, 1);
      expect(p.highestCompleted, 0);
      expect(p.coins, GameEconomyConfig.starterCoins);
      expect(p.boosterCount(BoosterKind.undo), 3);
      expect(p.boosterCount(BoosterKind.clearDecoys), 1);
      expect(p.boosterCount(BoosterKind.reveal), 1);
      expect(p.boosterCount(BoosterKind.hint), 0);
      expect(p.hearts.count, 5);
      expect(p.hearts.nextRefillAtUtc, isNull);
      expect(p.pendingChests, 0);
      expect(p.chestsOpened, 0);
      expect(p.firstLaunchUtcMillis, now.millisecondsSinceEpoch);
      expect(p.toJson().containsKey('hint'), isFalse);
    });

    test('JSON round trip keeps every field', () {
      final p = PlayerProfile.fresh(now).copyWith(
        currentLevel: 42,
        highestCompleted: 41,
        bestStars: LevelStarsCodec.withBest('', 41, 3),
        coins: 777,
        boosters: const {
          BoosterKind.undo: 4,
          BoosterKind.clearDecoys: 2,
          BoosterKind.reveal: 0,
        },
        hearts: HeartState(
          count: 3,
          nextRefillAtUtc: now.millisecondsSinceEpoch + 60000,
          lastSeenUtc: now.millisecondsSinceEpoch,
          unlimitedUntilUtc: now.millisecondsSinceEpoch + 9999,
        ),
        pendingChests: 2,
        chestsOpened: 1,
        level1TutorialSeen: true,
        clearDecoysTutorialSeen: true,
        clearDecoysFreeUsed: true,
        lastClaimLocalDate: '2026-12-15',
        lastClaimUtcMillis: 123,
        streakDay: 4,
        levelsCompleted: 41,
        totalPlayedSeconds: 3600,
        lastInterstitialUtcMillis: 456,
        completedSinceInterstitial: 2,
        interstitialsToday: 1,
        interstitialsDate: '2026-12-15',
        adsRemoved: true,
        processedPurchaseIds: [
          ProcessedPurchase(
            purchaseId: 'p-1',
            productId: 'coins_500',
            utcMillis: now.millisecondsSinceEpoch,
          ),
        ],
        entitlementsOwned: const {'remove_ads'},
        purchaseCount: 2,
        recentGrants: const ['win-41', 'daily-2026-12-15'],
        luckySpotsFound: const {'s1-0', 's2-1'},
        mapSeenLevel: 42,
      );
      final back = PlayerProfile.fromJson(p.toJson());
      expect(back, p);
      expect(back.starsFor(41), 3);
      expect(back.hearts.unlimitedUntilUtc, isNotNull);
      expect(back.hasGrant('win-41'), isTrue);
    });

    test('tolerant of bad values and never goes negative', () {
      final p = PlayerProfile.fromJson({
        'coins': -50,
        'currentLevel': 999999,
        'boosters': {'undo': -3, 'clearDecoys': 'oops'},
        'hearts': {'count': 99},
        'chest': {'pendingChests': -1},
        'bestStars': 'not-base64!!',
        'recentGrants': [1, 'a', null, 'b'],
        'stats': 'bad',
      });
      expect(p.coins, 0);
      expect(p.currentLevel, GameEconomyConfig.totalLevels + 1);
      expect(p.boosters[BoosterKind.undo], 0);
      expect(p.boosterCount(BoosterKind.clearDecoys), 1);
      expect(p.hearts.count, 5);
      expect(p.pendingChests, 0);
      expect(p.bestStars, 'not-base64!!');
      expect(p.starsFor(1), 0);
      expect(p.recentGrants, ['a', 'b']);
      expect(p.levelsCompleted, 0);
    });

    test('recent grants are capped at 20', () {
      final grants = [for (var i = 0; i < 30; i++) 'g$i'];
      final p = PlayerProfile.fromJson({'recentGrants': grants});
      expect(p.recentGrants.length, GameEconomyConfig.recentGrantsLimit);
      expect(p.recentGrants.first, 'g10');
      expect(p.recentGrants.last, 'g29');
    });

    test('copyWith can clear the daily date', () {
      final p = PlayerProfile.fresh(now).copyWith(lastClaimLocalDate: 'x');
      expect(p.copyWith(lastClaimLocalDate: null).lastClaimLocalDate, isNull);
      expect(p.copyWith().lastClaimLocalDate, 'x');
    });
  });

  group('LevelStarsCodec', () {
    test('round trip for all 10000 levels', () {
      final stars = <int, int>{};
      for (var level = 1; level <= 10000; level++) {
        stars[level] = level % 4;
      }
      final encoded = LevelStarsCodec.encode(stars);
      final decoded = LevelStarsCodec.decode(encoded);
      for (final entry in stars.entries) {
        expect(decoded[entry.key] ?? 0, entry.value, reason: '${entry.key}');
      }
      expect(decoded.length, 7500);
    });

    test('encoded size is one byte per level in base64', () {
      final encoded = LevelStarsCodec.encode({1: 3, 10000: 2});
      expect(encoded.length, base64Length(10000));
      expect(LevelStarsCodec.starsFor(encoded, 1), 3);
      expect(LevelStarsCodec.starsFor(encoded, 10000), 2);
      expect(LevelStarsCodec.starsFor(encoded, 500), 0);
    });

    test('withBest keeps the higher star count', () {
      var code = LevelStarsCodec.withBest('', 5, 2);
      code = LevelStarsCodec.withBest(code, 5, 1);
      expect(LevelStarsCodec.starsFor(code, 5), 2);
      code = LevelStarsCodec.withBest(code, 5, 3);
      expect(LevelStarsCodec.starsFor(code, 5), 3);
    });

    test('invalid or missing input gives an empty map', () {
      expect(LevelStarsCodec.decode(null), isEmpty);
      expect(LevelStarsCodec.decode(''), isEmpty);
      expect(LevelStarsCodec.decode('%%%'), isEmpty);
    });

    test('ignores out-of-range levels', () {
      final code = LevelStarsCodec.encode({0: 3, 10001: 3, 5: 2});
      expect(LevelStarsCodec.decode(code), {5: 2});
    });
  });

  group('ProfileMigrations', () {
    test('v4 passes through unchanged', () {
      final v4 = PlayerProfile.fresh(now).toJson();
      expect(ProfileMigrations.migrate(v4), v4);
    });

    test('v3 fixture migrates to v4 with map defaults', () {
      final v3 = Map<String, dynamic>.from(
        jsonDecode(File('test/fixtures/profile_v3.json').readAsStringSync())
            as Map,
      );
      final migrated = ProfileMigrations.migrate(v3);
      expect(migrated['schemaVersion'], 4);
      expect(migrated['luckySpots'], '');
      expect(migrated['mapSeenLevel'], 12);
      final profile = PlayerProfile.fromJson(migrated);
      expect(profile.schemaVersion, 4);
      expect(profile.currentLevel, 12);
      expect(profile.luckySpotsFound, isEmpty);
      expect(profile.mapSeenLevel, 12);
      expect(profile.coins, 240);
      expect(profile.recentGrants, ['win-11']);
    });

    test('v2 fixture migrates to v3 with purchase defaults', () {
      final v2 = Map<String, dynamic>.from(
        jsonDecode(File('test/fixtures/profile_v2.json').readAsStringSync())
            as Map,
      );
      final migrated = ProfileMigrations.migrate(v2);
      expect(migrated['schemaVersion'], 4);
      expect(migrated['processedPurchaseIds'], isEmpty);
      expect(migrated['entitlements'], {
        'removeAds': false,
        'owned': <String>[],
      });
      expect((migrated['stats'] as Map)['purchaseCount'], 0);
      expect((migrated['stats'] as Map)['levelsCompleted'], 11);
      final profile = PlayerProfile.fromJson(migrated);
      expect(profile.schemaVersion, 4);
      expect(profile.currentLevel, 12);
      expect(profile.adsRemoved, isFalse);
      expect(profile.processedPurchaseIds, isEmpty);
      expect(profile.entitlementsOwned, isEmpty);
      expect(profile.purchaseCount, 0);
    });

    test('v2 adsRemoved true migrates to owned remove_ads', () {
      final migrated = ProfileMigrations.migrate({
        'schemaVersion': 2,
        'adsRemoved': true,
      });
      expect(migrated['schemaVersion'], 4);
      expect((migrated['entitlements'] as Map)['removeAds'], isTrue);
      expect((migrated['entitlements'] as Map)['owned'], ['remove_ads']);
    });

    test('processed purchases are capped at 200', () {
      final p = PlayerProfile.fromJson({
        'processedPurchaseIds': [
          for (var i = 0; i < 250; i++)
            {'id': 'p$i', 'productId': 'coins_500', 'utcMillis': i},
        ],
      });
      expect(p.processedPurchaseIds.length, 200);
      expect(p.processedPurchaseIds.first.purchaseId, 'p50');
      expect(p.processedPurchaseIds.last.purchaseId, 'p249');
    });

    test('v1 fixture migrates to v3 with ads and purchase defaults', () {
      final v1 = Map<String, dynamic>.from(
        jsonDecode(File('test/fixtures/profile_v1.json').readAsStringSync())
            as Map,
      );
      final migrated = ProfileMigrations.migrate(v1);
      expect(migrated['schemaVersion'], 4);
      expect(migrated['adsRemoved'], isFalse);
      expect(migrated['completedSinceInterstitial'], 0);
      expect(migrated['interstitialsToday'], 0);
      expect(migrated['lastInterstitialUtc'], isNull);
      expect(migrated['interstitialsDate'], isNull);
      final profile = PlayerProfile.fromJson(migrated);
      expect(profile.schemaVersion, 4);
      expect(profile.processedPurchaseIds, isEmpty);
      expect(profile.entitlementsOwned, isEmpty);
      expect(profile.purchaseCount, 0);
      expect(profile.currentLevel, 12);
      expect(profile.adsRemoved, isFalse);
      expect(profile.coins, 240);
      expect(profile.hearts.count, 3);
      expect(profile.recentGrants, ['win-11']);
    });

    test('v1 fixture keeps unknown future keys through migration', () {
      final v1 = <String, dynamic>{
        'schemaVersion': 1,
        'coins': 10,
        'unknownThing': {'a': 1},
      };
      final migrated = ProfileMigrations.migrate(v1);
      expect(migrated['schemaVersion'], 4);
      expect(migrated['unknownThing'], {'a': 1});
      final profile = PlayerProfile.fromJson(migrated);
      expect(profile.extras['unknownThing'], {'a': 1});
    });

    test('v0 legacy fixture migrates to v3', () {
      final v0 = <String, dynamic>{
        'coins': 240,
        'hearts': 3,
        'level': 7,
        'boosters': {'undo': 2, 'clearDecoys': 1, 'reveal': 1},
      };
      final migrated = ProfileMigrations.migrate(v0);
      expect(migrated['schemaVersion'], 4);
      expect(migrated['adsRemoved'], isFalse);
      expect(migrated['currentLevel'], 7);
      expect(migrated['hearts'], {'count': 3});
      expect(migrated.containsKey('level'), isFalse);
      final profile = PlayerProfile.fromJson(migrated);
      expect(profile.coins, 240);
      expect(profile.hearts.count, 3);
      expect(profile.currentLevel, 7);
      expect(profile.boosterCount(BoosterKind.undo), 2);
    });

    test('a newer version keeps unknown keys and its version number', () {
      final newer = <String, dynamic>{
        'schemaVersion': 5,
        'coins': 55,
        'futureField': {'a': 1},
        'futureList': ['x'],
      };
      final migrated = ProfileMigrations.migrate(newer);
      expect(migrated['futureField'], {'a': 1});
      final profile = PlayerProfile.fromJson(migrated);
      expect(profile.schemaVersion, 5);
      expect(profile.coins, 55);
      final written = profile.toJson();
      expect(written['schemaVersion'], 5);
      expect(written['futureField'], {'a': 1});
      expect(written['futureList'], ['x']);
    });

    test('a newer version keeps unknown keys in the repository load', () async {
      final store = MemoryJsonStore({
        'profile': {
          'schemaVersion': 5,
          'coins': 9,
          'unknownThing': true,
        },
      });
      final repo = ProfileRepository(store, WriteQueue(store));
      final loaded = await repo.load();
      expect(loaded.coins, 9);
      expect(loaded.extras['unknownThing'], isTrue);
      await repo.saveNow(loaded);
      final saved = await store.read(ProfileRepository.name);
      expect(saved!['unknownThing'], isTrue);
    });
  });

  group('ProfileRepository', () {
    test('loads defaults for a fresh install', () async {
      final store = MemoryJsonStore();
      final repo = ProfileRepository(store, WriteQueue(store));
      final p = await repo.load();
      expect(p.currentLevel, 1);
      expect(p.coins, 100);
      expect(p.firstLaunchUtcMillis, greaterThan(0));
    });

    test('save goes through the write queue and flush writes it', () async {
      final store = MemoryJsonStore();
      final queue = WriteQueue(store, debounce: const Duration(seconds: 30));
      final repo = ProfileRepository(store, queue);
      repo.save(PlayerProfile.fresh(now).copyWith(coins: 321));
      expect(await store.read('profile'), isNull);
      await repo.flush();
      expect((await store.read('profile'))!['coins'], 321);
    });

    test('round trip through the store', () async {
      final store = MemoryJsonStore();
      final queue = WriteQueue(store, debounce: const Duration(seconds: 30));
      final repo = ProfileRepository(store, queue);
      final p = PlayerProfile.fresh(now).copyWith(
        currentLevel: 12,
        coins: 500,
        hearts: const HeartState(count: 2, nextRefillAtUtc: 99, lastSeenUtc: 50),
      );
      await repo.saveNow(p);
      final back = await repo.load();
      expect(back.currentLevel, 12);
      expect(back.coins, 500);
      expect(back.hearts.count, 2);
      expect(back.hearts.nextRefillAtUtc, 99);
    });
  });
}

int base64Length(int bytes) => ((bytes + 2) ~/ 3) * 4;
