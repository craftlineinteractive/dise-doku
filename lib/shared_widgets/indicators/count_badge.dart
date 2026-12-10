import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// How a [CountBadge] is painted.
enum CountBadgeTone {
  /// Red badge used on boosters and shop tiles.
  red,

  /// Dark navy badge used on the dice tray.
  dark,
}

/// Small flat circular badge with a count. No border, no shadow.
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
              color: tone == CountBadgeTone.dark
                  ? AppColors.navy
                  : AppColors.red,
              borderRadius: AppRadii.badgeAll,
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
