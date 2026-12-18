import 'package:equatable/equatable.dart';

import '../../../core/config/game_economy_config.dart';
import '../../../core/purchases/purchase_models.dart';
import '../../hearts/domain/heart_state.dart';
import 'booster_kind.dart';
import 'level_stars_codec.dart';

/// The saved player profile: progress, economy, hearts, chests, tutorials,
/// daily reward fields, stats and recent grants.
class PlayerProfile extends Equatable {
  const PlayerProfile({
    this.schemaVersion = GameEconomyConfig.schemaVersion,
    this.currentLevel = 1,
    this.highestCompleted = 0,
    this.bestStars = '',
    this.coins = GameEconomyConfig.starterCoins,
    this.boosters = const {
      BoosterKind.undo: GameEconomyConfig.starterUndo,
      BoosterKind.clearDecoys: GameEconomyConfig.starterClearDecoys,
      BoosterKind.reveal: GameEconomyConfig.starterReveal,
    },
    this.hearts = const HeartState.full(),
    this.pendingChests = 0,
    this.chestsOpened = 0,
    this.level1TutorialSeen = false,
    this.clearDecoysTutorialSeen = false,
    this.clearDecoysFreeUsed = false,
    this.lastClaimLocalDate,
    this.lastClaimUtcMillis,
    this.streakDay = 0,
    this.levelsCompleted = 0,
    this.totalPlayedSeconds = 0,
    this.firstLaunchUtcMillis = 0,
    this.lastInterstitialUtcMillis,
    this.completedSinceInterstitial = 0,
    this.interstitialsToday = 0,
    this.interstitialsDate,
    this.adsRemoved = false,
    this.processedPurchaseIds = const [],
    this.entitlementsOwned = const {},
    this.purchaseCount = 0,
    this.recentGrants = const [],
    this.luckySpotsFound = const {},
    this.mapSeenLevel = 1,
    this.extras = const {},
  });

  /// Fresh-install defaults. [nowUtc] stamps `firstLaunchUtc`.
  factory PlayerProfile.fresh(DateTime nowUtc) =>
      PlayerProfile(firstLaunchUtcMillis: nowUtc.millisecondsSinceEpoch);

  final int schemaVersion;

  /// The next level to play, 1..10001 (10001 = all levels completed).
  final int currentLevel;
  final int highestCompleted;

  /// Base64 of [LevelStarsCodec].
  final String bestStars;

  final int coins;

  /// Only undo, clearDecoys and reveal are stored. Hint inventory is retired.
  final Map<BoosterKind, int> boosters;

  final HeartState hearts;
  final int pendingChests;
  final int chestsOpened;

  final bool level1TutorialSeen;
  final bool clearDecoysTutorialSeen;
  final bool clearDecoysFreeUsed;

  final String? lastClaimLocalDate;
  final int? lastClaimUtcMillis;

  /// 0 = never claimed, 1..7 = current day of the streak.
  final int streakDay;

  final int levelsCompleted;
  final int totalPlayedSeconds;
  final int firstLaunchUtcMillis;

  /// Interstitial spacing counters. Persist in the profile so they survive
  /// restarts.
  final int? lastInterstitialUtcMillis;
  final int completedSinceInterstitial;
  final int interstitialsToday;
  final String? interstitialsDate;

  /// True after a purchase removes banner and interstitial ads. Rewarded ads
  /// stay available because the player chooses to watch them.
  final bool adsRemoved;

  /// The last [GameEconomyConfig.processedPurchasesLimit] purchase ids with
  /// their product id and UTC time, so a re-delivered purchase grants once.
  final List<ProcessedPurchase> processedPurchaseIds;

  /// Owned non-consumable product ids. `remove_ads` mirrors [adsRemoved].
  final Set<String> entitlementsOwned;

  /// Number of granted purchases over the lifetime of this profile.
  final int purchaseCount;

  /// Recent grant ids, newest last, at most
  /// [GameEconomyConfig.recentGrantsLimit].
  final List<String> recentGrants;

  /// Lucky spots already collected, stored as compact ids `s<section>-<n>`.
  final Set<String> luckySpotsFound;

  /// Level the map avatar was last shown standing on.
  final int mapSeenLevel;

  /// Unknown top-level keys from a newer schema version, kept on save.
  final Map<String, Object?> extras;

  static const List<String> knownKeys = [
    'schemaVersion',
    'currentLevel',
    'highestCompleted',
    'bestStars',
    'coins',
    'boosters',
    'hearts',
    'chest',
    'flags',
    'dailyReward',
    'stats',
    'firstLaunchUtc',
    'lastInterstitialUtc',
    'completedSinceInterstitial',
    'interstitialsToday',
    'interstitialsDate',
    'adsRemoved',
    'processedPurchaseIds',
    'entitlements',
    'recentGrants',
    'luckySpots',
    'mapSeenLevel',
  ];

  int boosterCount(BoosterKind kind) => boosters[kind] ?? 0;

  int starsFor(int level) => LevelStarsCodec.starsFor(bestStars, level);

  Set<String> get recentGrantSet => recentGrants.toSet();

  bool hasGrant(String grantId) => recentGrants.contains(grantId);

  static const Object _unset = Object();

  PlayerProfile copyWith({
    int? schemaVersion,
    int? currentLevel,
    int? highestCompleted,
    String? bestStars,
    int? coins,
    Map<BoosterKind, int>? boosters,
    HeartState? hearts,
    int? pendingChests,
    int? chestsOpened,
    bool? level1TutorialSeen,
    bool? clearDecoysTutorialSeen,
    bool? clearDecoysFreeUsed,
    Object? lastClaimLocalDate = _unset,
    Object? lastClaimUtcMillis = _unset,
    int? streakDay,
    int? levelsCompleted,
    int? totalPlayedSeconds,
    int? firstLaunchUtcMillis,
    Object? lastInterstitialUtcMillis = _unset,
    int? completedSinceInterstitial,
    int? interstitialsToday,
    Object? interstitialsDate = _unset,
    bool? adsRemoved,
    List<ProcessedPurchase>? processedPurchaseIds,
    Set<String>? entitlementsOwned,
    int? purchaseCount,
    List<String>? recentGrants,
    Set<String>? luckySpotsFound,
    int? mapSeenLevel,
    Map<String, Object?>? extras,
  }) => PlayerProfile(
    schemaVersion: schemaVersion ?? this.schemaVersion,
    currentLevel: currentLevel ?? this.currentLevel,
    highestCompleted: highestCompleted ?? this.highestCompleted,
    bestStars: bestStars ?? this.bestStars,
    coins: coins ?? this.coins,
    boosters: boosters ?? this.boosters,
    hearts: hearts ?? this.hearts,
    pendingChests: pendingChests ?? this.pendingChests,
    chestsOpened: chestsOpened ?? this.chestsOpened,
    level1TutorialSeen: level1TutorialSeen ?? this.level1TutorialSeen,
    clearDecoysTutorialSeen:
        clearDecoysTutorialSeen ?? this.clearDecoysTutorialSeen,
    clearDecoysFreeUsed: clearDecoysFreeUsed ?? this.clearDecoysFreeUsed,
    lastClaimLocalDate: lastClaimLocalDate == _unset
        ? this.lastClaimLocalDate
        : lastClaimLocalDate as String?,
    lastClaimUtcMillis: lastClaimUtcMillis == _unset
        ? this.lastClaimUtcMillis
        : lastClaimUtcMillis as int?,
    streakDay: streakDay ?? this.streakDay,
    levelsCompleted: levelsCompleted ?? this.levelsCompleted,
    totalPlayedSeconds: totalPlayedSeconds ?? this.totalPlayedSeconds,
    firstLaunchUtcMillis: firstLaunchUtcMillis ?? this.firstLaunchUtcMillis,
    lastInterstitialUtcMillis: lastInterstitialUtcMillis == _unset
        ? this.lastInterstitialUtcMillis
        : lastInterstitialUtcMillis as int?,
    completedSinceInterstitial:
        completedSinceInterstitial ?? this.completedSinceInterstitial,
    interstitialsToday: interstitialsToday ?? this.interstitialsToday,
    interstitialsDate: interstitialsDate == _unset
        ? this.interstitialsDate
        : interstitialsDate as String?,
    adsRemoved: adsRemoved ?? this.adsRemoved,
    processedPurchaseIds:
        processedPurchaseIds ?? this.processedPurchaseIds,
    entitlementsOwned: entitlementsOwned ?? this.entitlementsOwned,
    purchaseCount: purchaseCount ?? this.purchaseCount,
    recentGrants: recentGrants ?? this.recentGrants,
    luckySpotsFound: luckySpotsFound ?? this.luckySpotsFound,
    mapSeenLevel: mapSeenLevel ?? this.mapSeenLevel,
    extras: extras ?? this.extras,
  );

  Map<String, Object?> toJson() => {
    ...extras,
    'schemaVersion': schemaVersion,
    'currentLevel': currentLevel,
    'highestCompleted': highestCompleted,
    'bestStars': bestStars,
    'coins': coins,
    'boosters': {
      'undo': boosterCount(BoosterKind.undo),
      'clearDecoys': boosterCount(BoosterKind.clearDecoys),
      'reveal': boosterCount(BoosterKind.reveal),
    },
    'hearts': hearts.toJson(),
    'chest': {
      'pendingChests': pendingChests,
      'chestsOpened': chestsOpened,
    },
    'flags': {
      'level1TutorialSeen': level1TutorialSeen,
      'clearDecoysTutorialSeen': clearDecoysTutorialSeen,
      'clearDecoysFreeUsed': clearDecoysFreeUsed,
    },
    'dailyReward': {
      'lastClaimLocalDate': lastClaimLocalDate,
      'lastClaimUtcMillis': lastClaimUtcMillis,
      'streakDay': streakDay,
    },
    'stats': {
      'levelsCompleted': levelsCompleted,
      'totalPlayedSeconds': totalPlayedSeconds,
      'purchaseCount': purchaseCount,
    },
    'firstLaunchUtc': firstLaunchUtcMillis,
    'lastInterstitialUtc': lastInterstitialUtcMillis,
    'completedSinceInterstitial': completedSinceInterstitial,
    'interstitialsToday': interstitialsToday,
    'interstitialsDate': interstitialsDate,
    'adsRemoved': adsRemoved,
    'processedPurchaseIds': [
      for (final purchase in processedPurchaseIds) purchase.toJson(),
    ],
    'entitlements': {
      'removeAds': adsRemoved,
      'owned': entitlementsOwned.toList()..sort(),
    },
    'recentGrants': recentGrants,
    'luckySpots': (luckySpotsFound.toList()..sort()).join(','),
    'mapSeenLevel': mapSeenLevel,
  };

  static Map<String, Object?> _map(Object? value) {
    if (value is Map<String, Object?>) return value;
    if (value is Map) return Map<String, Object?>.from(value);
    return const {};
  }

  static int _int(Object? value, int fallback) =>
      value is int ? value : (value is num ? value.toInt() : fallback);

  static bool _bool(Object? value, bool fallback) =>
      value is bool ? value : fallback;

  static int? _nullableInt(Object? value) => value is int ? value : null;

  /// Tolerant: bad or missing values fall back to defaults.
  factory PlayerProfile.fromJson(Map<String, Object?> json) {
    final extras = <String, Object?>{};
    for (final entry in json.entries) {
      if (!knownKeys.contains(entry.key)) extras[entry.key] = entry.value;
    }
    final version = _int(
      json['schemaVersion'],
      GameEconomyConfig.schemaVersion,
    );
    final boostersJson = _map(json['boosters']);
    final chest = _map(json['chest']);
    final flags = _map(json['flags']);
    final daily = _map(json['dailyReward']);
    final stats = _map(json['stats']);
    final heartsJson = _map(json['hearts']);
    final entitlements = _map(json['entitlements']);

    final currentLevel = _int(json['currentLevel'], 1).clamp(
      1,
      GameEconomyConfig.totalLevels + 1,
    );
    final grantsRaw = json['recentGrants'];
    final grants = <String>[
      if (grantsRaw is List)
        for (final item in grantsRaw)
          if (item is String) item,
    ];
    final processedRaw = json['processedPurchaseIds'];
    final processed = <ProcessedPurchase>[
      if (processedRaw is List)
        for (final item in processedRaw) ?ProcessedPurchase.fromJson(item),
    ];
    if (processed.length > GameEconomyConfig.processedPurchasesLimit) {
      processed.removeRange(
        0,
        processed.length - GameEconomyConfig.processedPurchasesLimit,
      );
    }
    final adsRemoved = _bool(
      json['adsRemoved'],
      _bool(entitlements['removeAds'], false),
    );
    final ownedRaw = entitlements['owned'];
    final owned = <String>{
      if (ownedRaw is List)
        for (final item in ownedRaw)
          if (item is String) item,
      if (adsRemoved) 'remove_ads',
    };
    final spotsRaw = json['luckySpots'];
    final spots = <String>{
      if (spotsRaw is String)
        for (final id in spotsRaw.split(','))
          if (id.isNotEmpty) id,
      if (spotsRaw is List)
        for (final item in spotsRaw)
          if (item is String && item.isNotEmpty) item,
    };
    final currentClamped = currentLevel;
    final highestClamped = _int(json['highestCompleted'], 0).clamp(
      0,
      GameEconomyConfig.totalLevels,
    );
    final seenRaw = _int(json['mapSeenLevel'], 1);
    final seenClamped = seenRaw.clamp(1, GameEconomyConfig.totalLevels);

    return PlayerProfile(
      schemaVersion: version < GameEconomyConfig.schemaVersion
          ? GameEconomyConfig.schemaVersion
          : version,
      currentLevel: currentLevel,
      highestCompleted: highestClamped,
      bestStars: json['bestStars'] is String ? json['bestStars']! as String : '',
      coins: _int(json['coins'], GameEconomyConfig.starterCoins) < 0
          ? 0
          : _int(json['coins'], GameEconomyConfig.starterCoins),
      boosters: {
        BoosterKind.undo: _nonNegative(
          boostersJson['undo'],
          GameEconomyConfig.starterUndo,
        ),
        BoosterKind.clearDecoys: _nonNegative(
          boostersJson['clearDecoys'],
          GameEconomyConfig.starterClearDecoys,
        ),
        BoosterKind.reveal: _nonNegative(
          boostersJson['reveal'],
          GameEconomyConfig.starterReveal,
        ),
      },
      hearts: heartsJson.isEmpty
          ? const HeartState.full()
          : HeartState.fromJson(heartsJson),
      pendingChests: _nonNegative(chest['pendingChests'], 0),
      chestsOpened: _nonNegative(chest['chestsOpened'], 0),
      level1TutorialSeen: _bool(flags['level1TutorialSeen'], false),
      clearDecoysTutorialSeen: _bool(flags['clearDecoysTutorialSeen'], false),
      clearDecoysFreeUsed: _bool(flags['clearDecoysFreeUsed'], false),
      lastClaimLocalDate: daily['lastClaimLocalDate'] is String
          ? daily['lastClaimLocalDate']! as String
          : null,
      lastClaimUtcMillis: _nullableInt(daily['lastClaimUtcMillis']),
      streakDay: _int(daily['streakDay'], 0).clamp(0, 7),
      levelsCompleted: _nonNegative(stats['levelsCompleted'], 0),
      totalPlayedSeconds: _nonNegative(stats['totalPlayedSeconds'], 0),
      firstLaunchUtcMillis: _int(json['firstLaunchUtc'], 0),
      lastInterstitialUtcMillis: _nullableInt(json['lastInterstitialUtc']),
      completedSinceInterstitial: _nonNegative(
        json['completedSinceInterstitial'],
        0,
      ),
      interstitialsToday: _nonNegative(json['interstitialsToday'], 0),
      interstitialsDate: json['interstitialsDate'] is String
          ? json['interstitialsDate']! as String
          : null,
      adsRemoved: adsRemoved,
      processedPurchaseIds: processed,
      entitlementsOwned: owned,
      purchaseCount: _nonNegative(stats['purchaseCount'], 0),
      recentGrants: grants.length > GameEconomyConfig.recentGrantsLimit
          ? grants.sublist(grants.length - GameEconomyConfig.recentGrantsLimit)
          : grants,
      luckySpotsFound: spots,
      mapSeenLevel: seenRaw < 1
          ? currentClamped.clamp(1, GameEconomyConfig.totalLevels)
          : seenClamped,
      extras: extras,
    );
  }

  static int _nonNegative(Object? value, int fallback) {
    final v = _int(value, fallback);
    return v < 0 ? 0 : v;
  }

  @override
  List<Object?> get props => [
    schemaVersion,
    currentLevel,
    highestCompleted,
    bestStars,
    coins,
    boosters,
    hearts,
    pendingChests,
    chestsOpened,
    level1TutorialSeen,
    clearDecoysTutorialSeen,
    clearDecoysFreeUsed,
    lastClaimLocalDate,
    lastClaimUtcMillis,
    streakDay,
    levelsCompleted,
    totalPlayedSeconds,
    firstLaunchUtcMillis,
    lastInterstitialUtcMillis,
    completedSinceInterstitial,
    interstitialsToday,
    interstitialsDate,
    adsRemoved,
    processedPurchaseIds,
    entitlementsOwned,
    purchaseCount,
    recentGrants,
    luckySpotsFound,
    mapSeenLevel,
    extras,
  ];
}
