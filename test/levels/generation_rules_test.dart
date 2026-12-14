import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/levels/domain/generator/level_generator.dart';
import 'package:disedoku/features/levels/domain/generator/section_mix.dart';
import 'package:disedoku/features/levels/domain/generator/tier_spec.dart';
import 'package:disedoku/features/levels/domain/section_features.dart';
import 'package:flutter_test/flutter_test.dart';

const generator = LevelGenerator();
const mix = SectionDifficultyMix.standard;

LevelDefinition levelAt(int number) => generator.generate(number);

void main() {
  test('level 1 is easy and small', () {
    final level = levelAt(1);
    expect(level.tierName, 'easy');
    expect(level.rows, lessThanOrEqualTo(3));
    expect(level.cols, lessThanOrEqualTo(4));
    expect(level.parMoves, inInclusiveRange(1, 3));
  });

  test('levels 1 to 10 have no move limit', () {
    for (var number = 1; number <= 10; number++) {
      expect(levelAt(number).moveLimit, isNull, reason: '$number');
    }
  });

  test('the limit arrives at level 11', () {
    final level = levelAt(11);
    expect(level.moveLimit, isNotNull);
    expect(level.moveLimit, greaterThan(level.parMoves));
  });

  test('level 11 and level 12 carry a decoy', () {
    expect(levelAt(11).tray.any((stack) => stack.isDecoy), isTrue);
    expect(levelAt(12).tray.any((stack) => stack.isDecoy), isTrue);
  });

  test('level 10 carries no decoy', () {
    expect(levelAt(10).tray.any((stack) => stack.isDecoy), isFalse);
  });

  test('no hidden clue before level 16', () {
    for (var number = 1; number <= 15; number++) {
      expect(
        levelAt(number).clues.any((clue) => clue.isHidden),
        isFalse,
        reason: '$number',
      );
    }
  });

  test('section 1 holds no hard level before 31', () {
    final tiers = mix.tiersForSection(1);
    for (var i = 0; i < 30; i++) {
      expect(tiers[i], isNot(GameTier.hard), reason: 'index $i');
    }
  });

  test('the first level of every section is easy', () {
    for (final section in [1, 2, 50, 100]) {
      expect(mix.tiersForSection(section).first, GameTier.easy);
      expect(mix.tierFor((section - 1) * 100 + 1), GameTier.easy);
    }
  });

  test('a level never takes more than four distinct tray faces', () {
    for (final number in [11, 12, 50, 150, 1201, 5001, 9999]) {
      final level = levelAt(number);
      final faces = {for (final stack in level.tray) stack.value.value};
      expect(faces.length, lessThanOrEqualTo(4), reason: '$number');
    }
  });

  test('a decoy stack holds one or two dice', () {
    for (final number in [11, 12, 250, 4500]) {
      for (final stack in levelAt(number).tray) {
        if (!stack.isDecoy) continue;
        expect(stack.count, inInclusiveRange(1, 2), reason: '$number');
      }
    }
  });

  test('locked dice only appear on easy levels and never above three', () {
    for (var number = 1; number <= 40; number++) {
      final level = levelAt(number);
      expect(level.lockedDice.length, lessThanOrEqualTo(3), reason: '$number');
      if (level.lockedDice.isNotEmpty) {
        expect(level.tierName, 'easy', reason: '$number');
      }
    }
  });

  test('the game has a level 10000 and it is solvable', () {
    final level = levelAt(10000);
    expect(level.id, isNotEmpty);
    level.validate();
    expect(generator.generateWithReport(10000).tier, isNotNull);
  });

  test('the generator is deterministic', () {
    for (final number in [3, 77, 1000]) {
      final first = generator.generateWithReport(number);
      final second = generator.generateWithReport(number);
      expect(first.solverNodes, second.solverNodes);
      expect(first.level.toJson(), second.level.toJson());
    }
  });

  test('a medium level asks for four to six placements', () {
    final tier = mix.tiersForSection(2).indexOf(GameTier.medium);
    final level = levelAt(100 + tier + 1);
    expect(level.tierName, 'medium');
    expect(level.parMoves, inInclusiveRange(4, 6));
  });

  test('a hard level asks for five to seven placements', () {
    final tier = mix.tiersForSection(2).indexOf(GameTier.hard);
    final level = levelAt(100 + tier + 1);
    expect(level.tierName, 'hard');
    expect(level.parMoves, inInclusiveRange(5, 7));
  });

  test('every clue target stays at or below 18', () {
    for (final number in [1, 9, 11, 40, 90]) {
      for (final clue in levelAt(number).clues) {
        expect(clue.target, lessThanOrEqualTo(LevelDefinition.maxTarget));
      }
    }
  });

  test('the tray always holds at least two real stacks', () {
    for (final number in [1, 2, 5, 33, 61, 200]) {
      final real = levelAt(
        number,
      ).tray.where((stack) => !stack.isDecoy).length;
      expect(real, inInclusiveRange(2, 4), reason: '$number');
    }
  });

  test('a tray stack holds at least the dice its face needs', () {
    for (final number in [1, 8, 12, 60]) {
      final level = levelAt(number);
      final needed = <int, int>{};
      for (final value in level.solution.values) {
        needed.update(value, (count) => count + 1, ifAbsent: () => 1);
      }
      for (final entry in needed.entries) {
        expect(
          level.trayCount(DieValue(entry.key)),
          greaterThanOrEqualTo(entry.value),
        );
      }
    }
  });

  test('the tier spec of a level matches its tier', () {
    final easy = TierSpec.forLevel(GameTier.easy, 5);
    final hard = TierSpec.forLevel(GameTier.hard, 1201);
    expect(easy.maxPar, 3);
    expect(hard.minPar, 5);
    expect(hard.maxFace, 6);
    expect(hard.nodeCap, greaterThan(easy.nodeCap));
  });

  test('the feature list of section 1 is data', () {
    final features = SectionFeatureConfig.featuresForSection(1);
    expect(features.map((feature) => feature.id), [
      'limitedMoves',
      'decoys',
      'chest',
      'clearDecoys',
      'reveal',
    ]);
    expect(
      features.map((feature) => feature.unlockLevel).toList(),
      [11, 11, 11, 12, 16],
    );
    expect(
      features.every((feature) => feature.implemented),
      isTrue,
    );
  });

  test('sections 2 to 100 have no feature entry yet', () {
    for (final section in [2, 50, 100]) {
      expect(SectionFeatureConfig.featuresForSection(section), isEmpty);
    }
  });

  test('shown features follow the unlock level', () {
    expect(SectionFeatureConfig.shownForLevel(10), isEmpty);
    expect(
      SectionFeatureConfig.shownForLevel(11).map((f) => f.id),
      ['limitedMoves', 'decoys', 'chest'],
    );
    expect(
      SectionFeatureConfig.shownForLevel(16).map((f) => f.id),
      ['limitedMoves', 'decoys', 'chest', 'clearDecoys', 'reveal'],
    );
  });

  test('every level has a first move a player can see', () {
    for (final number in [1, 5, 11, 40, 300, 7000]) {
      expect(
        LevelGenerator.hasObviousStep(levelAt(number)),
        isTrue,
        reason: '$number',
      );
    }
  });
}
