import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/feedback/ui_feedback_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../icons/app_icon.dart';
import '../indicators/count_badge.dart';
import 'pressable.dart';

/// Booster tile: flat rounded face with an icon, a count badge and a label.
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
    with SingleTickerProviderStateMixin, PressableScale<BoosterButton> {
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
    final fill = _enabled ? AppColors.cream : AppColors.cellGrey;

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
                  height: widget.size,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedBuilder(
                        animation: pressAnimation,
                        builder: (context, child) => Transform.scale(
                          scale: pressScale,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: pressProgress == 0
                                  ? fill
                                  : Color.lerp(fill, AppColors.navy, 0.12)!,
                              borderRadius: AppRadii.iconButtonAll,
                            ),
                            child: child,
                          ),
                        ),
                        child: SizedBox(
                          width: widget.size,
                          height: widget.size,
                          child: Center(
                            child: AppIcon(
                              widget.icon,
                              size: widget.size * 0.44,
                              color:
                                  _enabled ? AppColors.navy : AppColors.disabled,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: -6,
                        top: -6,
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
