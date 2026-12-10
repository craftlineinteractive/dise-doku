import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/panels/game_panel.dart';
import '../../data/mock/shop_catalog_mock.dart';
import 'product_art.dart';

/// One product row: art, title, subtitle, optional corner ribbon and the
/// price button. Reused by every shop tab.
class ShopItemCard extends StatelessWidget {
  const ShopItemCard({super.key, required this.item, required this.onBuy});

  final ShopItemVisual item;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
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
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sectionTitle.copyWith(
                        fontSize: 17,
                        color: AppColors.navy,
                      ),
                    ),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.navy.withValues(alpha: 0.65),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    GameButton(
                      label: item.priceLabel,
                      size: GameButtonSize.small,
                      variant: item.kind == ShopItemKind.coinPack
                          ? GameButtonVariant.secondary
                          : GameButtonVariant.primary,
                      expand: true,
                      semanticLabel:
                          '${item.title}, ${item.priceLabel}',
                      onPressed: onBuy,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (item.badge != null)
          Positioned(
            top: -8,
            right: 12,
            child: _Badge(text: item.badge!),
          ),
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
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.goldLight, AppColors.gold],
        ),
        borderRadius: AppRadii.pillAll,
        border: Border.all(color: AppColors.white, width: 2),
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
