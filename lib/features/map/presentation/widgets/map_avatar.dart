import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../game/presentation/widgets/dice_widget.dart';
import '../../domain/map_config.dart';

/// The flat player token: a value-5 die with a soft flat ground shadow.
/// Idle bob and landing squash are driven by the page's shared controller.
class MapAvatar extends StatelessWidget {
  const MapAvatar({
    super.key,
    this.pulse = 0,
    this.squash = 0,
    this.reduceMotion = false,
  });

  /// Shared idle pulse 0..1, used for the gentle bob.
  final double pulse;

  /// 0..1 landing squash from the walk timeline.
  final double squash;
  final bool reduceMotion;

  static const double boxSize = MapConfig.avatarSize + 18;

  @override
  Widget build(BuildContext context) {
    final bob = reduceMotion
        ? 0.0
        : math.sin(pulse * math.pi * 2) * MapConfig.bobHeight;
    final scaleY = 1 - MapConfig.hopSquash * squash;
    final scaleX = 1 + MapConfig.hopSquash * 0.6 * squash;
    return SizedBox(
      width: boxSize,
      height: boxSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Flat ground shadow under the die.
          Positioned(
            bottom: 6,
            child: Container(
              width: MapConfig.avatarShadowWidth,
              height: MapConfig.avatarShadowHeight,
              decoration: BoxDecoration(
                color: AppColors.navy.withValues(alpha: 0.24),
                borderRadius: BorderRadius.circular(
                  MapConfig.avatarShadowHeight / 2,
                ),
              ),
            ),
          ),
          Transform.translate(
            offset: Offset(0, bob - 3),
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.diagonal3Values(scaleX, scaleY, 1),
              child: const DiceWidget(
                value: 5,
                size: MapConfig.avatarSize,
                tight: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
