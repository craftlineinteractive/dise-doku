import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/feedback/ui_feedback_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_curves.dart';
import '../../core/theme/app_durations.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../icons/app_icon.dart';
import '../icons/coin_shape.dart';

/// Navy pill with a coin, an animated amount and an optional green "+".
class CoinIndicator extends StatelessWidget {
  const CoinIndicator({
    super.key,
    required this.value,
    this.onPlus,
    this.iconSize = 22,
  });

  final int value;
  final VoidCallback? onPlus;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: '$value coins',
          child: ExcludeSemantics(
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                gradient: AppGradients.darkFace,
                borderRadius: AppRadii.pillAll,
                border: Border.all(color: AppColors.white, width: 2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CoinShape(size: iconSize),
                  const SizedBox(width: AppSpacing.sm),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: value.toDouble()),
                    duration: AppDurations.count,
                    curve: AppCurves.settle,
                    builder: (context, animated, _) => Text(
                      '${animated.round()}',
                      style: AppTextStyles.numberSmall.copyWith(
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (onPlus != null) ...[
          const SizedBox(width: AppSpacing.sm),
          _PlusButton(onPressed: onPlus!),
        ],
      ],
    );
  }
}

class _PlusButton extends ConsumerStatefulWidget {
  const _PlusButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  ConsumerState<_PlusButton> createState() => _PlusButtonState();
}

class _PlusButtonState extends ConsumerState<_PlusButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add coins',
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: () {
            ref.read(uiFeedbackProvider).tap();
            widget.onPressed();
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTouchTarget,
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: Center(
              child: AnimatedScale(
                scale: _pressed ? 0.92 : 1,
                duration: AppDurations.fast,
                curve: AppCurves.pop,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: AppGradients.greenFace,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 2),
                  ),
                  child: const Center(
                    child: AppIcon(
                      AppIconType.plus,
                      size: 16,
                      color: AppColors.textLight,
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
