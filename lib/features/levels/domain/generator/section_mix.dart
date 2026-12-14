import 'xorshift32.dart';

/// The three level tiers of schema 3.
enum GameTier {
  easy,
  medium,
  hard;

  String get label => name;
}

/// How many levels of each tier a section holds, and where they may sit.
///
/// One object drives the whole mix, so the numbers can change in one place.
/// [tiersForSection] is seeded by the section number, so a section always gets
/// the same order.
class SectionDifficultyMix {
  const SectionDifficultyMix({
    this.levelsPerSection = 100,
    this.easy = 45,
    this.medium = 40,
    this.hard = 15,
    this.maxNonEasyRun = 3,
    this.maxAttempts = 400,
  });

  /// The shipped mix: 45 easy, 40 medium and 15 hard levels in every section.
  static const SectionDifficultyMix standard = SectionDifficultyMix();

  final int levelsPerSection;
  final int easy;
  final int medium;
  final int hard;

  /// Never more than this many medium or hard levels in a row.
  final int maxNonEasyRun;

  /// How many seeded orders to try before the fallback order is used.
  final int maxAttempts;

  /// The fixed salt of the mix. Change it and every section order changes.
  static const int salt = 0x5EC7104D;

  /// The tier of one level of the whole game.
  GameTier tierFor(int levelNumber) {
    if (levelNumber < 1) return GameTier.easy;
    final section = (levelNumber - 1) ~/ levelsPerSection + 1;
    final index = (levelNumber - 1) % levelsPerSection;
    return tiersForSection(section)[index];
  }

  /// The seeded tier order of one section.
  List<GameTier> tiersForSection(int section) {
    final rng = XorShift32((salt ^ (section * 0x9E3779B1)) & 0xFFFFFFFF);
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final order = _construct(section, rng);
      if (order != null && fits(order, section: section)) return order;
    }
    return _fallback(section);
  }

  /// Builds one order that fits: the fixed easy prefix, then a greedy, seeded
  /// walk that never leaves a run of more than [maxNonEasyRun] levels and never
  /// puts two hard levels next to each other.
  List<GameTier>? _construct(int section, XorShift32 rng) {
    final order = <GameTier>[];
    final prefix = section == 1 ? 10 : 1;
    for (var i = 0; i < prefix; i++) {
      order.add(GameTier.easy);
    }
    var easyLeft = easy - prefix;
    var mediumLeft = medium;
    var hardLeft = hard;
    var run = 0;

    while (order.length < levelsPerSection) {
      final slotsLeft = levelsPerSection - order.length;
      final nonEasyLeft = mediumLeft + hardLeft;
      final last = order.isEmpty ? null : order.last;

      /// True when the walk can still place every level after this choice.
      bool canFinish(GameTier choice) {
        if (choice == GameTier.easy) {
          final e = easyLeft - 1;
          return nonEasyLeft <= maxNonEasyRun * e && e >= 0;
        }
        final newRun = run + 1;
        return nonEasyLeft - 1 <= (maxNonEasyRun - newRun) + maxNonEasyRun * easyLeft;
      }

      final choices = <GameTier>[];
      if (easyLeft > 0 && canFinish(GameTier.easy)) {
        choices.add(GameTier.easy);
      }
      if (run < maxNonEasyRun &&
          mediumLeft > 0 &&
          canFinish(GameTier.medium)) {
        choices.add(GameTier.medium);
      }
      final hardAllowed = section != 1 || order.length >= 30;
      if (run < maxNonEasyRun &&
          hardLeft > 0 &&
          last != GameTier.hard &&
          hardAllowed &&
          canFinish(GameTier.hard)) {
        choices.add(GameTier.hard);
      }
      if (choices.isEmpty) return null;

      // Fill the last slots exactly: an easy when only easies are left, a hard
      // when only hards are left.
      if (easyLeft == slotsLeft) {
        choices.removeWhere((tier) => tier != GameTier.easy);
        if (choices.isEmpty) return null;
      } else if (hardLeft == slotsLeft) {
        choices.removeWhere((tier) => tier != GameTier.hard);
        if (choices.isEmpty) return null;
      }

      final choice = choices[rng.nextBelow(choices.length)];
      order.add(choice);
      switch (choice) {
        case GameTier.easy:
          easyLeft--;
          run = 0;
        case GameTier.medium:
          mediumLeft--;
          run++;
        case GameTier.hard:
          hardLeft--;
          run++;
      }
    }
    return order;
  }

  /// True when [tiers] obey the counts and the placement rules.
  bool fits(List<GameTier> tiers, {required int section}) {
    if (tiers.length != levelsPerSection) return false;
    var easyCount = 0;
    var mediumCount = 0;
    var hardCount = 0;
    var run = 0;
    for (var i = 0; i < tiers.length; i++) {
      final tier = tiers[i];
      switch (tier) {
        case GameTier.easy:
          easyCount++;
          run = 0;
        case GameTier.medium:
          mediumCount++;
          run++;
        case GameTier.hard:
          hardCount++;
          run++;
      }
      if (run > maxNonEasyRun) return false;
      if (i > 0 && tier == GameTier.hard && tiers[i - 1] == GameTier.hard) {
        return false;
      }
      // The first level of every section is easy.
      if (i == 0 && tier != GameTier.easy) return false;
    }
    if (easyCount != easy || mediumCount != medium || hardCount != hard) {
      return false;
    }
    if (section == 1) {
      // Levels 1 to 10 are easy, levels 11 to 30 never hard.
      for (var i = 0; i < 10; i++) {
        if (tiers[i] != GameTier.easy) return false;
      }
      for (var i = 10; i < 30; i++) {
        if (tiers[i] == GameTier.hard) return false;
      }
    }
    return true;
  }

  /// A simple order that always fits: levels 1 to 10 easy, then blocks of
  /// three easy, three medium and one hard, with the rest easy.
  List<GameTier> _fallback(int section) {
    final tiers = List<GameTier>.filled(levelsPerSection, GameTier.easy);
    var mediumLeft = medium;
    var hardLeft = hard;
    var index = section == 1 ? 10 : 1;
    while ((mediumLeft > 0 || hardLeft > 0) && index < levelsPerSection) {
      if (hardLeft > 0 && index % 7 == 6 && (section != 1 || index >= 30)) {
        tiers[index] = GameTier.hard;
        hardLeft--;
        index++;
        continue;
      }
      if (mediumLeft > 0 && index % 3 != 0) {
        tiers[index] = GameTier.medium;
        mediumLeft--;
      }
      index++;
    }
    var i = 0;
    while (mediumLeft > 0) {
      if (tiers[i] == GameTier.easy && (section != 1 || i >= 10)) {
        tiers[i] = GameTier.medium;
        mediumLeft--;
      }
      i++;
    }
    i = section == 1 ? 30 : 1;
    while (hardLeft > 0) {
      if (tiers[i] == GameTier.easy) {
        tiers[i] = GameTier.hard;
        hardLeft--;
      }
      i = (i + 4) % levelsPerSection;
    }
    return tiers;
  }
}

/// The tier a level belongs to, read from its JSON tag.
GameTier? tierFromName(String? name) {
  for (final tier in GameTier.values) {
    if (tier.name == name) return tier;
  }
  return null;
}

/// The mix of one level number, for the level lab and the tests.
GameTier tierOfLevel(int levelNumber) =>
    SectionDifficultyMix.standard.tierFor(levelNumber);


