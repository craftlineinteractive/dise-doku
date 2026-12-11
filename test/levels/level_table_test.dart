import 'dart:io';

import 'package:disedoku/features/levels/domain/difficulty_curve.dart';
import 'package:disedoku/features/levels/domain/generator/level_generator.dart';
import 'package:disedoku/features/levels/domain/solver/difficulty_scorer.dart';
import 'package:disedoku/features/levels/domain/solver/level_solver.dart';
import 'package:flutter_test/flutter_test.dart';

/// Writes `docs/level_table.md`, so the curve can be read at a glance.
const generator = LevelGenerator();
const solver = LevelSolver();
const count = 60;

void main() {
  test('the level table matches the generator', () {
    final buffer = StringBuffer()
      ..writeln('# Level table, levels 1 to $count')
      ..writeln()
      ..writeln('Written by `test/levels/level_table_test.dart`. Every row is')
      ..writeln('`LevelGenerator.generate(n)` on this machine. The difficulty')
      ..writeln('score is `DifficultyScorer`, which stays at or below')
      ..writeln('${DifficultyScorer.easyCeiling}.')
      ..writeln()
      ..writeln(
        '| Level | Tier | Grid | Dice | Locked | Hidden | Decoys | Par | Moves | Nodes | Solutions | Score |',
      )
      ..writeln('| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |');

    var highest = 0;
    for (var n = 1; n <= count; n++) {
      final report = generator.generateWithReport(n);
      final level = report.level;
      final params = DifficultyCurve.paramsFor(n);
      final dice = level.playablePositions.length;
      final decoys = level.tray
          .where((stack) => stack.isDecoy)
          .fold(0, (sum, stack) => sum + stack.count);
      final hidden = level.clues.where((clue) => clue.isHidden).length;
      final solved = solver.solve(level, limit: 13);
      final score = DifficultyScorer.score(
        level: level,
        solverNodes: solved.nodes,
        solutionCount: solved.solutionCount,
      );
      if (score > highest) highest = score;

      buffer.writeln(
        '| $n | ${params.tier.name} | ${level.rows}x${level.cols} '
        '| $dice | ${level.lockedDice.length} | $hidden | $decoys '
        '| ${level.parMoves} | ${level.moveLimit} '
        '| ${solved.nodes} | ${solved.solutionCount} | $score |',
      );
    }
    buffer
      ..writeln()
      ..writeln('Highest score in this table: $highest.');

    File('docs/level_table.md').writeAsStringSync(buffer.toString());
    expect(highest, lessThanOrEqualTo(DifficultyScorer.easyCeiling));
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('level 100000 still builds and solves', () {
    final watch = Stopwatch()..start();
    final level = generator.generate(100000);
    final result = solver.solve(level);
    watch.stop();

    expect(level.validate, returnsNormally);
    expect(result.hasSolution, isTrue);
    expect(result.nodes, lessThan(2000));
    expect(watch.elapsedMilliseconds, lessThan(150));
  });
}
