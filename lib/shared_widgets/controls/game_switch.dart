import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/feedback/ui_feedback_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_curves.dart';
import '../../core/theme/app_durations.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';

/// Pill switch: green when on, grey when off, soft bounce on the thumb.
class GameSwitch extends ConsumerWidget {
  const GameSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;

  static const double _width = 64;
  static const double _height = 34;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = onChanged != null;

    return Semantics(
      toggled: value,
      enabled: enabled,
      label: label,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled
              ? () {
                  ref.read(uiFeedbackProvider).toggle();
                  onChanged!(!value);
                }
              : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTouchTarget,
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: Center(
              child: AnimatedContainer(
                duration: AppDurations.medium,
                curve: AppCurves.bounce,
                width: _width,
                height: _height,
                decoration: BoxDecoration(
                  gradient: !enabled
                      ? AppGradients.disabledFace
                      : value
                          ? AppGradients.greenFace
                          : AppGradients.greyFace,
                  borderRadius: AppRadii.pillAll,
                  border: Border.all(
                    color: AppColors.white,
                    width: 2.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadowSoft,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: AnimatedAlign(
                  duration: AppDurations.medium,
                  curve: AppCurves.bounce,
                  alignment:
                      value ? Alignment.centerRight : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Container(
                      width: _height - 8,
                      height: _height - 8,
                      decoration: BoxDecoration(
                        gradient: AppGradients.lightFace,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.white,
                          width: 2,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.shadowSoft,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
