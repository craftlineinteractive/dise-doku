import 'dart:convert';

import 'package:disedoku/features/game/data/level_repository.dart';
import 'package:disedoku/features/game/data/sample_levels.dart';
import 'package:disedoku/features/levels/data/generated_level_repository.dart';
import 'package:disedoku/features/levels/domain/generator/level_generator.dart';
import 'package:flutter_test/flutter_test.dart';

const generator = LevelGenerator();

/// A generator that never succeeds, to prove the fallback works.
class _FailingGenerator extends LevelGenerator {
  const _FailingGenerator();

  @override
  GeneratedLevel generateWithReport(int levelNumber) =>
      throw LevelGenerationException(levelNumber);
}

void main() {
  test('a level comes from the generator and is deterministic', () {
    final first = GeneratedLevelRepository();
    final second = GeneratedLevelRepository();

    for (var n = 1; n <= 20; n++) {
      expect(
        jsonEncode(first.levelFor(n).toJson()),
        jsonEncode(second.levelFor(n).toJson()),
        reason: 'level $n',
      );
      expect(
        jsonEncode(first.levelFor(n).toJson()),
        jsonEncode(generator.generate(n).toJson()),
        reason: 'level $n',
      );
    }
  });

  test('the same number gives the same level between runs', () {
    final encoded = [
      for (var n = 1; n <= 12; n++)
        jsonEncode(GeneratedLevelRepository().levelFor(n).toJson()),
    ];
    final again = [
      for (var n = 1; n <= 12; n++)
        jsonEncode(GeneratedLevelRepository().levelFor(n).toJson()),
    ];
    expect(again, encoded);
  });

  test('the cache hands back the same object', () {
    final repository = GeneratedLevelRepository();
    final first = repository.levelFor(9);
    final second = repository.levelFor(9);
    expect(identical(first, second), isTrue);
    expect(repository.isCached(9), isTrue);
    expect(repository.cachedCount, 1);
  });

  test('the cache keeps at most 50 levels', () {
    final repository = GeneratedLevelRepository();
    for (var n = 1; n <= 60; n++) {
      repository.levelFor(n);
    }
    expect(repository.cachedCount, 50);
    expect(repository.isCached(1), isFalse);
    expect(repository.isCached(60), isTrue);
  });

  test('the sample levels are still used when generation fails', () {
    final repository = GeneratedLevelRepository(
      generator: const _FailingGenerator(),
    );
    final level = repository.levelFor(3);
    expect(level.id, SampleLevels.forNumber(3).id);
  });

  test('a fallback repository is optional', () {
    final repository = GeneratedLevelRepository(generator: const _FailingGenerator());
    expect(repository.levelFor(1), isNotNull);
    expect(const SampleLevelRepository().levelFor(500), isNotNull);
  });

  test('prewarm fills the cache with the same level', () async {
    final repository = GeneratedLevelRepository();
    repository.prewarmFrom(4, count: 3);
    // Give the background builds a moment.
    await Future<void>.delayed(const Duration(milliseconds: 400));

    expect(repository.isCached(4), isTrue);
    expect(repository.isCached(6), isTrue);
    for (final n in [4, 5, 6]) {
      expect(
        jsonEncode(repository.levelFor(n).toJson()),
        jsonEncode(generator.generate(n).toJson()),
        reason: 'level $n',
      );
    }
  });

  test('prewarm never builds the same level twice', () {
    final repository = GeneratedLevelRepository();
    final before = repository.cachedCount;
    repository.prewarmFrom(1, count: 3);
    repository.prewarmFrom(1, count: 3);
    expect(repository.cachedCount, before);
  });

  test('a failed prewarm leaves the level to the foreground', () async {
    final repository = GeneratedLevelRepository(
      generator: const _FailingGenerator(),
    );
    repository.prewarmFrom(1, count: 1);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(repository.cachedCount, 0);
    expect(repository.levelFor(1).id, SampleLevels.forNumber(1).id);
  });
}
