import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared_widgets/icons/app_icon.dart';

// MOCK - replace in logic phase. No store SDK is connected: prices are text.

enum ShopItemKind { coinPack, boosterBundle, removeAds, unlimitedHearts }

enum ShopTab { coins, boosters, special }

extension ShopTabInfo on ShopTab {
  String get label => switch (this) {
        ShopTab.coins => 'Coins',
        ShopTab.boosters => 'Boosters',
        ShopTab.special => 'Special',
      };

  bool contains(ShopItemKind kind) => switch (this) {
        ShopTab.coins => kind == ShopItemKind.coinPack,
        ShopTab.boosters => kind == ShopItemKind.boosterBundle,
        ShopTab.special =>
          kind == ShopItemKind.removeAds ||
              kind == ShopItemKind.unlimitedHearts,
      };
}

class ShopItemVisual extends Equatable {
  const ShopItemVisual({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.priceLabel,
    required this.icon,
    required this.kind,
    this.badge,
  });

  final String id;
  final String title;
  final String subtitle;
  final String priceLabel;
  final AppIconType icon;
  final ShopItemKind kind;

  /// Corner badge text such as "BEST VALUE" or "-30%".
  final String? badge;

  @override
  List<Object?> get props => [
        id,
        title,
        subtitle,
        priceLabel,
        icon,
        kind,
        badge,
      ];
}

/// MOCK - replace in logic phase.
final Provider<List<ShopItemVisual>> shopMockCatalogProvider =
    Provider<List<ShopItemVisual>>((ref) => const [
          ShopItemVisual(
            id: 'coins_500',
            title: '500 coins',
            subtitle: 'A small pouch',
            priceLabel: r'$1.99',
            icon: AppIconType.coinOrStar,
            kind: ShopItemKind.coinPack,
          ),
          ShopItemVisual(
            id: 'coins_1500',
            title: '1,500 coins',
            subtitle: 'Plus 200 bonus',
            priceLabel: r'$4.99',
            icon: AppIconType.coinOrStar,
            kind: ShopItemKind.coinPack,
            badge: 'BEST VALUE',
          ),
          ShopItemVisual(
            id: 'coins_4000',
            title: '4,000 coins',
            subtitle: 'Plus 800 bonus',
            priceLabel: r'$9.99',
            icon: AppIconType.coinOrStar,
            kind: ShopItemKind.coinPack,
            badge: '-30%',
          ),
          ShopItemVisual(
            id: 'booster_hints',
            title: '5 hints',
            subtitle: 'Reveal a die',
            priceLabel: '250 coins',
            icon: AppIconType.hintBulb,
            kind: ShopItemKind.boosterBundle,
          ),
          ShopItemVisual(
            id: 'booster_clear',
            title: '3 clear decoys',
            subtitle: 'Remove wrong dice',
            priceLabel: '200 coins',
            icon: AppIconType.trash,
            kind: ShopItemKind.boosterBundle,
            badge: 'BEST VALUE',
          ),
          ShopItemVisual(
            id: 'no_ads',
            title: 'Remove ads',
            subtitle: 'Play without breaks',
            priceLabel: r'$2.99',
            icon: AppIconType.noAds,
            kind: ShopItemKind.removeAds,
          ),
          ShopItemVisual(
            id: 'heart_pack',
            title: 'Unlimited hearts',
            subtitle: '7 days of retries',
            priceLabel: r'$3.99',
            icon: AppIconType.heart,
            kind: ShopItemKind.unlimitedHearts,
            badge: '-30%',
          ),
        ]);
