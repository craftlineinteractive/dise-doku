import '../../../core/config/game_economy_config.dart';

/// Migration chain for the profile save file.
///
/// Each step moves one schema version up. Version 1 is the first shipped
/// version; the v0 step reads the legacy flat fixture (`coins`, `hearts` as
/// an int, `level`, `boosters`) so the next version can bump safely.
abstract final class ProfileMigrations {
  static const int currentVersion = GameEconomyConfig.schemaVersion;

  /// Returns a migrated copy. A newer version passes through untouched.
  static Map<String, dynamic> migrate(Map<String, dynamic> json) {
    var data = Map<String, dynamic>.of(json);
    final raw = data['schemaVersion'];
    final version = raw is int ? raw : 0;
    if (version >= currentVersion) return data;

    var v = version;
    while (v < currentVersion) {
      data = switch (v) {
        0 => _v0ToV1(data),
        1 => _v1ToV2(data),
        2 => _v2ToV3(data),
        3 => _v3ToV4(data),
        _ => data,
      };
      v++;
      data['schemaVersion'] = v;
    }
    return data;
  }

  /// v0 legacy shape -> v1 nested shape. Unknown keys are kept.
  static Map<String, dynamic> _v0ToV1(Map<String, dynamic> json) {
    final next = Map<String, dynamic>.of(json);

    // level -> currentLevel
    if (!next.containsKey('currentLevel') && next['level'] is int) {
      next['currentLevel'] = next['level'];
    }
    next.remove('level');

    // hearts as a plain count -> heart object
    if (next['hearts'] is int) {
      next['hearts'] = {'count': next['hearts']};
    }

    // flat boosters stay the same keys inside the boosters object
    final stars = next['starsByLevel'];
    if (stars is Map && next['bestStars'] == null) {
      next['bestStars'] = '';
    }
    next.remove('starsByLevel');
    next['schemaVersion'] = 1;
    return next;
  }

  /// v1 -> v2: ads flag and interstitial counters. Unknown keys are kept.
  static Map<String, dynamic> _v1ToV2(Map<String, dynamic> json) {
    final next = Map<String, dynamic>.of(json);
    next.putIfAbsent('adsRemoved', () => false);
    next.putIfAbsent('lastInterstitialUtc', () => null);
    next.putIfAbsent('completedSinceInterstitial', () => 0);
    next.putIfAbsent('interstitialsToday', () => 0);
    next.putIfAbsent('interstitialsDate', () => null);
    next['schemaVersion'] = 2;
    return next;
  }

  /// v2 -> v3: purchase history, entitlements and lifetime purchase count.
  static Map<String, dynamic> _v2ToV3(Map<String, dynamic> json) {
    final next = Map<String, dynamic>.of(json);
    next.putIfAbsent('processedPurchaseIds', () => <Object?>[]);
    final adsRemoved = next['adsRemoved'] == true;
    final existing = next['entitlements'];
    final entitlements = existing is Map
        ? Map<String, dynamic>.from(existing)
        : <String, dynamic>{};
    entitlements.putIfAbsent('removeAds', () => adsRemoved);
    if (entitlements['owned'] is! List) {
      entitlements['owned'] = adsRemoved ? ['remove_ads'] : <String>[];
    }
    next['entitlements'] = entitlements;
    final stats = next['stats'] is Map
        ? Map<String, dynamic>.from(next['stats'] as Map)
        : <String, dynamic>{};
    stats.putIfAbsent('purchaseCount', () => 0);
    next['stats'] = stats;
    next['schemaVersion'] = 3;
    return next;
  }

  /// v3 -> v4: lucky spot ids and the level the map avatar was last seen on.
  /// Existing players skip the walk: mapSeenLevel starts at highestCompleted+1
  /// clamped to currentLevel so a migrated profile does not walk a long way.
  static Map<String, dynamic> _v3ToV4(Map<String, dynamic> json) {
    final next = Map<String, dynamic>.of(json);
    next.putIfAbsent('luckySpots', () => '');
    if (next['mapSeenLevel'] == null) {
      final highest = next['highestCompleted'] is int
          ? next['highestCompleted'] as int
          : 0;
      final current = next['currentLevel'] is int
          ? next['currentLevel'] as int
          : 1;
      final upper = current.clamp(1, GameEconomyConfig.totalLevels);
      next['mapSeenLevel'] = (highest + 1).clamp(1, upper);
    }
    next['schemaVersion'] = 4;
    return next;
  }
}
