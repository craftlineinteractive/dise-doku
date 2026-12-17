import 'package:flutter/widgets.dart';

import '../../../../core/purchases/product_catalog.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/icons/coin_shape.dart';
import '../../../../shared_widgets/icons/heart_shape.dart';

enum _ArtKind { coinPack, boosterBundle, removeAds, unlimitedHearts }

/// Flat product illustration reused by every card: coin stack, booster icon,
/// crossed-out ad icon or a heart with an infinity mark.
class ProductArt extends StatelessWidget {
  const ProductArt({super.key, required this.spec, this.size = 76});

  final ProductSpec spec;
  final double size;

  _ArtKind get _kind => switch (spec.rewardSpec) {
    CoinsReward() => _ArtKind.coinPack,
    BoosterBundleReward() => _ArtKind.boosterBundle,
    RemoveAdsReward() => _ArtKind.removeAds,
    UnlimitedHeartsReward() => _ArtKind.unlimitedHearts,
  };

  AppIconType get _icon => switch (_kind) {
    _ArtKind.boosterBundle => AppIconType.undo,
    _ArtKind.removeAds => AppIconType.noAds,
    _ => AppIconType.coinOrStar,
  };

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

  Color get _fill => switch (_kind) {
    _ArtKind.coinPack => AppColors.gold,
    _ArtKind.boosterBundle => AppColors.blue,
    _ArtKind.removeAds => AppColors.green,
    _ArtKind.unlimitedHearts => AppColors.red,
  };

  Widget _child(double size) {
    switch (_kind) {
      case _ArtKind.coinPack:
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
      case _ArtKind.boosterBundle:
        return AppIcon(_icon, size: size * 0.44, color: AppColors.white);
      case _ArtKind.removeAds:
        return Stack(
          alignment: Alignment.center,
          children: [
            AppIcon(_icon, size: size * 0.44, color: AppColors.white),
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
      case _ArtKind.unlimitedHearts:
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
