import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/feedback/ui_feedback_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_curves.dart';
import '../../core/theme/app_durations.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';

/// Flat pill switch: green when on, grey when off, bouncy thumb. No border.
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
                  ref.read(uiFeedbackProvider).toggle(on: !value);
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
                  color: !enabled
                      ? AppColors.cellGrey
                      : value
                          ? AppColors.green
                          : AppColors.navy.withValues(alpha: 0.18),
                  borderRadius: AppRadii.pillAll,
                ),
                child: AnimatedAlign(
                  duration: AppDurations.medium,
                  curve: AppCurves.bounce,
                  alignment:
                      value ? Alignment.centerRight : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Container(
                      width: _height - 10,
                      height: _height - 10,
                      decoration: const BoxDecoration(
                        color: AppColors.cream,
                        shape: BoxShape.circle,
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
