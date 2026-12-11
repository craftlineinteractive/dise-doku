import 'dart:collection';
import 'dart:convert';
import 'dart:isolate';

import '../../game/data/level_repository.dart';
import '../../game/domain/domain.dart';
import '../domain/generator/level_generator.dart';

/// A repository that can prepare levels before they are asked for.
abstract interface class LevelPrewarmer {
  /// Starts building the next levels in the background.
  void prewarmFrom(int levelNumber, {int count});
}

/// Levels 1 to N from the generator, kept in a small cache.
///
/// The hand-made samples stay as the emergency fallback: if a level cannot be
/// generated, the player still gets a playable board instead of an error.
class GeneratedLevelRepository implements LevelRepository, LevelPrewarmer {
  GeneratedLevelRepository({
    this.generator = const LevelGenerator(),
    this.fallback = const SampleLevelRepository(),
    this.cacheSize = 50,
  });

  final LevelGenerator generator;
  final LevelRepository fallback;
  final int cacheSize;

  final LinkedHashMap<int, LevelDefinition> _cache =
      LinkedHashMap<int, LevelDefinition>();
  final Set<int> _building = <int>{};

  /// How many levels the cache holds right now.
  int get cachedCount => _cache.length;

  bool isCached(int levelNumber) => _cache.containsKey(levelNumber);

  @override
  LevelDefinition levelFor(int number) {
    final cached = _cache.remove(number);
    if (cached != null) {
      _cache[number] = cached;
      return cached;
    }
    try {
      final level = generator.generate(number);
      _remember(number, level);
      return level;
    } on LevelGenerationException {
      return fallback.levelFor(number);
    }
  }

  @override
  void prewarmFrom(int levelNumber, {int count = 3}) {
    for (var n = levelNumber; n < levelNumber + count; n++) {
      if (n < 1) continue;
      if (_cache.containsKey(n) || !_building.add(n)) continue;
      _buildInBackground(n);
    }
  }

  Future<void> _buildInBackground(int number) async {
    final source = generator;
    try {
      final encoded = await Isolate.run(
        () => jsonEncode(source.generate(number).toJson()),
      );
      final json = jsonDecode(encoded) as Map<String, Object?>;
      _remember(number, LevelDefinition.fromJson(json));
    } catch (_) {
      // No isolate here, or the encode failed: build it on this isolate so the
      // next call is still a cache hit. A failure is not fatal either way.
      try {
        _remember(number, source.generate(number));
      } on LevelGenerationException {
        // The fallback handles this level when it is asked for.
      }
    } finally {
      _building.remove(number);
    }
  }

  void _remember(int number, LevelDefinition level) {
    _cache.remove(number);
    _cache[number] = level;
    while (_cache.length > cacheSize) {
      _cache.remove(_cache.keys.first);
    }
  }
}
