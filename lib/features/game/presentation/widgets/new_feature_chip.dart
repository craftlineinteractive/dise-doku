import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/locale_override.dart';

/// The small yellow capsule that marks a new feature.
class NewBadge extends StatelessWidget {
  const NewBadge({super.key, this.fontSize = 9});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: const BoxDecoration(
        color: AppColors.gold,
        borderRadius: AppRadii.badgeAll,
      ),
      child: Text(
        context.l10n.featureNew,
        maxLines: 1,
        style: AppTextStyles.caption.copyWith(
          fontSize: fontSize,
          height: 1.1,
          color: AppColors.navy,
        ),
      ),
    );
  }
}

/// Flat pill: a yellow NEW capsule plus the name of the feature.
///
/// Shown for the level that unlocks a feature and the next two levels.
/// Pops in once, without a looping animation.
class NewFeatureChip extends StatelessWidget {
  const NewFeatureChip({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      builder: (context, value, child) => Transform.scale(
        scale: 0.7 + 0.3 * value,
        child: Opacity(opacity: value.clamp(0, 1), child: child),
      ),
      child: Semantics(
        label: '${context.l10n.featureNew}, $name',
        child: ExcludeSemantics(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 3,
            ),
            decoration: const BoxDecoration(
              color: AppColors.cream,
              borderRadius: AppRadii.pillAll,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const NewBadge(),
                const SizedBox(width: 5),
                Text(
                  name,
                  maxLines: 1,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    height: 1.1,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
