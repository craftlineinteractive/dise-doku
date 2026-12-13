import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared_widgets/icons/app_icon.dart';

// MOCK - replace in logic phase. No store SDK is connected: prices are text.

enum ShopItemKind { coinPack, boosterBundle, removeAds, unlimitedHearts }

enum ShopTab { coins, boosters, special }

/// Which translated title, subtitle and badge a product uses. The text itself
/// lives in the ARB files, never here.
enum ShopItemCopy {
  coins500,
  coins1500,
  coins4000,
  hints,
  clearDecoys,
  noAds,
  hearts,
}

extension ShopTabInfo on ShopTab {
  bool contains(ShopItemKind kind) => switch (this) {
    ShopTab.coins => kind == ShopItemKind.coinPack,
    ShopTab.boosters => kind == ShopItemKind.boosterBundle,
    ShopTab.special =>
      kind == ShopItemKind.removeAds || kind == ShopItemKind.unlimitedHearts,
  };
}

class ShopItemVisual extends Equatable {
  const ShopItemVisual({
    required this.id,
    required this.copy,
    required this.icon,
    required this.kind,
    this.priceLabel,
    this.coinPrice,
    this.badge = false,
  });

  final String id;
  final ShopItemCopy copy;
  final AppIconType icon;
  final ShopItemKind kind;

  /// A real-money price from the store, such as "\$1.99".
  final String? priceLabel;

  /// A price paid in coins, written in the active language.
  final int? coinPrice;

  /// True when the product carries a corner badge.
  final bool badge;

  @override
  List<Object?> get props => [id, copy, icon, kind, priceLabel, coinPrice, badge];
}

/// MOCK - replace in logic phase.
final Provider<List<ShopItemVisual>> shopMockCatalogProvider =
    Provider<List<ShopItemVisual>>(
      (ref) => const [
        ShopItemVisual(
          id: 'coins_500',
          copy: ShopItemCopy.coins500,
          priceLabel: r'$1.99',
          icon: AppIconType.coinOrStar,
          kind: ShopItemKind.coinPack,
        ),
        ShopItemVisual(
          id: 'coins_1500',
          copy: ShopItemCopy.coins1500,
          priceLabel: r'$4.99',
          icon: AppIconType.coinOrStar,
          kind: ShopItemKind.coinPack,
          badge: true,
        ),
        ShopItemVisual(
          id: 'coins_4000',
          copy: ShopItemCopy.coins4000,
          priceLabel: r'$9.99',
          icon: AppIconType.coinOrStar,
          kind: ShopItemKind.coinPack,
          badge: true,
        ),
        ShopItemVisual(
          id: 'booster_hints',
          copy: ShopItemCopy.hints,
          coinPrice: 250,
          icon: AppIconType.hintBulb,
          kind: ShopItemKind.boosterBundle,
        ),
        ShopItemVisual(
          id: 'booster_clear',
          copy: ShopItemCopy.clearDecoys,
          coinPrice: 200,
          icon: AppIconType.trash,
          kind: ShopItemKind.boosterBundle,
          badge: true,
        ),
        ShopItemVisual(
          id: 'no_ads',
          copy: ShopItemCopy.noAds,
          priceLabel: r'$2.99',
          icon: AppIconType.noAds,
          kind: ShopItemKind.removeAds,
        ),
        ShopItemVisual(
          id: 'heart_pack',
          copy: ShopItemCopy.hearts,
          priceLabel: r'$3.99',
          icon: AppIconType.heart,
          kind: ShopItemKind.unlimitedHearts,
          badge: true,
        ),
      ],
    );
