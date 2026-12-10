import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// How a [CountBadge] is painted.
enum CountBadgeTone {
  /// Red badge used on boosters and shop tiles.
  red,

  /// Dark navy badge used on the dice tray.
  dark,
}

/// Small circular badge with a count, used by boosters, tray slots and tiles.
class CountBadge extends StatelessWidget {
  const CountBadge({
    super.key,
    required this.count,
    this.faded = false,
    this.minSize = 22,
    this.tone = CountBadgeTone.red,
  });

  final int count;
  final bool faded;
  final double minSize;
  final CountBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final label = count > 99 ? '99+' : '$count';
    final dark = tone == CountBadgeTone.dark;

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Opacity(
          opacity: faded ? 0.45 : 1,
          child: Container(
            constraints: BoxConstraints(
              minWidth: minSize,
              minHeight: minSize,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: dark
                  ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.navyLight, AppColors.navy],
                    )
                  : const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.redLight, AppColors.red],
                    ),
              borderRadius: AppRadii.badgeAll,
              border: Border.all(
                color: dark ? AppColors.navyLight : AppColors.white,
                width: 2,
              ),
              boxShadow: AppShadows.soft,
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.numberSmall.copyWith(
                fontSize: minSize * 0.55,
                color: AppColors.textLight,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
