import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/routing/app_navigation.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/controls/game_tab_bar.dart';
import '../../../../shared_widgets/feedback/game_toast.dart';
import '../../../../shared_widgets/indicators/coin_indicator.dart';
import '../../../../shared_widgets/layout/game_scaffold.dart';
import '../../../../shared_widgets/layout/page_header.dart';
import '../../../../shared_widgets/motion/staggered_entrance.dart';
import '../../../profile/application/profile_controller.dart';
import '../../../settings/application/settings_controller.dart';
import '../../data/mock/shop_catalog_mock.dart';
import '../shop_copy.dart';
import '../widgets/shop_item_card.dart';

/// Shop: coin wallet, three tabs of product cards and a restore button.
class ShopPage extends ConsumerStatefulWidget {
  const ShopPage({super.key});

  @override
  ConsumerState<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends ConsumerState<ShopPage> {
  ShopTab _tab = ShopTab.coins;

  @override
  Widget build(BuildContext context) {
    final player = ref.watch(profileProvider);
    final catalog = ref.watch(shopMockCatalogProvider);
    final animate = !ref.watch(
      settingsProvider.select((s) => s.reduceMotion),
    );
    final items = catalog.where((item) => _tab.contains(item.kind)).toList();
    final l10n = context.l10n;

    return GameScaffold(
      topBar: PageHeader(
        title: l10n.shopTitle,
        onBack: () => context.backOrHome(),
        trailing: [
          CoinIndicator(
            value: player.coins,
            iconSize: 16,
            onPlus: () =>
                showGameToast(context, l10n.toastPurchaseNotConnected),
          ),
        ],
      ),
      body: Column(
        children: [
          GameTabBar(
            labels: [for (final tab in ShopTab.values) shopTabLabel(l10n, tab)],
            selectedIndex: _tab.index,
            onSelected: (index) =>
                setState(() => _tab = ShopTab.values[index]),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(
                top: AppSpacing.sm,
                bottom: AppSpacing.lg,
              ),
              itemCount: items.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) => StaggeredEntrance(
                index: index,
                animate: animate,
                child: ShopItemCard(
                  item: items[index],
                  onBuy: () =>
                      showGameToast(context, l10n.toastPurchaseNotConnected),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: GameButton(
              label: l10n.shopRestore,
              variant: GameButtonVariant.ghost,
              size: GameButtonSize.small,
              expand: true,
              onPressed: () =>
                  showGameToast(context, l10n.toastStoreNotConnected),
            ),
          ),
        ],
      ),
    );
  }
}
