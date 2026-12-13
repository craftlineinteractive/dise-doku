import '../../../l10n/app_localizations.dart';
import '../../shop/data/mock/shop_catalog_mock.dart';

/// The translated name of a shop tab.
String shopTabLabel(AppLocalizations l10n, ShopTab tab) => switch (tab) {
  ShopTab.coins => l10n.shopTabCoins,
  ShopTab.boosters => l10n.shopTabBoosters,
  ShopTab.special => l10n.shopTabSpecial,
};

/// The translated title of a shop product.
String shopCopyTitle(AppLocalizations l10n, ShopItemCopy copy) =>
    switch (copy) {
      ShopItemCopy.coins500 => l10n.shopCoins500Title,
      ShopItemCopy.coins1500 => l10n.shopCoins1500Title,
      ShopItemCopy.coins4000 => l10n.shopCoins4000Title,
      ShopItemCopy.hints => l10n.shopHintsTitle,
      ShopItemCopy.clearDecoys => l10n.shopClearTitle,
      ShopItemCopy.noAds => l10n.shopNoAdsTitle,
      ShopItemCopy.hearts => l10n.shopHeartsTitle,
    };

/// The translated subtitle of a shop product.
String shopCopySubtitle(AppLocalizations l10n, ShopItemCopy copy) =>
    switch (copy) {
      ShopItemCopy.coins500 => l10n.shopCoins500Sub,
      ShopItemCopy.coins1500 => l10n.shopCoins1500Sub,
      ShopItemCopy.coins4000 => l10n.shopCoins4000Sub,
      ShopItemCopy.hints => l10n.shopHintsSub,
      ShopItemCopy.clearDecoys => l10n.shopClearSub,
      ShopItemCopy.noAds => l10n.shopNoAdsSub,
      ShopItemCopy.hearts => l10n.shopHeartsSub,
    };

/// The translated corner badge of a shop product.
String shopCopyBadge(AppLocalizations l10n, ShopItemCopy copy) =>
    switch (copy) {
      ShopItemCopy.coins1500 ||
      ShopItemCopy.clearDecoys => l10n.shopBadgeBest,
      ShopItemCopy.coins4000 ||
      ShopItemCopy.hearts => l10n.shopBadgeDiscount,
      ShopItemCopy.coins500 ||
      ShopItemCopy.hints ||
      ShopItemCopy.noAds => '',
    };
