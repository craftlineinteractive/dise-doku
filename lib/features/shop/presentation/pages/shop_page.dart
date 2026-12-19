import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/purchases/product_catalog.dart';
import '../../../../core/purchases/purchase_providers.dart';
import '../../../../core/routing/app_navigation.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/back_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/controls/game_tab_bar.dart';
import '../../../../shared_widgets/feedback/game_toast.dart';
import '../../../../shared_widgets/indicators/coin_indicator.dart';
import '../../../../shared_widgets/indicators/game_loader.dart';
import '../../../../shared_widgets/layout/game_scaffold.dart';
import '../../../../shared_widgets/layout/page_header.dart';
import '../../../../shared_widgets/motion/staggered_entrance.dart';
import '../../../../shared_widgets/panels/game_panel.dart';
import '../../../../shared_widgets/purchases/restore_feedback.dart';
import '../../../profile/application/profile_controller.dart';
import '../../../settings/application/settings_controller.dart';
import '../../application/shop_controller.dart';
import '../shop_copy.dart';
import '../widgets/shop_item_card.dart';

/// Shop: coin wallet, three tabs of real store products and a restore button.
class ShopPage extends ConsumerStatefulWidget {
  const ShopPage({super.key, this.initialTab, this.focusProductId});

  final ShopTab? initialTab;
  final String? focusProductId;

  @override
  ConsumerState<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends ConsumerState<ShopPage> {
  late ShopTab _tab;
  final ScrollController _scroll = ScrollController();
  final GlobalKey _focusKey = GlobalKey(debugLabel: 'shop-focus-product');
  bool _focusHandled = false;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab ?? ShopTab.coins;
    final focusId = widget.focusProductId;
    if (focusId != null) {
      final spec = productSpecById(focusId);
      if (spec != null) _tab = spec.shopTab;
    }
  }

  @override
  void didUpdateWidget(covariant ShopPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTab != oldWidget.initialTab) {
      _tab = widget.initialTab ?? ShopTab.coins;
    }
    if (widget.focusProductId != oldWidget.focusProductId) {
      _focusHandled = false;
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scheduleFocus() {
    if (_focusHandled || widget.focusProductId == null) return;
    _focusHandled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final focusContext = _focusKey.currentContext;
      if (!mounted || focusContext == null) return;
      Scrollable.ensureVisible(
        focusContext,
        alignment: 0.1,
        duration: const Duration(milliseconds: 250),
      );
    });
  }

  Future<void> _restore() async {
    final controller = ref.read(shopControllerProvider.notifier);
    final result = await controller.restore();
    if (!mounted) return;
    final count = ref.read(purchaseServiceProvider).lastRestoreCount;
    await showRestoreResultToast(context, result, count: count);
  }

  ProductCardState _cardState(
    ProductSpec spec,
    ShopState shop,
    Set<String> owned,
  ) {
    if (spec.kind == ProductKind.nonConsumable && owned.contains(spec.id)) {
      return ProductCardState.owned;
    }
    if (shop.notFoundIds.contains(spec.id) ||
        !shop.products.containsKey(spec.id)) {
      return ProductCardState.unavailable;
    }
    if (shop.pendingProductIds.contains(spec.id)) {
      return ProductCardState.pending;
    }
    if (shop.buyingProductId == spec.id) return ProductCardState.buying;
    return ProductCardState.ready;
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final owned = ref.watch(ownedEntitlementsProvider);
    final shop = ref.watch(shopControllerProvider);
    final animate = !ref.watch(settingsProvider.select((s) => s.reduceMotion));
    final l10n = context.l10n;
    final specs = [
      for (final spec in kProductCatalog)
        if (spec.shopTab == _tab) spec,
    ];

    if (shop.status == ShopStatus.ready) _scheduleFocus();

    final Widget body;
    switch (shop.status) {
      case ShopStatus.loading:
        body = Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GameLoader(size: 36, color: AppColors.navy),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.shopLoading,
                style: AppTextStyles.body.copyWith(color: AppColors.navy),
              ),
            ],
          ),
        );
      case ShopStatus.storeUnavailable:
      case ShopStatus.error:
        body = Center(
          child: GamePanel(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.shopStoreUnavailable,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.sectionTitle.copyWith(
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.shopStoreUnavailableBody,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.navy.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                GameButton(
                  label: l10n.commonRetry,
                  size: GameButtonSize.small,
                  onPressed: () =>
                      ref.read(shopControllerProvider.notifier).retryStore(),
                ),
              ],
            ),
          ),
        );
      case ShopStatus.ready:
        body = ListView.separated(
          controller: _scroll,
          padding: const EdgeInsets.only(
            top: AppSpacing.sm,
            bottom: AppSpacing.lg,
          ),
          itemCount: specs.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            final spec = specs[index];
            final isFocus = spec.id == widget.focusProductId;
            return StaggeredEntrance(
              index: index,
              animate: animate,
              child: KeyedSubtree(
                key: isFocus ? _focusKey : ValueKey('shop-product-${spec.id}'),
                child: ShopItemCard(
                  spec: spec,
                  product: shop.products[spec.id],
                  cardState: _cardState(spec, shop, owned),
                  onBuy: () =>
                      ref.read(shopControllerProvider.notifier).buy(spec),
                ),
              ),
            );
          },
        );
    }

    return BackScope(
      routeKey: AppRoutes.shopPath,
      child: GameScaffold(
        topBar: PageHeader(
          title: l10n.shopTitle,
          onBack: () => context.backOrHome(),
          trailing: [
            CoinIndicator(
              value: profile.coins,
              iconSize: 16,
              onPlus: () =>
                  showGameToast(context, l10n.toastPurchaseNotConnected),
            ),
          ],
        ),
        body: Column(
          children: [
            GameTabBar(
              labels: [
                for (final tab in ShopTab.values) shopTabLabel(l10n, tab),
              ],
              selectedIndex: _tab.index,
              onSelected: (index) =>
                  setState(() => _tab = ShopTab.values[index]),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(child: body),
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: GameButton(
                label: shop.restoring ? l10n.shopRestoring : l10n.shopRestore,
                variant: GameButtonVariant.ghost,
                size: GameButtonSize.small,
                expand: true,
                isLoading: shop.restoring,
                onPressed: shop.restoring ? null : _restore,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
