import '../../../core/purchases/product_catalog.dart';
import '../../../l10n/app_localizations.dart';

/// Translated tab name.
String shopTabLabel(AppLocalizations l10n, ShopTab tab) => switch (tab) {
  ShopTab.coins => l10n.shopTabCoins,
  ShopTab.boosters => l10n.shopTabBoosters,
  ShopTab.special => l10n.shopTabSpecial,
};

/// Translated product title from its catalog key.
String shopSpecTitle(AppLocalizations l10n, ProductSpec spec) =>
    switch (spec.titleKey) {
      'shopCoins500Title' => l10n.shopCoins500Title,
      'shopCoins1500Title' => l10n.shopCoins1500Title,
      'shopCoins4000Title' => l10n.shopCoins4000Title,
      'shopBoosterBundleTitle' => l10n.shopBoosterBundleTitle,
      'shopNoAdsTitle' => l10n.shopNoAdsTitle,
      'shopHeartsTitle' => l10n.shopHeartsTitle,
      _ => spec.titleKey,
    };

/// Translated product subtitle from its catalog key.
String shopSpecSubtitle(AppLocalizations l10n, ProductSpec spec) =>
    switch (spec.subtitleKey) {
      'shopCoins500Sub' => l10n.shopCoins500Sub,
      'shopCoins1500PackSub' => l10n.shopCoins1500PackSub,
      'shopCoins4000PackSub' => l10n.shopCoins4000PackSub,
      'shopBoosterBundleSub' => l10n.shopBoosterBundleSub,
      'shopNoAdsSub' => l10n.shopNoAdsSub,
      'shopHearts24hSub' => l10n.shopHearts24hSub,
      _ => spec.subtitleKey,
    };

/// Translated corner badge, or null when the product has none.
String? shopSpecBadge(AppLocalizations l10n, ProductSpec spec) {
  if (spec.badgeKey == 'shopBadgeBest') return l10n.shopBadgeBest;
  return null;
}

/// Reward summary built from the catalog numbers (Western digits).
String shopSpecReward(AppLocalizations l10n, ProductSpec spec) =>
    switch (spec.rewardSpec) {
      CoinsReward(:final amount) => l10n.shopRewardCoins(amount.toString()),
      BoosterBundleReward(:final undo, :final clearDecoys, :final reveal) =>
        l10n.shopRewardBoosters(
          undo.toString(),
          clearDecoys.toString(),
          reveal.toString(),
        ),
      RemoveAdsReward() => l10n.shopRewardNoAds,
      UnlimitedHeartsReward(:final duration) =>
        l10n.shopRewardHearts(duration.inHours.toString()),
    };
