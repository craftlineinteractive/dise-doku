import 'dart:collection';
import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/services.dart';

import '../../game/data/level_repository.dart';
import '../../game/domain/domain.dart';
import 'level_prewarmer.dart';

/// Parses one section file in a background isolate. Top level, so the isolate
/// can run it on its own.
List<Map<String, Object?>> parseSection(String source) {
  final json = jsonDecode(source) as Map<String, Object?>;
  final version = json['schemaVersion'] as int? ?? 0;
  if (version != LevelDefinition.schemaVersion) {
    throw FormatException('Section schema version $version is not supported');
  }
  return [
    for (final entry in (json['levels'] as List? ?? const []))
      (entry as Map).cast<String, Object?>(),
  ];
}

/// Levels from the JSON section files under `assets/levels/`.
///
/// A section holds [levelsPerSection] levels. A section is read once, parsed in
/// a background isolate and kept in a small cache; the three newest sections
/// stay in memory. [levelFor] never waits: if the section of a level is not
/// loaded yet, the call starts the load and returns [fallback] for now, and the
/// next call gets the real level. The game preloads ahead of the player, so the
/// fallback is only seen when a level is skipped to.
///
/// A missing or corrupt file is not fatal: the fallback level is played instead.
class AssetLevelRepository implements LevelRepository, LevelPrewarmer {
  AssetLevelRepository({
    this.bundle,
    this.fallback = const SampleLevelRepository(),
    this.levelsPerSection = 100,
    this.maxSections = 100,
    this.cacheSections = 3,
  });

  /// Where the section files are read from. Null means the root bundle.
  final AssetBundle? bundle;
  final LevelRepository fallback;
  final int levelsPerSection;
  final int maxSections;
  final int cacheSections;

  final LinkedHashMap<int, Map<int, LevelDefinition>> _cache =
      LinkedHashMap<int, Map<int, LevelDefinition>>();
  final Set<int> _loading = <int>{};

  /// The newest error per section, for the lab and the tests.
  final Map<int, String> errors = <int, String>{};

  /// Which section a level lives in. Sections start at 1.
  int sectionOf(int levelNumber) =>
      levelNumber < 1 ? 1 : (levelNumber - 1) ~/ levelsPerSection + 1;

  /// The asset path of a section, for example `assets/levels/section_001.json`.
  String pathOf(int section) =>
      'assets/levels/section_${section.toString().padLeft(3, '0')}.json';

  bool isLoaded(int section) => _cache.containsKey(section);

  int get loadedSections => _cache.length;

  @override
  int get levelCount => totalLevels;

  /// Asks for one level. Anything above the last level is a typed result, not
  /// an error, so the end of the game is a screen and not a crash.
  LevelLookup lookup(int number) {
    if (number > totalLevels) return LevelsExhausted(number);
    final requested = number < 1 ? 1 : number;
    final section = sectionOf(requested);
    final levels = _cache.remove(section);
    if (levels != null) {
      _cache[section] = levels;
      final level = levels[requested];
      return LevelFound(level ?? fallback.levelFor(requested));
    }
    if (section <= maxSections) {
      // Load it for the next call, and keep playing something now.
      prewarmFrom(requested, count: 1);
    }
    return LevelFound(fallback.levelFor(requested));
  }

  @override
  LevelDefinition levelFor(int number) {
    final clamped = number > totalLevels
        ? totalLevels
        : (number < 1 ? 1 : number);
    final result = lookup(clamped);
    return switch (result) {
      LevelFound(:final level) => level,
      LevelsExhausted() => fallback.levelFor(clamped),
    };
  }

  @override
  void prewarmFrom(int levelNumber, {int count = 3}) {
    for (var number = levelNumber; number < levelNumber + count; number++) {
      if (number < 1) continue;
      final section = sectionOf(number);
      if (section > maxSections) continue;
      if (_cache.containsKey(section) || _loading.contains(section)) continue;
      loadSection(section);
    }
  }

  /// Reads the section of [levelNumber] now and completes when it is in the
  /// cache. Call it before the first frame.
  Future<void> preload(int levelNumber) => loadSection(sectionOf(levelNumber));

  /// Reads [section] now and completes when it is in the cache.
  Future<void> loadSection(int section) async {
    if (section < 1 || section > maxSections) return;
    if (_cache.containsKey(section) || _loading.contains(section)) return;
    _loading.add(section);
    try {
      final source = await (bundle ?? rootBundle).loadString(pathOf(section));
      final maps = await Isolate.run(() => parseSection(source));
      final first = (section - 1) * levelsPerSection + 1;
      final levels = <int, LevelDefinition>{
        for (var i = 0; i < maps.length; i++)
          int.tryParse('${maps[i]['id']}') ?? first + i:
              LevelDefinition.fromJson(maps[i]),
      };
      if (levels.isEmpty) throw const FormatException('Section is empty');
      _remember(section, levels);
      errors.remove(section);
    } catch (error) {
      errors[section] = '$error';
    } finally {
      _loading.remove(section);
    }
  }

  void _remember(int section, Map<int, LevelDefinition> levels) {
    _cache.remove(section);
    _cache[section] = levels;
    while (_cache.length > cacheSections) {
      _cache.remove(_cache.keys.first);
    }
  }
}
