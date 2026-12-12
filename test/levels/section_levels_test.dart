import 'dart:convert';
import 'dart:io';

import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/levels/data/asset_level_repository.dart';
import 'package:disedoku/features/levels/domain/difficulty_curve.dart';
import 'package:disedoku/features/levels/domain/generator/level_generator.dart';
import 'package:disedoku/features/levels/domain/solver/difficulty_scorer.dart';
import 'package:disedoku/features/levels/domain/solver/level_solver.dart';
import 'package:flutter_test/flutter_test.dart';

/// The committed section files, checked level by level.
const solver = LevelSolver();
const engine = GameEngine();
const generator = LevelGenerator();

String pathOf(int section) =>
    'assets/levels/section_${section.toString().padLeft(3, '0')}.json';

List<Map<String, Object?>> readSection(int section) =>
    parseSection(File(pathOf(section)).readAsStringSync());

void main() {
  final sections = <int, List<LevelDefinition>>{
    for (var s = 1; s <= 10; s++)
      s: [for (final map in readSection(s)) LevelDefinition.fromJson(map)],
  };
  final everyLevel = [
    for (final levels in sections.values) ...levels,
  ];

  group('the committed sections', () {
    for (var section = 1; section <= 10; section++) {
      test('section $section holds 100 numbered levels', () {
        final levels = sections[section]!;
        expect(levels, hasLength(100));
        final first = (section - 1) * 100 + 1;
        for (var i = 0; i < levels.length; i++) {
          expect(levels[i].id, '${first + i}');
        }
      });
    }

    test('no section is bigger than 150 KB', () {
      for (var section = 1; section <= 10; section++) {
        final size = File(pathOf(section)).lengthSync();
        expect(size, lessThan(150 * 1024), reason: 'section $section');
      }
    });

    test('the section number matches the levels inside it', () {
      for (final entry in sections.entries) {
        final first = (entry.key - 1) * 100 + 1;
        expect(int.parse(entry.value.first.id), first);
        expect(int.parse(entry.value.last.id), first + 99);
      }
    });
  });

  group('the levels', () {
    test('every level validates', () {
      for (final level in everyLevel) {
        expect(level.validate, returnsNormally, reason: level.id);
      }
    });

    test('par equals the stored solution size', () {
      for (final level in everyLevel) {
        expect(level.solution.length, level.parMoves, reason: level.id);
        expect(level.parMoves, greaterThanOrEqualTo(1));
      }
    });

    test('every level is solvable and the search stays small', () {
      for (final level in everyLevel) {
        final result = solver.solve(level);
        expect(result.hasSolution, isTrue, reason: level.id);
        expect(
          DifficultyScorer.isEasySearch(result.nodes, int.parse(level.id)),
          isTrue,
          reason: '${level.id} needed ${result.nodes} nodes',
        );
      }
    });

    test('the stored solution wins through the engine', () {
      for (final level in everyLevel) {
        var state = engine.newGame(level);
        final positions = level.solution.keys.toList()..sort();
        for (final position in positions) {
          final (next, _) = engine.placeFromTray(
            state,
            DieValue(level.solution[position]!),
            position,
          );
          state = next;
        }
        expect(state.isWon, isTrue, reason: level.id);
        expect(
          LevelScore.stars(movesUsed: state.movesUsed, parMoves: level.parMoves),
          3,
          reason: level.id,
        );
      }
    });

    test('unlimited moves to level 12, a budget after', () {
      for (final level in everyLevel) {
        final number = int.parse(level.id);
        if (number <= 12) {
          expect(level.moveLimit, isNull, reason: level.id);
        } else {
          expect(level.moveLimit, isNotNull, reason: level.id);
          expect(level.moveLimit!, greaterThan(level.parMoves));
        }
      }
    });

    test('the tray is a two to four value palette with no decoy', () {
      for (final level in everyLevel) {
        expect(level.trayValues.length, inInclusiveRange(2, 4), reason: level.id);
        expect(level.tray.where((stack) => stack.isDecoy), isEmpty);
        expect(level.tray.every((stack) => stack.hasLeft), isTrue);
      }
    });

    test('empty cells are common', () {
      for (final level in everyLevel) {
        final empty = level.emptyPositions.length - level.parMoves;
        expect(empty, greaterThan(0), reason: level.id);
        final filled = level.parMoves + level.lockedDice.length;
        expect(
          filled / level.playablePositions.length,
          lessThanOrEqualTo(0.70),
          reason: level.id,
        );
      }
    });

    test('every clue is reachable and covered', () {
      for (final level in everyLevel) {
        for (final clue in level.clues) {
          expect(clue.target, inInclusiveRange(1, 18), reason: level.id);
        }
        for (final position in level.playablePositions) {
          expect(level.hasClueOnLine(position), isTrue, reason: level.id);
        }
      }
    });

    test('the board matches the curve for its number', () {
      for (final level in everyLevel) {
        final params = DifficultyCurve.paramsFor(int.parse(level.id));
        expect(level.parMoves, params.par, reason: level.id);
        expect(level.lockedDice.length, params.locked, reason: level.id);
        expect(level.moveLimit, params.moveLimit, reason: level.id);
      }
    });

    test('a peak is tagged and scores above the four before it', () {
      final scores = <int, int>{
        for (final level in everyLevel)
          int.parse(level.id): DifficultyScorer.score(
            level: level,
            solverNodes: solver.solve(level).nodes,
            solutionCount: 1,
          ),
      };
      for (var n = 5; n <= 995; n += 5) {
        expect(everyLevel.firstWhere((l) => l.id == '$n').tags,
            contains('peak'), reason: 'level $n');
        for (var before = n - 4; before < n; before++) {
          expect(scores[n]!, greaterThan(scores[before]!), reason: 'level $n');
        }
      }
    }, timeout: const Timeout(Duration(minutes: 2)));

    test('hidden clues only appear from level 31', () {
      for (final level in everyLevel) {
        final number = int.parse(level.id);
        final hidden = level.clues.where((clue) => clue.isHidden).length;
        if (number < 31) {
          expect(hidden, 0, reason: level.id);
        } else {
          expect(hidden, lessThanOrEqualTo(1), reason: level.id);
        }
      }
    });

    test('the last level of section 10 is playable too', () {
      final last = everyLevel.last;
      expect(last.id, '1000');
      expect(last.validate, returnsNormally);
      expect(solver.solve(last).hasSolution, isTrue);
    });
  });

  test('regenerating section 1 matches the committed bytes', () {
    final encoded = File(pathOf(1)).readAsStringSync();
    const perSection = 100;
    final rebuilt = StringBuffer('{"schemaVersion":2,"section":1,'
        '"firstLevel":1,"lastLevel":100,"levels":[');
    for (var number = 1; number <= perSection; number++) {
      final report = generator.generateWithReport(number);
      if (number > 1) rebuilt.write(',');
      rebuilt.write(
        jsonEncode(
          report.level.toJson()
            ..['id'] = number
            ..['difficulty'] = report.difficulty,
        ),
      );
    }
    rebuilt.write(']}');
    expect(rebuilt.toString(), encoded);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('the section path is the one the repository reads', () {
    final repository = AssetLevelRepository();
    for (var section = 1; section <= 10; section++) {
      expect(repository.pathOf(section), pathOf(section));
      expect(File(pathOf(section)).existsSync(), isTrue);
    }
  });
}
