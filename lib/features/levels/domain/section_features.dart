/// One feature a section unlocks, with the level that shows it first.
///
/// Only an implemented feature is ever shown. [nameKey] is the localization
/// key of its name; the presentation layer maps it to a translated string.
class SectionFeature {
  const SectionFeature({
    required this.id,
    required this.unlockLevel,
    required this.nameKey,
    this.implemented = true,
  });

  final String id;
  final int unlockLevel;
  final String nameKey;
  final bool implemented;
}

/// The feature list per section, as data.
///
/// Section 1 ships five features. Sections 2 to 100 are empty for now: add a
/// list for a section and the UI shows the features that are implemented and
/// unlocked, with no other change.
///
/// To add a feature:
/// 1. Add a [SectionFeature] to the section's list.
/// 2. Add its name to `app_en.arb` under `nameKey`.
/// 3. If it has a button, gate the button on the same unlock level.
abstract final class SectionFeatureConfig {
  static const List<SectionFeature> section1 = [
    SectionFeature(
      id: 'limitedMoves',
      unlockLevel: 11,
      nameKey: 'featureLimitedMoves',
    ),
    SectionFeature(id: 'decoys', unlockLevel: 11, nameKey: 'featureDecoys'),
    SectionFeature(id: 'chest', unlockLevel: 11, nameKey: 'featureChest'),
    SectionFeature(
      id: 'clearDecoys',
      unlockLevel: 12,
      nameKey: 'featureClearDecoys',
    ),
    SectionFeature(id: 'reveal', unlockLevel: 16, nameKey: 'featureReveal'),
  ];

  static const List<List<SectionFeature>> _sections = [section1];

  /// The features of [section], implemented or not.
  static List<SectionFeature> featuresForSection(int section) {
    if (section < 1 || section > _sections.length) return const [];
    return _sections[section - 1];
  }

  /// The features of the section that holds [levelNumber].
  static List<SectionFeature> featuresForLevel(
    int levelNumber, {
    int levelsPerSection = 100,
  }) {
    if (levelNumber < 1) return const [];
    final section = (levelNumber - 1) ~/ levelsPerSection + 1;
    return featuresForSection(section);
  }

  /// The implemented features of [levelNumber] that are unlocked.
  static List<SectionFeature> shownForLevel(
    int levelNumber, {
    int levelsPerSection = 100,
  }) => [
    for (final feature in featuresForLevel(
      levelNumber,
      levelsPerSection: levelsPerSection,
    ))
      if (feature.implemented && feature.unlockLevel <= levelNumber) feature,
  ];
}
