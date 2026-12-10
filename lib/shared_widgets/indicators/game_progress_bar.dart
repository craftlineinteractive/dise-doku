import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_curves.dart';
import '../../core/theme/app_durations.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Rounded progress track with a glossy animated fill and an optional label.
class GameProgressBar extends StatelessWidget {
  const GameProgressBar({
    super.key,
    required this.value,
    this.label,
    this.height = 18,
    this.fill = AppGradients.greenFace,
  });

  final double value;
  final String? label;
  final double height;
  final Gradient fill;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);

    return Semantics(
      label: label ?? 'Progress',
      value: '${(clamped * 100).round()} percent',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (label != null) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text(
                  label!,
                  style: AppTextStyles.caption.copyWith(color: AppColors.navy),
                ),
              ),
            ],
            Container(
              height: height,
              decoration: BoxDecoration(
                color: AppColors.cellGrey,
                borderRadius: AppRadii.pillAll,
                border: Border.all(color: AppColors.white, width: 2),
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: clamped),
                duration: AppDurations.slow,
                curve: AppCurves.settle,
                builder: (context, animated, _) => ClipRRect(
                  borderRadius: AppRadii.pillAll,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: animated == 0 ? 0 : animated,
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(gradient: fill),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: FractionallySizedBox(
                            heightFactor: 0.4,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: AppGradients.gloss,
                                borderRadius: AppRadii.pillAll,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
