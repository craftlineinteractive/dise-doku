/// The single product table. Product IDs, reward amounts and l10n keys live
/// here and nowhere else. Prices never live in the app: the store supplies them.
library;

enum ProductKind { consumable, nonConsumable }

enum ShopTab { coins, boosters, special }

extension ShopTabProducts on ShopTab {
  bool contains(ProductSpec spec) => spec.shopTab == this;
}

sealed class RewardSpec {
  const RewardSpec();
}

final class RemoveAdsReward extends RewardSpec {
  const RemoveAdsReward();
}

final class CoinsReward extends RewardSpec {
  const CoinsReward(this.amount);
  final int amount;
}

final class BoosterBundleReward extends RewardSpec {
  const BoosterBundleReward({
    required this.undo,
    required this.clearDecoys,
    required this.reveal,
  });
  final int undo;
  final int clearDecoys;
  final int reveal;
}

final class UnlimitedHeartsReward extends RewardSpec {
  const UnlimitedHeartsReward(this.duration);
  final Duration duration;
}

class ProductSpec {
  const ProductSpec({
    required this.id,
    required this.kind,
    required this.shopTab,
    required this.rewardSpec,
    required this.titleKey,
    required this.subtitleKey,
    this.badgeKey,
  });

  final String id;
  final ProductKind kind;
  final ShopTab shopTab;
  final RewardSpec rewardSpec;
  final String titleKey;
  final String subtitleKey;
  final String? badgeKey;
}

const List<ProductSpec> kProductCatalog = [
  ProductSpec(
    id: 'remove_ads',
    kind: ProductKind.nonConsumable,
    shopTab: ShopTab.special,
    rewardSpec: RemoveAdsReward(),
    titleKey: 'shopNoAdsTitle',
    subtitleKey: 'shopNoAdsSub',
  ),
  ProductSpec(
    id: 'coins_500',
    kind: ProductKind.consumable,
    shopTab: ShopTab.coins,
    rewardSpec: CoinsReward(500),
    titleKey: 'shopCoins500Title',
    subtitleKey: 'shopCoins500Sub',
  ),
  ProductSpec(
    id: 'coins_1500',
    kind: ProductKind.consumable,
    shopTab: ShopTab.coins,
    rewardSpec: CoinsReward(1500),
    titleKey: 'shopCoins1500Title',
    subtitleKey: 'shopCoins1500PackSub',
    badgeKey: 'shopBadgeBest',
  ),
  ProductSpec(
    id: 'coins_4000',
    kind: ProductKind.consumable,
    shopTab: ShopTab.coins,
    rewardSpec: CoinsReward(4000),
    titleKey: 'shopCoins4000Title',
    subtitleKey: 'shopCoins4000PackSub',
  ),
  ProductSpec(
    id: 'booster_bundle',
    kind: ProductKind.consumable,
    shopTab: ShopTab.boosters,
    rewardSpec: BoosterBundleReward(undo: 3, clearDecoys: 2, reveal: 2),
    titleKey: 'shopBoosterBundleTitle',
    subtitleKey: 'shopBoosterBundleSub',
  ),
  ProductSpec(
    id: 'unlimited_hearts_24h',
    kind: ProductKind.consumable,
    shopTab: ShopTab.special,
    rewardSpec: UnlimitedHeartsReward(Duration(hours: 24)),
    titleKey: 'shopHeartsTitle',
    subtitleKey: 'shopHearts24hSub',
  ),
];

const Set<String> kProductIds = {
  'remove_ads',
  'coins_500',
  'coins_1500',
  'coins_4000',
  'booster_bundle',
  'unlimited_hearts_24h',
};

ProductSpec? productSpecById(String id) {
  for (final spec in kProductCatalog) {
    if (spec.id == id) return spec;
  }
  return null;
}
