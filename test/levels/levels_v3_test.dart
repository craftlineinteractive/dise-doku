import 'dart:convert';
import 'dart:io';

import 'package:disedoku/features/game/data/level_repository.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/levels/data/asset_level_repository.dart';
import 'package:disedoku/features/levels/domain/generator/level_generator.dart';
import 'package:disedoku/features/levels/domain/generator/section_mix.dart';
import 'package:disedoku/features/levels/domain/generator/tier_spec.dart';
import 'package:disedoku/features/levels/domain/solver/level_solver.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const generator = LevelGenerator();
const solver = LevelSolver(budget: null);

String _path(int section) =>
    'assets/levels/section_${section.toString().padLeft(3, '0')}.json';

String _readSection(int section) => File(_path(section)).readAsStringSync();

List<LevelDefinition> _levelsOf(int section) {
  final json = jsonDecode(_readSection(section)) as Map<String, Object?>;
  return [
    for (final entry in (json['levels'] as List))
      LevelDefinition.fromJson((entry as Map).cast<String, Object?>()),
  ];
}

/// The decoy face of [level], if it has a decoy stack.
int? _decoyValue(LevelDefinition level) {
  for (final stack in level.tray) {
    if (stack.isDecoy) return stack.value.value;
  }
  return null;
}

/// True when no complete solution of [level] can use its decoy face.
bool _decoyIsUnusable(LevelDefinition level) {
  final decoy = _decoyValue(level);
  if (decoy == null) return true;
  final supply = LevelSolver.traySupply(level.tray);
  for (final stack in level.tray) {
    if (!stack.isDecoy) continue;
    supply.update(
      stack.value.value,
      (count) => count + (stack.count ?? 1),
      ifAbsent: () => stack.count ?? 1,
    );
  }
  final result = solver.search(
    level,
    fixed: {
      for (final entry in level.lockedDice.entries)
        entry.key: entry.value.value.value,
    },
    available: supply,
    limit: 40,
    maxPlacements: level.parMoves,
  );
  if (!result.complete) return false;
  for (final solution in result.solutions) {
    if (solution.values.contains(decoy)) return false;
  }
  return true;
}

void main() {
  final levels = <LevelDefinition>[];

  setUpAll(() {
    for (var section = 1; section <= 100; section++) {
      levels.addAll(_levelsOf(section));
    }
  });

  test('the game ships 100 sections of 100 levels', () {
    expect(totalLevels, 10000);
    expect(levelsPerSection, 100);
    for (var section = 1; section <= 100; section++) {
      expect(File(_path(section)).existsSync(), isTrue, reason: '$section');
      final levelsOfSection = _levelsOf(section);
      expect(levelsOfSection, hasLength(100), reason: '$section');
      for (var i = 0; i < levelsOfSection.length; i++) {
        expect(levelsOfSection[i].id, '${(section - 1) * 100 + i + 1}');
      }
    }
  });

  test('the files carry schema 3 and the tier name', () {
    for (var section = 1; section <= 100; section++) {
      final json =
          jsonDecode(_readSection(section)) as Map<String, Object?>;
      expect(json['schemaVersion'], LevelDefinition.schemaVersion);
      for (final entry in (json['levels'] as List)) {
        final level = LevelDefinition.fromJson(
          (entry as Map).cast<String, Object?>(),
        );
        expect(level.tierName, isIn(['easy', 'medium', 'hard']));
      }
    }
  });

  test('every level of the game validates and is solvable', () {
    for (final level in levels) {
      expect(level.validate, returnsNormally, reason: level.id);
      final result = solver.solve(
        level,
        limit: 2,
        maxPlacements: level.parMoves,
      );
      expect(result.hasSolution, isTrue, reason: level.id);
      expect(
        result.solutions.first.length,
        lessThanOrEqualTo(level.parMoves),
        reason: level.id,
      );
    }
  }, timeout: const Timeout(Duration(minutes: 6)));

  test('every section holds 45 easy, 40 medium and 15 hard levels', () {
    final mix = SectionDifficultyMix.standard;
    for (var section = 1; section <= 100; section++) {
      final tiers = mix.tiersForSection(section);
      expect(tiers.where((tier) => tier == GameTier.easy).length, 45);
      expect(tiers.where((tier) => tier == GameTier.medium).length, 40);
      expect(tiers.where((tier) => tier == GameTier.hard).length, 15);
      expect(mix.fits(tiers, section: section), isTrue);
      expect(tiers.first, GameTier.easy);
      for (var i = 1; i < tiers.length; i++) {
        expect(
          tiers[i] == GameTier.hard && tiers[i - 1] == GameTier.hard,
          isFalse,
          reason: 'section $section index $i',
        );
      }
      var run = 0;
      for (final tier in tiers) {
        run = tier == GameTier.easy ? 0 : run + 1;
        expect(run, lessThanOrEqualTo(3));
      }
    }
  });

  test('levels 1 to 10 are easy and 11 to 30 never hard', () {
    final mix = SectionDifficultyMix.standard;
    for (var level = 1; level <= 10; level++) {
      expect(mix.tierFor(level), GameTier.easy, reason: '$level');
    }
    for (var level = 11; level <= 30; level++) {
      expect(mix.tierFor(level), isNot(GameTier.hard), reason: '$level');
    }
  });

  test('every level fits its tier values', () {
    for (final level in levels) {
      final number = int.parse(level.id);
      final tier = tierFromName(level.tierName)!;
      final spec = TierSpec.forLevel(tier, number);
      expect(level.rows, inInclusiveRange(spec.minRows, spec.maxRows), reason: level.id);
      expect(level.cols, inInclusiveRange(spec.minCols, spec.maxCols), reason: level.id);
      expect(level.parMoves, inInclusiveRange(spec.minPar, spec.maxPar), reason: level.id);
      final trayValues = {
        for (final stack in level.tray)
          if (!stack.isDecoy) stack.value.value,
      };
      expect(trayValues.length, inInclusiveRange(2, 4), reason: level.id);
      expect(trayValues.every((value) => value <= spec.maxFace), isTrue, reason: level.id);
      expect(level.tray.length, lessThanOrEqualTo(4), reason: level.id);
      final distinctTray = {for (final stack in level.tray) stack.value.value};
      expect(distinctTray.length, lessThanOrEqualTo(4), reason: level.id);
    }
  });

  test('the move limit follows the tier and levels 1 to 10 are unlimited', () {
    for (final level in levels) {
      final number = int.parse(level.id);
      if (number <= 10) {
        expect(level.moveLimit, isNull, reason: level.id);
        continue;
      }
      final tier = tierFromName(level.tierName)!;
      final spec = TierSpec.forLevel(tier, number);
      expect(level.moveLimit, spec.moveLimitFor(level.parMoves, number), reason: level.id);
      expect(level.moveLimit, greaterThan(level.parMoves));
    }
  });

  test('locked dice stay at three or fewer and only on easy levels', () {
    var lockedLevels = 0;
    var easyLevels = 0;
    for (final level in levels) {
      expect(level.lockedDice.length, lessThanOrEqualTo(3), reason: level.id);
      if (level.tierName == 'easy') easyLevels++;
      if (level.lockedDice.isNotEmpty) {
        lockedLevels++;
        expect(level.tierName, 'easy', reason: level.id);
        for (final entry in level.lockedDice.entries) {
          expect(entry.value.isLocked, isTrue);
          expect(level.isHole(entry.key), isFalse);
        }
      }
    }
    // About 30% of easy levels, so about 14% of all levels.
    expect(lockedLevels / easyLevels, inInclusiveRange(0.20, 0.45));
    expect(lockedLevels / levels.length, inInclusiveRange(0.08, 0.22));
  });

  test('decoys start at level 11 and their faces can never solve a level', () {
    for (final level in levels) {
      final number = int.parse(level.id);
      final decoy = _decoyValue(level);
      if (number < 11) {
        expect(decoy, isNull, reason: level.id);
        continue;
      }
      if (decoy == null) continue;
      expect(level.solution.values.contains(decoy), isFalse, reason: level.id);
      expect(_decoyIsUnusable(level), isTrue, reason: level.id);
    }
    expect(_decoyValue(_levelsOf(1)[10]), isNotNull);
    expect(_decoyValue(_levelsOf(1)[11]), isNotNull);
  }, timeout: const Timeout(Duration(minutes: 6)));

  test('hidden clues start at level 16 and never exceed one', () {
    for (final level in levels) {
      final number = int.parse(level.id);
      final hidden = level.clues.where((clue) => clue.isHidden).length;
      expect(hidden, lessThanOrEqualTo(1), reason: level.id);
      if (number < 16) {
        expect(hidden, 0, reason: level.id);
      }
    }
  });

  test('no level fills more than 60% of its playable cells', () {
    for (final level in levels) {
      final filled = level.solution.length + level.lockedDice.length;
      expect(
        filled / level.playablePositions.length,
        lessThanOrEqualTo(0.6 + 1e-9),
        reason: level.id,
      );
      expect(level.parMoves, level.solution.length, reason: level.id);
      for (final position in level.playablePositions) {
        expect(level.hasClueOnLine(position), isTrue, reason: level.id);
      }
      for (final clue in level.clues) {
        expect(clue.target, lessThanOrEqualTo(LevelDefinition.maxTarget));
      }
    }
  });

  test('a tray stack never holds fewer dice than the solution needs', () {
    for (final level in levels) {
      final needed = <int, int>{};
      for (final value in level.solution.values) {
        needed.update(value, (count) => count + 1, ifAbsent: () => 1);
      }
      for (final entry in needed.entries) {
        final stack = level.stackFor(DieValue(entry.key));
        expect(stack, isNotNull, reason: level.id);
        expect(stack!.count, greaterThanOrEqualTo(entry.value), reason: level.id);
      }
    }
  });

  test('every section uses every face 1 to 6 in several levels', () {
    for (var section = 1; section <= 100; section++) {
      final usage = <int, int>{};
      for (final level in _levelsOf(section)) {
        for (final value in level.solution.values.toSet()) {
          usage.update(value, (count) => count + 1, ifAbsent: () => 1);
        }
      }
      for (var value = 1; value <= 6; value++) {
        expect(
          usage[value] ?? 0,
          greaterThanOrEqualTo(3),
          reason: 'section $section, face $value',
        );
      }
    }
  });

  test('regenerating sections 1 to 3 gives the committed bytes', () {
    for (var section = 1; section <= 3; section++) {
      final first = (section - 1) * 100 + 1;
      final encoded = <Map<String, Object?>>[];
      for (var number = first; number < first + 100; number++) {
        final report = generator.generateWithReport(number);
        encoded.add(
          report.level.toJson()
            ..['id'] = number
            ..['tier'] = report.tier.name
            ..['difficulty'] = report.difficulty,
        );
      }
      final json = jsonEncode({
        'schemaVersion': LevelDefinition.schemaVersion,
        'section': section,
        'firstLevel': first,
        'lastLevel': first + 99,
        'levels': encoded,
      });
      expect(json, _readSection(section), reason: 'section $section');
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('every section file stays under 110 KB', () {
    for (var section = 1; section <= 100; section++) {
      final bytes = File(_path(section)).lengthSync();
      expect(
        bytes,
        lessThan(110 * 1024),
        reason: 'section $section is ${bytes ~/ 1024} KB',
      );
    }
  });

  test('a section parses in well under 40 ms', () {
    final sources = [for (var s = 1; s <= 12; s++) _readSection(s)];
    for (final source in sources) {
      for (final map in parseSection(source)) {
        LevelDefinition.fromJson(map);
      }
    }
    var best = 1 << 30;
    for (var pass = 0; pass < 3; pass++) {
      final watch = Stopwatch()..start();
      for (final source in sources) {
        for (final map in parseSection(source)) {
          LevelDefinition.fromJson(map);
        }
      }
      watch.stop();
      if (watch.elapsedMicroseconds < best) best = watch.elapsedMicroseconds;
    }
    final average = best / sources.length / 1000;
    // ignore: avoid_print
    print('section load average: ${average.toStringAsFixed(2)} ms');
    expect(average, lessThan(40));
  });

  test('the repository ends at level 10000 with a typed result', () {
    final repository = AssetLevelRepository(bundle: _EmptyBundle());
    expect(repository.levelCount, 10000);
    final result = repository.lookup(10001);
    expect(result, isA<LevelsExhausted>());
    expect((result as LevelsExhausted).requested, 10001);
    expect(() => repository.levelFor(10001), returnsNormally);
    expect(repository.levelFor(10001).id, isNot('10001'));
  });

  test('a generator level never exceeds the tier node cap', () {
    for (final number in [1, 7, 11, 12, 20, 31, 60, 99, 101, 250, 5000, 10000]) {
      final report = generator.generateWithReport(number);
      final spec = TierSpec.forLevel(report.tier, number);
      expect(report.solverNodes, lessThanOrEqualTo(spec.nodeCap));
      expect(LevelGenerator.hasObviousStep(report.level), isTrue);
    }
  });
}

/// A bundle that holds no section file, for the end-of-game test.
class _EmptyBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      throw Exception('Missing asset $key');

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      throw Exception('Missing asset $key');
}
