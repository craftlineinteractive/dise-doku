import 'dart:convert';
import 'dart:io';

import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/levels/domain/generator/level_generator.dart';

/// Writes the level section files under `assets/levels/`.
///
/// Run it from the project root:
///
/// ```
/// dart run tool/generate_levels.dart --sections 10
/// ```
///
/// The output is deterministic: the same command always writes the same bytes.
void main(List<String> args) {
  var sections = 10;
  var directory = 'assets/levels';
  var perSection = 100;

  for (var i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--sections':
        sections = int.parse(args[++i]);
      case '--out':
        directory = args[++i];
      case '--per-section':
        perSection = int.parse(args[++i]);
      default:
        stderr.writeln('Unknown option ${args[i]}');
        exit(64);
    }
  }

  const generator = LevelGenerator();
  Directory(directory).createSync(recursive: true);
  final watch = Stopwatch()..start();

  for (var section = 1; section <= sections; section++) {
    final first = (section - 1) * perSection + 1;
    final last = section * perSection;
    final levels = <Map<String, Object?>>[];
    for (var number = first; number <= last; number++) {
      try {
        final report = generator.generateWithReport(number);
        levels.add(
          report.level.toJson()
            // The section writes the plain level number, not the internal id.
            ..['id'] = number
            ..['difficulty'] = report.difficulty,
        );
      } on LevelGenerationException {
        stderr.writeln('Level $number could not be generated');
        exit(1);
      }
    }
    final json = jsonEncode({
      'schemaVersion': LevelDefinition.schemaVersion,
      'section': section,
      'firstLevel': first,
      'lastLevel': last,
      'levels': levels,
    });
    final file = File(
      '$directory/section_${section.toString().padLeft(3, '0')}.json',
    );
    file.writeAsStringSync(json);
    stdout.writeln(
      '${file.path}: ${levels.length} levels, ${json.length ~/ 1024} KB',
    );
  }

  watch.stop();
  stdout.writeln(
    '$sections sections in ${watch.elapsedMilliseconds} ms',
  );
}
