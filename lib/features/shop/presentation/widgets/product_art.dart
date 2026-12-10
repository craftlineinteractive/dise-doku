import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/icons/coin_shape.dart';
import '../../../../shared_widgets/icons/heart_shape.dart';
import '../../data/mock/shop_catalog_mock.dart';

/// Flat product illustration: coin stack, booster icon, crossed-out ad icon or
/// a heart with an infinity mark. One solid fill per kind, no border.
class ProductArt extends StatelessWidget {
  const ProductArt({super.key, required this.item, this.size = 76});

  final ShopItemVisual item;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _fill,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Center(child: _child(size)),
    );
  }

  Color get _fill => switch (item.kind) {
        ShopItemKind.coinPack => AppColors.gold,
        ShopItemKind.boosterBundle => AppColors.blue,
        ShopItemKind.removeAds => AppColors.green,
        ShopItemKind.unlimitedHearts => AppColors.red,
      };

  Widget _child(double size) {
    switch (item.kind) {
      case ShopItemKind.coinPack:
        return SizedBox(
          width: size * 0.62,
          height: size * 0.52,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                bottom: 0,
                child: CoinShape(size: size * 0.3, color: AppColors.cream),
              ),
              Positioned(
                bottom: size * 0.11,
                left: size * 0.02,
                child: CoinShape(size: size * 0.28, color: AppColors.cream),
              ),
              Positioned(
                bottom: size * 0.22,
                right: size * 0.02,
                child: CoinShape(size: size * 0.3, color: AppColors.cream),
              ),
            ],
          ),
        );
      case ShopItemKind.boosterBundle:
        return AppIcon(item.icon, size: size * 0.44, color: AppColors.white);
      case ShopItemKind.removeAds:
        return Stack(
          alignment: Alignment.center,
          children: [
            AppIcon(item.icon, size: size * 0.44, color: AppColors.white),
            Transform.rotate(
              angle: -0.7,
              child: Container(
                width: size * 0.52,
                height: size * 0.09,
                decoration: const BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: AppRadii.pillAll,
                ),
              ),
            ),
          ],
        );
      case ShopItemKind.unlimitedHearts:
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: size * 0.56,
              height: size * 0.56,
              decoration: const BoxDecoration(
                color: AppColors.cream,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: HeartShape(size: size * 0.38, filled: true),
              ),
            ),
            Positioned(
              right: -size * 0.04,
              bottom: size * 0.06,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: const BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: AppRadii.pillAll,
                ),
                child: const Text(
                  '∞',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        );
    }
  }
}
