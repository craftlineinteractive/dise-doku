import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/game_economy_config.dart';
import '../../../core/time/clock_provider.dart';
import '../../game/domain/engine/level_score.dart';
import '../../hearts/domain/heart_rules.dart';
import '../../rewards/data/chest_rewards.dart';
import '../domain/booster_kind.dart';
import '../domain/level_stars_codec.dart';
import '../domain/player_profile.dart';
import 'profile_controller.dart';

/// Result of one economy transaction.
sealed class EconomyResult {
  const EconomyResult();
}

final class Success extends EconomyResult {
  const Success(this.profile);
  final PlayerProfile profile;
}

final class InsufficientCoins extends EconomyResult {
  const InsufficientCoins();
}

final class LimitReached extends EconomyResult {
  const LimitReached();
}

final class AlreadyClaimed extends EconomyResult {
  const AlreadyClaimed();
}

/// Atomic transactions over the profile. Each call computes the new profile,
/// validates, then commits once and flushes the save.
class EconomyService {
  EconomyService(this._ref);

  final Ref _ref;

  PlayerProfile get _profile => _ref.read(profileProvider);

  DateTime get _nowUtc => _ref.read(clockProvider).now().toUtc();

  EconomyResult _commit(PlayerProfile next) {
    _ref.read(profileProvider.notifier).commit(next);
    _ref.read(profileProvider.notifier).flush();
    return Success(next);
  }

  List<String> _withGrant(List<String> grants, String grantId) {
    final next = [...grants, grantId];
    if (next.length > GameEconomyConfig.recentGrantsLimit) {
      next.removeRange(0, next.length - GameEconomyConfig.recentGrantsLimit);
    }
    return next;
  }

  Map<BoosterKind, int> _boostersWith(PlayerProfile p, BoosterKind type, int n) {
    final map = Map<BoosterKind, int>.of(p.boosters);
    map[type] = p.boosterCount(type) + n;
    map.remove(BoosterKind.hint);
    return map;
  }

  // ---- Coins --------------------------------------------------------------

  /// Adds coins. With [grantId], pays once for that id.
  EconomyResult earnCoins(int amount, {String? grantId}) {
    final p = _profile;
    if (grantId != null && p.hasGrant(grantId)) return const AlreadyClaimed();
    if (amount <= 0) return Success(p);
    return _commit(
      p.copyWith(
        coins: p.coins + amount,
        recentGrants: grantId == null
            ? p.recentGrants
            : _withGrant(p.recentGrants, grantId),
      ),
    );
  }

  /// Spends coins. Coins never go negative.
  EconomyResult spendCoins(int amount) {
    final p = _profile;
    if (amount <= 0) return Success(p);
    if (p.coins < amount) return const InsufficientCoins();
    return _commit(p.copyWith(coins: p.coins - amount));
  }

  // ---- Boosters -----------------------------------------------------------

  /// Adds [amount] of [type]. Hint inventory is retired: no-op.
  EconomyResult addBooster(BoosterKind type, int amount, {String? grantId}) {
    final p = _profile;
    if (grantId != null && p.hasGrant(grantId)) return const AlreadyClaimed();
    if (type == BoosterKind.hint) return const LimitReached();
    if (amount <= 0) return Success(p);
    return _commit(
      p.copyWith(
        boosters: _boostersWith(p, type, amount),
        recentGrants: grantId == null
            ? p.recentGrants
            : _withGrant(p.recentGrants, grantId),
      ),
    );
  }

  /// Consumes one booster from the inventory.
  EconomyResult consumeBooster(BoosterKind type) {
    final p = _profile;
    if (type == BoosterKind.hint) return Success(p);
    final count = p.boosterCount(type);
    if (count <= 0) return const LimitReached();
    return _commit(p.copyWith(boosters: _boostersWith(p, type, -1)));
  }

  /// Buys one booster for its config price, one atomic commit.
  EconomyResult buyBooster(BoosterKind type) {
    final p = _profile;
    if (type == BoosterKind.hint) return const LimitReached();
    final price = switch (type) {
      BoosterKind.undo => GameEconomyConfig.priceUndo,
      BoosterKind.clearDecoys => GameEconomyConfig.priceClearDecoys,
      BoosterKind.reveal => GameEconomyConfig.priceReveal,
      BoosterKind.hint => 0,
    };
    if (p.coins < price) return const InsufficientCoins();
    return _commit(
      p.copyWith(
        coins: p.coins - price,
        boosters: _boostersWith(p, type, 1),
      ),
    );
  }

  // ---- Hearts -------------------------------------------------------------

  /// Refills hearts to the maximum for the config price.
  EconomyResult refillHeartsWithCoins() {
    final p = _profile;
    if (p.hearts.count >= GameEconomyConfig.maxHearts) {
      return const LimitReached();
    }
    if (p.coins < GameEconomyConfig.heartRefillPrice) {
      return const InsufficientCoins();
    }
    final synced = HeartRules.sync(p.hearts, _nowUtc);
    if (synced.count >= GameEconomyConfig.maxHearts) {
      // The timer already filled them: charge nothing.
      return _commit(p.copyWith(hearts: synced));
    }
    return _commit(
      p.copyWith(
        coins: p.coins - GameEconomyConfig.heartRefillPrice,
        hearts: HeartRules.refillAll(synced, _nowUtc),
      ),
    );
  }

  // ---- Grants -------------------------------------------------------------

  /// One idempotent grant: coins, boosters and pending chests together, plus
  /// an optional extra profile change (used by the daily claim).
  EconomyResult applyGrant({
    required String grantId,
    int coins = 0,
    Map<BoosterKind, int> boosters = const {},
    int pendingChests = 0,
    PlayerProfile Function(PlayerProfile profile)? also,
  }) {
    var p = _profile;
    if (p.hasGrant(grantId)) return const AlreadyClaimed();
    if (also != null) p = also(p);
    var next = p.copyWith(
      coins: p.coins + (coins > 0 ? coins : 0),
      pendingChests: p.pendingChests + (pendingChests > 0 ? pendingChests : 0),
      recentGrants: _withGrant(p.recentGrants, grantId),
    );
    if (boosters.isNotEmpty) {
      final map = Map<BoosterKind, int>.of(next.boosters);
      for (final entry in boosters.entries) {
        if (entry.key == BoosterKind.hint || entry.value <= 0) continue;
        map[entry.key] = next.boosterCount(entry.key) + entry.value;
      }
      map.remove(BoosterKind.hint);
      next = next.copyWith(boosters: map);
    }
    return _commit(next);
  }

  // ---- Progress -----------------------------------------------------------

  /// Completes [level] with [stars]. Pays the win reward only on the first
  /// completion; a replay updates the best stars and pays nothing.
  EconomyResult completeLevel(int level, int stars) {
    final p = _profile;
    if (level < 1 || level > GameEconomyConfig.totalLevels) {
      return const LimitReached();
    }
    final clampedStars = stars.clamp(1, GameEconomyConfig.maxStarsPerLevel);
    final grantId = 'win-$level';
    final isReplay =
        level <= p.highestCompleted || p.hasGrant(grantId);
    final bestStars = LevelStarsCodec.withBest(
      p.bestStars,
      level,
      clampedStars,
    );
    final nextLevel = (level + 1).clamp(1, GameEconomyConfig.totalLevels + 1);
    final currentLevel = nextLevel > p.currentLevel
        ? nextLevel
        : p.currentLevel;

    if (isReplay) {
      return _commit(
        p.copyWith(
          bestStars: bestStars,
          completedSinceInterstitial: p.completedSinceInterstitial + 1,
        ),
      );
    }

    final coins = LevelScore.coins(stars: clampedStars);
    final chest = ChestRewards.isChestLevel(level) ? 1 : 0;
    return _commit(
      p.copyWith(
        bestStars: bestStars,
        currentLevel: currentLevel,
        highestCompleted: level > p.highestCompleted
            ? level
            : p.highestCompleted,
        coins: p.coins + coins,
        pendingChests: p.pendingChests + chest,
        levelsCompleted: p.levelsCompleted + 1,
        completedSinceInterstitial: p.completedSinceInterstitial + 1,
        recentGrants: _withGrant(p.recentGrants, grantId),
      ),
    );
  }

  /// Opens the chest of [level]: consumes one pending chest, credits the
  /// config reward and increments chestsOpened.
  EconomyResult openChest(int level) {
    final p = _profile;
    if (!ChestRewards.isChestLevel(level)) return const LimitReached();
    final grantId = 'chest-$level';
    if (p.hasGrant(grantId)) return const AlreadyClaimed();
    if (p.pendingChests <= 0) return const LimitReached();
    final reward = ChestRewards.forChest(ChestRewards.numberFor(level));
    final map = Map<BoosterKind, int>.of(p.boosters);
    if (reward.undo > 0) {
      map[BoosterKind.undo] = p.boosterCount(BoosterKind.undo) + reward.undo;
    }
    if (reward.clearDecoys > 0) {
      map[BoosterKind.clearDecoys] =
          p.boosterCount(BoosterKind.clearDecoys) + reward.clearDecoys;
    }
    if (reward.reveal > 0) {
      map[BoosterKind.reveal] = p.boosterCount(BoosterKind.reveal) + reward.reveal;
    }
    map.remove(BoosterKind.hint);
    return _commit(
      p.copyWith(
        coins: p.coins + reward.coins,
        boosters: map,
        pendingChests: p.pendingChests - 1,
        chestsOpened: p.chestsOpened + 1,
        recentGrants: _withGrant(p.recentGrants, grantId),
      ),
    );
  }
}

final Provider<EconomyService> economyServiceProvider =
    Provider<EconomyService>(EconomyService.new);
