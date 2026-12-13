import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/panels/game_panel.dart';
import '../../data/mock/shop_catalog_mock.dart';
import '../shop_copy.dart';
import 'product_art.dart';

/// One product row: art, title, subtitle, optional flat corner badge and the
/// price button. Reused by every shop tab.
class ShopItemCard extends StatelessWidget {
  const ShopItemCard({super.key, required this.item, required this.onBuy});

  final ShopItemVisual item;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = shopCopyTitle(l10n, item.copy);
    final subtitle = shopCopySubtitle(l10n, item.copy);
    final badge = item.badge ? shopCopyBadge(l10n, item.copy) : null;
    final price = item.priceLabel ?? l10n.shopPriceCoins(item.coinPrice ?? 0);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GamePanel(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              ProductArt(item: item),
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
                    const SizedBox(height: AppSpacing.sm),
                    GameButton(
                      label: price,
                      size: GameButtonSize.small,
                      variant: item.kind == ShopItemKind.coinPack
                          ? GameButtonVariant.secondary
                          : GameButtonVariant.primary,
                      expand: true,
                      semanticLabel: '$title, $price',
                      onPressed: onBuy,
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
