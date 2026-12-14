import 'dart:convert';
import 'dart:io';

import 'package:disedoku/features/game/data/level_repository.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/levels/data/asset_level_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Serves section files from memory, so the test needs no asset bundle.
class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.files);

  final Map<String, String> files;
  final List<String> reads = <String>[];

  @override
  Future<ByteData> load(String key) async {
    final text = files[key];
    if (text == null) throw Exception('Missing asset $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(text)));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    reads.add(key);
    final text = files[key];
    if (text == null) throw Exception('Missing asset $key');
    return text;
  }
}

String _section(int section, {int perSection = 4}) {
  final first = (section - 1) * perSection + 1;
  return jsonEncode({
    'schemaVersion': LevelDefinition.schemaVersion,
    'section': section,
    'firstLevel': first,
    'lastLevel': first + perSection - 1,
    'levels': [
      for (var n = first; n < first + perSection; n++)
        {
          'id': n,
          'rows': 1,
          'cols': 3,
          'locked': [
            {'r': 0, 'c': 0, 'v': 1},
          ],
          'clues': [
            {'id': 'r0', 'side': 'left', 'line': 0, 'target': 3},
          ],
          'tray': [
            {'v': 1},
            {'v': 2},
          ],
          'moveLimit': null,
          'par': 1,
          'solution': [
            {'r': 0, 'c': 1, 'v': 2},
          ],
          'difficulty': n,
          'tags': [
            if (n % 5 == 0) 'peak',
          ],
        },
    ],
  });
}

void main() {
  _FakeBundle bundle({int sections = 3}) => _FakeBundle({
    for (var s = 1; s <= sections; s++)
      'assets/levels/section_${s.toString().padLeft(3, '0')}.json': _section(s),
  });

  test('reads a section and serves its levels', () async {
    final repository = AssetLevelRepository(bundle: bundle(), maxSections: 3);
    await repository.preload(1);

    expect(repository.isLoaded(1), isTrue);
    final level = repository.levelFor(2);
    expect(level.id, '2');
    expect(level.difficulty, 2);
    expect(level.validate, returnsNormally);
  });

  test('the path is padded to three digits', () {
    final repository = AssetLevelRepository(bundle: bundle());
    expect(repository.pathOf(1), 'assets/levels/section_001.json');
    expect(repository.pathOf(12), 'assets/levels/section_012.json');
    expect(repository.sectionOf(1), 1);
    expect(repository.sectionOf(100), 1);
    expect(repository.sectionOf(101), 2);
  });

  test('keeps only the newest three sections', () async {
    final repository = AssetLevelRepository(
      bundle: bundle(sections: 5),
      maxSections: 5,
      cacheSections: 3,
    );
    for (var s = 1; s <= 5; s++) {
      await repository.loadSection(s);
    }
    expect(repository.loadedSections, 3);
    expect(repository.isLoaded(1), isFalse);
    expect(repository.isLoaded(5), isTrue);
  });

  test('a level that is not loaded yet falls back for one call', () {
    final repository = AssetLevelRepository(
      bundle: bundle(),
      fallback: const SampleLevelRepository(),
    );
    // Not loaded: the sample board is played, and the section starts loading.
    final first = repository.levelFor(1);
    expect(first.id, isNot('1'));
    expect(repository.errors, isEmpty);
  });

  test('preload reads the section of a level near the end', () async {
    final fake = bundle();
    final repository = AssetLevelRepository(
      bundle: fake,
      levelsPerSection: 4,
      maxSections: 3,
    );
    repository.prewarmFrom(4, count: 3);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(fake.reads, contains('assets/levels/section_002.json'));
    expect(repository.isLoaded(2), isTrue);
    expect(repository.levelFor(5).id, '5');
  });

  test('a missing file is reported and the fallback is played', () async {
    final repository = AssetLevelRepository(
      bundle: _FakeBundle(const {}),
      maxSections: 2,
    );
    await repository.loadSection(1);
    expect(repository.isLoaded(1), isFalse);
    expect(repository.errors[1], isNotNull);
    expect(() => repository.levelFor(1), returnsNormally);
  });

  test('a corrupt file is reported too', () async {
    final repository = AssetLevelRepository(
      bundle: _FakeBundle(const {
        'assets/levels/section_001.json': '{"schemaVersion": 1}',
      }),
      maxSections: 1,
    );
    await repository.loadSection(1);
    expect(repository.isLoaded(1), isFalse);
    expect(repository.errors[1], contains('schema version'));
  });

  test('levelLookup waits for the section and returns the real level', () async {
    final repository = AssetLevelRepository(
      bundle: _FakeBundle({
        for (var s = 1; s <= 100; s++)
          'assets/levels/section_${s.toString().padLeft(3, '0')}.json':
              _section(s, perSection: 100),
      }),
      maxSections: 100,
    );

    for (final level in const [250, 5000, 10000]) {
      final result = await repository.levelLookup(level);
      expect(result, isA<LevelFound>());
      final found = result as LevelFound;
      expect(found.level.id, '$level');
      expect(found.level.validate, returnsNormally);
    }
  });

  test('levelLookup uses the sample only when the section is missing', () async {
    final repository = AssetLevelRepository(
      bundle: _FakeBundle(const {}),
      maxSections: 3,
    );

    final result = await repository.levelLookup(250);
    expect(result, isA<LevelFound>());
    expect((result as LevelFound).level.id, isNot('250'));
    expect(repository.errors[3], isNotNull);
  });

  test('a level past the last section uses the fallback', () {
    final repository = AssetLevelRepository(
      bundle: _FakeBundle(const {}),
      maxSections: 1,
      fallback: const SampleLevelRepository(),
    );
    expect(repository.levelFor(999999), isNotNull);
    expect(repository.levelFor(999999).id, isNot('999999'));
  });

  test('the real section files parse under 40 ms each', () async {
    // Read the committed files from disk, not from the bundle.
    final sections = {
      for (var s = 1; s <= 10; s++)
        'section $s': _read('assets/levels/section_${s.toString().padLeft(3, '0')}.json'),
    };
    // Warm the JIT up first; the timed pass is what the game pays. Take the
    // best of three passes, so a busy test machine does not skew the number.
    for (final source in sections.values) {
      for (final map in parseSection(source)) {
        LevelDefinition.fromJson(map);
      }
    }
    var best = 1 << 30;
    final levels = <LevelDefinition>[];
    for (var pass = 0; pass < 3; pass++) {
      levels.clear();
      final watch = Stopwatch()..start();
      for (final source in sections.values) {
        for (final map in parseSection(source)) {
          levels.add(LevelDefinition.fromJson(map));
        }
      }
      watch.stop();
      if (watch.elapsedMicroseconds < best) best = watch.elapsedMicroseconds;
    }
    expect(levels, hasLength(1000));
    for (final level in levels) {
      expect(level.validate, returnsNormally, reason: level.id);
    }
    final average = best / sections.length / 1000;
    // ignore: avoid_print
    print('section load average: ${average.toStringAsFixed(2)} ms');
    expect(average, lessThan(40));
  }, timeout: const Timeout(Duration(minutes: 2)));
}

String _read(String path) {
  final file = File(path);
  return file.readAsStringSync();
}
