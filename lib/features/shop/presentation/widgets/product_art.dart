import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/icons/coin_shape.dart';
import '../../../../shared_widgets/icons/heart_shape.dart';
import '../../data/mock/shop_catalog_mock.dart';

/// Product illustration, drawn in code: coin stack, booster icon, crossed-out
/// ad icon or a heart with an infinity mark.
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
        gradient: _gradient,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: AppColors.white, width: 3),
      ),
      child: Center(child: _child(size)),
    );
  }

  LinearGradient get _gradient => switch (item.kind) {
        ShopItemKind.coinPack => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.goldLight, AppColors.gold],
          ),
        ShopItemKind.boosterBundle => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.blueLight, AppColors.blue],
          ),
        ShopItemKind.removeAds => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.greenLight, AppColors.green],
          ),
        ShopItemKind.unlimitedHearts => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.redLight, AppColors.red],
          ),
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
              Positioned(bottom: 0, child: CoinShape(size: size * 0.3)),
              Positioned(
                bottom: size * 0.11,
                left: size * 0.02,
                child: CoinShape(size: size * 0.28),
              ),
              Positioned(
                bottom: size * 0.22,
                right: size * 0.02,
                child: CoinShape(size: size * 0.3),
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
                decoration: BoxDecoration(
                  color: AppColors.red,
                  borderRadius: AppRadii.pillAll,
                  border: Border.all(color: AppColors.white, width: 2),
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
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
              ),
              child: HeartShape(size: size * 0.32, filled: true),
            ),
            Positioned(
              right: -size * 0.06,
              bottom: size * 0.06,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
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
