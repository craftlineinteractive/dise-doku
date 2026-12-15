import 'package:clock/clock.dart';
import 'package:disedoku/core/config/game_economy_config.dart';
import 'package:disedoku/core/storage/memory_json_store.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/hearts/domain/heart_state.dart';
import 'package:disedoku/features/profile/application/economy_service.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/profile/domain/booster_kind.dart';
import 'package:disedoku/features/profile/domain/level_stars_codec.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:disedoku/features/rewards/data/chest_rewards.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 15, 12);
  late MemoryJsonStore store;
  late ProviderContainer container;

  setUp(() {
    store = MemoryJsonStore();
    container = ProviderContainer(
      overrides: [
        storeProvider.overrideWithValue(store),
        clockProvider.overrideWithValue(Clock.fixed(now)),
        initialProfileProvider.overrideWithValue(PlayerProfile.fresh(now)),
      ],
    );
  });

  tearDown(() => container.dispose());

  EconomyService economy() => container.read(economyServiceProvider);
  PlayerProfile profile() => container.read(profileProvider);
  void setProfile(PlayerProfile p) =>
      container.read(profileProvider.notifier).commit(p);

  group('coins', () {
    test('earn and spend are atomic and persisted', () async {
      setProfile(profile().copyWith(coins: 100));
      final earned = economy().earnCoins(50);
      expect(earned, isA<Success>());
      expect(profile().coins, 150);
      expect(profile().recentGrants, isEmpty);

      final spent = economy().spendCoins(70);
      expect(spent, isA<Success>());
      expect(profile().coins, 80);
      // flushNow ran inside the transaction, so the store has it.
      await container.read(writeQueueProvider).flushNow();
      final saved = await store.read('profile');
      expect(saved!['coins'], 80);
    });

    test('spending more than the balance fails and changes nothing', () {
      setProfile(profile().copyWith(coins: 40));
      expect(economy().spendCoins(41), isA<InsufficientCoins>());
      expect(profile().coins, 40);
    });

    test('coins never go negative', () {
      setProfile(profile().copyWith(coins: 0));
      expect(economy().spendCoins(1), isA<InsufficientCoins>());
      expect(profile().coins, 0);
      expect(economy().earnCoins(-10), isA<Success>());
      expect(profile().coins, 0);
    });

    test('a grant id pays only once', () {
      setProfile(profile().copyWith(coins: 0));
      expect(economy().earnCoins(80, grantId: 'win-1'), isA<Success>());
      expect(economy().earnCoins(80, grantId: 'win-1'), isA<AlreadyClaimed>());
      expect(profile().coins, 80);
    });

    test('recent grants keep the last 20 ids', () {
      setProfile(profile().copyWith(coins: 0));
      for (var i = 0; i < 25; i++) {
        economy().earnCoins(1, grantId: 'g$i');
      }
      expect(profile().recentGrants.length, 20);
      expect(profile().recentGrants.first, 'g5');
      expect(profile().hasGrant('g0'), isFalse);
      expect(profile().coins, 25);
    });
  });

  group('boosters', () {
    test('buy subtracts the price and adds one booster', () {
      setProfile(profile().copyWith(coins: 200));
      final result = economy().buyBooster(BoosterKind.reveal);
      expect(result, isA<Success>());
      expect(profile().coins, 200 - GameEconomyConfig.priceReveal);
      expect(profile().boosterCount(BoosterKind.reveal), 2);
    });

    test('buy fails with not enough coins and changes nothing', () {
      setProfile(profile().copyWith(coins: 49));
      expect(economy().buyBooster(BoosterKind.undo), isA<InsufficientCoins>());
      expect(profile().coins, 49);
      expect(profile().boosterCount(BoosterKind.undo), 3);
    });

    test('consume takes one and fails at zero', () {
      setProfile(
        profile().copyWith(
          boosters: const {
            BoosterKind.undo: 1,
            BoosterKind.clearDecoys: 0,
            BoosterKind.reveal: 0,
          },
        ),
      );
      expect(economy().consumeBooster(BoosterKind.undo), isA<Success>());
      expect(profile().boosterCount(BoosterKind.undo), 0);
      expect(
        economy().consumeBooster(BoosterKind.undo),
        isA<LimitReached>(),
      );
      expect(profile().boosterCount(BoosterKind.undo), 0);
    });

    test('boosters never go negative and hint is not stored', () {
      setProfile(
        profile().copyWith(
          boosters: const {
            BoosterKind.undo: 0,
            BoosterKind.clearDecoys: 1,
            BoosterKind.reveal: 1,
          },
        ),
      );
      expect(economy().consumeBooster(BoosterKind.undo), isA<LimitReached>());
      expect(
        economy().consumeBooster(BoosterKind.undo),
        isA<LimitReached>(),
      );
      expect(economy().addBooster(BoosterKind.hint, 1), isA<LimitReached>());
      expect(profile().boosters.containsKey(BoosterKind.hint), isFalse);
      expect(economy().addBooster(BoosterKind.undo, -2), isA<Success>());
      expect(profile().boosterCount(BoosterKind.undo), 0);
    });

    test('addBooster with a grant id pays once', () {
      expect(
        economy().addBooster(BoosterKind.undo, 1, grantId: 'chest-20'),
        isA<Success>(),
      );
      expect(
        economy().addBooster(BoosterKind.undo, 1, grantId: 'chest-20'),
        isA<AlreadyClaimed>(),
      );
      expect(profile().boosterCount(BoosterKind.undo), 4);
    });
  });

  group('heart refill with coins', () {
    test('refills all hearts for the config price', () {
      setProfile(
        profile().copyWith(
          coins: 200,
          hearts: HeartState(
            count: 1,
            nextRefillAtUtc: now.millisecondsSinceEpoch + 1000,
            lastSeenUtc: now.millisecondsSinceEpoch,
          ),
        ),
      );
      final result = economy().refillHeartsWithCoins();
      expect(result, isA<Success>());
      expect(profile().coins, 200 - GameEconomyConfig.heartRefillPrice);
      expect(profile().hearts.count, 5);
      expect(profile().hearts.nextRefillAtUtc, isNull);
    });

    test('fails with not enough coins and changes nothing', () {
      setProfile(
        profile().copyWith(
          coins: 10,
          hearts: const HeartState(count: 0),
        ),
      );
      expect(economy().refillHeartsWithCoins(), isA<InsufficientCoins>());
      expect(profile().coins, 10);
      expect(profile().hearts.count, 0);
    });

    test('full hearts are a limit reached', () {
      expect(economy().refillHeartsWithCoins(), isA<LimitReached>());
      expect(profile().coins, GameEconomyConfig.starterCoins);
    });
  });

  group('level progress', () {
    test('first completion pays the win reward and advances the level', () {
      setProfile(profile().copyWith(coins: 100, currentLevel: 5));
      final result = economy().completeLevel(5, 3);
      expect(result, isA<Success>());
      final p = profile();
      expect(p.currentLevel, 6);
      expect(p.highestCompleted, 5);
      expect(p.starsFor(5), 3);
      expect(p.coins, 100 + 80, reason: '20 + 3 * 20 coins');
      expect(p.levelsCompleted, 1);
      expect(p.pendingChests, 0);
      expect(p.hasGrant('win-5'), isTrue);
    });

    test('replaying a finished level pays nothing and keeps the best stars',
        () {
      setProfile(
        PlayerProfile.fresh(now).copyWith(
          currentLevel: 6,
          highestCompleted: 5,
          coins: 0,
          recentGrants: const ['win-5'],
        ),
      );
      setProfile(
        profile().copyWith(bestStars: LevelStarsCodec.withBest('', 5, 3)),
      );
      final coinsBefore = profile().coins;
      final result = economy().completeLevel(5, 1);
      expect(result, isA<Success>());
      expect(profile().coins, coinsBefore);
      expect(profile().currentLevel, 6);
      expect(profile().starsFor(5), 3);
      expect(profile().levelsCompleted, 0);
    });

    test('currentLevel never decreases', () {
      setProfile(
        profile().copyWith(currentLevel: 9, highestCompleted: 8),
      );
      economy().completeLevel(8, 2);
      expect(profile().currentLevel, 9);
    });

    test('a chest level adds a pending chest once', () {
      setProfile(profile().copyWith(currentLevel: 20));
      economy().completeLevel(20, 2);
      expect(profile().pendingChests, 1);
      expect(
        ChestRewards.isChestLevel(20),
        isTrue,
      );
      // Replay pays no second chest.
      economy().completeLevel(20, 3);
      expect(profile().pendingChests, 1);
    });

    test('level 10000 moves the player to 10001', () {
      setProfile(profile().copyWith(currentLevel: 10000));
      economy().completeLevel(10000, 3);
      expect(profile().currentLevel, 10001);
      expect(profile().highestCompleted, 10000);
    });
  });

  group('chests', () {
    test('open consumes a pending chest and credits the reward', () {
      setProfile(
        profile().copyWith(
          coins: 0,
          pendingChests: 1,
          boosters: const {
            BoosterKind.undo: 0,
            BoosterKind.clearDecoys: 0,
            BoosterKind.reveal: 0,
          },
        ),
      );
      final result = economy().openChest(20);
      expect(result, isA<Success>());
      final p = profile();
      expect(p.pendingChests, 0);
      expect(p.chestsOpened, 1);
      expect(p.coins, 120);
      expect(p.boosterCount(BoosterKind.undo), 1);
      expect(p.boosterCount(BoosterKind.clearDecoys), 0);
      expect(p.boosterCount(BoosterKind.reveal), 0);
    });

    test('double tap on the same chest pays once', () {
      setProfile(profile().copyWith(pendingChests: 1, coins: 0));
      expect(economy().openChest(20), isA<Success>());
      final coins = profile().coins;
      final again = economy().openChest(20);
      expect(again, isSuccessOrClaimed);
      expect(profile().coins, coins);
      expect(profile().pendingChests, 0);
    });

    test('no pending chest is a limit reached', () {
      expect(economy().openChest(20), isA<LimitReached>());
      expect(economy().openChest(21), isA<LimitReached>());
    });

    test('chest 2 gives Clear Decoys and chest 3 gives Reveal', () {
      setProfile(profile().copyWith(pendingChests: 2, coins: 0));
      economy().openChest(30);
      expect(profile().boosterCount(BoosterKind.clearDecoys), 2);
      expect(profile().boosterCount(BoosterKind.reveal), 1);
      economy().openChest(40);
      expect(profile().boosterCount(BoosterKind.reveal), 2);
      expect(profile().pendingChests, 0);
      expect(profile().chestsOpened, 2);
    });
  });

  group('reset keeps settings', () {
    test('reset progress returns fresh defaults and clears the game save',
        () async {
      final store = MemoryJsonStore();
      final c = ProviderContainer(
        overrides: [
          storeProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(Clock.fixed(now)),
        ],
      );
      addTearDown(c.dispose);
      c.read(profileProvider.notifier).commit(
        PlayerProfile.fresh(now).copyWith(
          coins: 999,
          currentLevel: 50,
          hearts: const HeartState(count: 0),
        ),
      );
      await store.write('game_in_progress', {'level': 50});
      await store.write('settings', {'musicOn': false, 'localeTag': 'es'});
      await c.read(profileProvider.notifier).resetProgress();
      final p = c.read(profileProvider);
      expect(p.coins, 100);
      expect(p.currentLevel, 1);
      expect(p.hearts.count, 5);
      expect(p.hearts.nextRefillAtUtc, isNull);
      expect(await store.read('game_in_progress'), isNull);
      final settings = await store.read('settings');
      expect(settings!['musicOn'], isFalse);
      expect(settings['localeTag'], 'es');
    });
  });
}

/// Accepts Success or AlreadyClaimed for a double tap.
Matcher get isSuccessOrClaimed => anyOf(isA<Success>(), isA<AlreadyClaimed>());
