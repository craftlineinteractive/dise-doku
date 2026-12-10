import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/feedback/ui_feedback_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../icons/app_icon.dart';
import '../indicators/count_badge.dart';
import 'pressable.dart';

/// Booster tile: rounded face with an icon, a red count badge and a label.
class BoosterButton extends ConsumerStatefulWidget {
  const BoosterButton({
    super.key,
    required this.icon,
    required this.label,
    required this.count,
    required this.onPressed,
    this.size = 56,
    this.allowEmpty = false,
  });

  final AppIconType icon;
  final String label;
  final int count;
  final VoidCallback? onPressed;
  final double size;

  /// When true the button stays tappable at 0, so the screen can offer a
  /// refill instead of showing a dead control.
  final bool allowEmpty;

  @override
  ConsumerState<BoosterButton> createState() => _BoosterButtonState();
}

class _BoosterButtonState extends ConsumerState<BoosterButton>
    with
        SingleTickerProviderStateMixin,
        PressableScale<BoosterButton>,
        PressableSink<BoosterButton> {
  @override
  void initState() {
    super.initState();
    initPressable();
  }

  @override
  void dispose() {
    disposePressable();
    super.dispose();
  }

  bool get _enabled =>
      (widget.count > 0 || widget.allowEmpty) && widget.onPressed != null;

  void _handleTap() {
    if (!_enabled) return;
    ref.read(uiFeedbackProvider).tap();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: _enabled,
      label: '${widget.label}, ${widget.count} left',
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _enabled ? (_) => pressDown() : null,
          onTapUp: _enabled ? (_) => pressUp() : null,
          onTapCancel: _enabled ? pressCancel : null,
          onTap: _handleTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
              minWidth: AppSpacing.minTouchTarget,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: widget.size,
                  height: widget.size + 4,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 4,
                        bottom: 0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: _enabled
                                ? AppColors.cellGrey
                                : AppColors.disabled.withValues(alpha: 0.5),
                            borderRadius: AppRadii.iconButtonAll,
                          ),
                        ),
                      ),
                      AnimatedBuilder(
                        animation: pressAnimation,
                        builder: (context, child) => Transform.translate(
                          offset: Offset(0, sinkOffset),
                          child:
                              Transform.scale(scale: pressScale, child: child),
                        ),
                        child: Container(
                          height: widget.size,
                          width: widget.size,
                          decoration: BoxDecoration(
                            gradient: _enabled
                                ? AppGradients.lightFace
                                : AppGradients.disabledFace,
                            borderRadius: AppRadii.iconButtonAll,
                            border: Border.all(
                              color: AppColors.white,
                              width: 2,
                            ),
                            boxShadow: AppShadows.soft,
                          ),
                          child: Center(
                            child: AppIcon(
                              widget.icon,
                              size: widget.size * 0.44,
                              color: _enabled
                                  ? AppColors.navy
                                  : AppColors.disabled,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: -8,
                        top: -4,
                        child: Opacity(
                          opacity: _enabled ? 1 : 0.45,
                          child: CountBadge(count: widget.count),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                SizedBox(
                  width: widget.size + 16,
                  child: Text(
                    widget.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: _enabled ? AppColors.navy : AppColors.disabled,
                    ),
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
