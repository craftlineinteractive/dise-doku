import '../../../../l10n/app_localizations.dart';

/// The translated name of a section feature, from its ARB key.
String featureLabel(AppLocalizations l10n, String nameKey) => switch (nameKey) {
  'featureLimitedMoves' => l10n.featureLimitedMoves,
  'featureDecoys' => l10n.featureDecoys,
  'featureChest' => l10n.featureChest,
  'featureClearDecoys' => l10n.featureClearDecoys,
  'featureReveal' => l10n.featureReveal,
  _ => nameKey,
};
