import '../../../core/config/game_economy_config.dart';
import 'heart_state.dart';

/// Pure heart rules. The single place for refill and loss logic.
abstract final class HeartRules {
  static final int _intervalMs =
      GameEconomyConfig.heartRefillInterval.inMilliseconds;

  /// Refills hearts from timestamps and guards against a clock rollback.
  static HeartState sync(HeartState state, DateTime nowUtc) {
    final now = nowUtc.millisecondsSinceEpoch;
    final last = state.lastSeenUtc;
    // Clock moved back: grant nothing, keep the timer and the old lastSeen.
    // It also never extends an unlimited-hearts window.
    if (last != null && now < last) return state;

    final unlimitedUntil = state.unlimitedUntilUtc;
    final wasUnlimited = state.isUnlimitedAt(nowUtc);

    if (wasUnlimited) {
      // The refill timer is frozen. Store its target as deadline = end of the
      // unlimited window + the time that was left when unlimited began. A
      // target above the window end is already normalized and stays still.
      int? next = state.nextRefillAtUtc;
      final until = unlimitedUntil!;
      final count = state.count.clamp(0, GameEconomyConfig.maxHearts);
      if (next == null && count < GameEconomyConfig.maxHearts) {
        next = until + _intervalMs;
      } else if (next != null && next <= until) {
        final remaining = next > now ? next - now : 0;
        next = until + remaining;
      }
      return state.copyWith(
        count: count,
        nextRefillAtUtc: next,
        lastSeenUtc: now,
      );
    }

    var count = state.count.clamp(0, GameEconomyConfig.maxHearts);
    int? next = state.nextRefillAtUtc;
    var expired = false;

    // Unlimited ended (possibly while the app was closed). Normalize a legacy
    // unnormalized timer from the last seen moment, then clear the window.
    if (unlimitedUntil != null && now >= unlimitedUntil) {
      if (next != null && next <= unlimitedUntil) {
        final remaining = last != null && next > last ? next - last : 0;
        next = unlimitedUntil + remaining;
      }
      expired = true;
    }

    if (count >= GameEconomyConfig.maxHearts) {
      count = GameEconomyConfig.maxHearts;
      next = null;
    } else if (next == null) {
      next = now + _intervalMs;
    } else if (now >= next) {
      final elapsed = now - next;
      final due = 1 + elapsed ~/ _intervalMs;
      final total = count + due;
      if (total >= GameEconomyConfig.maxHearts) {
        count = GameEconomyConfig.maxHearts;
        next = null;
      } else {
        count = total;
        next = next + due * _intervalMs;
      }
    }

    final synced = state.copyWith(
      count: count,
      nextRefillAtUtc: next,
      lastSeenUtc: now,
    );
    return expired ? synced.copyWith(unlimitedUntilUtc: null) : synced;
  }

  /// Loses one heart. Sets the refill timer when it was not running.
  static HeartState loseHeart(HeartState state, DateTime nowUtc) {
    final now = nowUtc.millisecondsSinceEpoch;
    if (state.isUnlimitedAt(nowUtc)) return state;
    if (state.count <= 0) return state;
    final count = state.count - 1;
    final next = state.nextRefillAtUtc ?? now + _intervalMs;
    return state.copyWith(
      count: count,
      nextRefillAtUtc: next,
      lastSeenUtc: _max(state.lastSeenUtc, now),
    );
  }

  /// Adds [amount] hearts, capped at the maximum.
  static HeartState addHeart(HeartState state, DateTime nowUtc, {int amount = 1}) {
    if (amount <= 0) return state;
    final now = nowUtc.millisecondsSinceEpoch;
    final count = (state.count + amount).clamp(0, GameEconomyConfig.maxHearts);
    int? next = state.nextRefillAtUtc;
    if (count >= GameEconomyConfig.maxHearts) {
      next = null;
    } else {
      next ??= now + _intervalMs;
    }
    return state.copyWith(
      count: count,
      nextRefillAtUtc: next,
      lastSeenUtc: _max(state.lastSeenUtc, now),
    );
  }

  /// Refills to the maximum and clears the timer.
  static HeartState refillAll(HeartState state, DateTime nowUtc) {
    final now = nowUtc.millisecondsSinceEpoch;
    return state.copyWith(
      count: GameEconomyConfig.maxHearts,
      nextRefillAtUtc: null,
      lastSeenUtc: _max(state.lastSeenUtc, now),
    );
  }

  /// Time until the next heart, or null when hearts are full or unlimited.
  static Duration? timeToNext(HeartState state, DateTime nowUtc) {
    if (state.count >= GameEconomyConfig.maxHearts) return null;
    if (state.isUnlimitedAt(nowUtc)) return null;
    final next = state.nextRefillAtUtc;
    if (next == null) return GameEconomyConfig.heartRefillInterval;
    final remaining = next - nowUtc.millisecondsSinceEpoch;
    if (remaining <= 0) return Duration.zero;
    return Duration(milliseconds: remaining);
  }

  /// Levels below [GameEconomyConfig.firstHeartLevel] are always free to
  /// start. Higher levels need one heart or unlimited hearts.
  static bool canStartLevel(HeartState state, int level, DateTime nowUtc) {
    if (level < GameEconomyConfig.firstHeartLevel) return true;
    if (state.isUnlimitedAt(nowUtc)) return true;
    return state.count > 0;
  }

  /// `mm:ss`, Western digits only.
  static String formatCountdown(Duration duration) {
    final total = duration.inSeconds < 0 ? 0 : duration.inSeconds;
    final minutes = total ~/ 60;
    final seconds = total % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  static int _max(int? a, int b) => a == null || b > a ? b : a;
}
