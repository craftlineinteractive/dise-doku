import 'package:flutter/widgets.dart';

import '../../../../core/purchases/product_catalog.dart';
import '../../../../core/purchases/purchase_models.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/panels/game_panel.dart';
import '../shop_copy.dart';
import 'product_art.dart';

enum ProductCardState { ready, buying, pending, owned, unavailable }

/// One product row: art, title, subtitle, reward summary, optional corner
/// badge and the store price button. The price always comes from the store.
class ShopItemCard extends StatelessWidget {
  const ShopItemCard({
    super.key,
    required this.spec,
    required this.product,
    required this.cardState,
    required this.onBuy,
  });

  final ProductSpec spec;
  final StoreProduct? product;
  final ProductCardState cardState;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = shopSpecTitle(l10n, spec);
    final subtitle = shopSpecSubtitle(l10n, spec);
    final badge = shopSpecBadge(l10n, spec);
    final reward = shopSpecReward(l10n, spec);
    final price = product?.priceLabel ?? '';
    final dimmed =
        cardState == ProductCardState.unavailable ||
        cardState == ProductCardState.owned;

    final (label, enabled, loading) = switch (cardState) {
      ProductCardState.ready => (price, true, false),
      ProductCardState.buying => (price, false, true),
      ProductCardState.pending => (l10n.shopWaitingForPayment, false, false),
      ProductCardState.owned => (l10n.shopOwned, false, false),
      ProductCardState.unavailable => (l10n.shopNotAvailable, false, false),
    };

    return Opacity(
      opacity: dimmed ? 0.55 : 1,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GamePanel(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                ProductArt(spec: spec),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.sectionTitle.copyWith(
                          fontSize: 17,
                          color: AppColors.navy,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.navy.withValues(alpha: 0.65),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        reward,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.green,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      GameButton(
                        label: label,
                        size: GameButtonSize.small,
                        variant: spec.shopTab == ShopTab.coins
                            ? GameButtonVariant.secondary
                            : GameButtonVariant.primary,
                        expand: true,
                        isLoading: loading,
                        isDisabled: !enabled,
                        semanticLabel: enabled ? '$title, $label' : label,
                        onPressed: enabled ? onBuy : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (badge != null)
            Positioned(top: -8, right: 12, child: _Badge(text: badge)),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: const BoxDecoration(
        color: AppColors.gold,
        borderRadius: AppRadii.pillAll,
      ),
      child: Text(
        text,
        style: AppTextStyles.caption.copyWith(
          color: AppColors.navy,
          fontSize: 11,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
