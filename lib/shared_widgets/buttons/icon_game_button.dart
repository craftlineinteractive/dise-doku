import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/feedback/ui_feedback_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../icons/app_icon.dart';
import 'pressable.dart';

/// Flat rounded-square icon button used for home, restart, back and close.
class IconGameButton extends ConsumerStatefulWidget {
  const IconGameButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 52,
    this.tooltip,
    this.isDisabled = false,
    this.softEdge = false,
  });

  final AppIconType icon;
  final VoidCallback? onPressed;
  final double size;
  final String? tooltip;
  final bool isDisabled;

  /// A very soft bottom edge, so the button sits on a flat background.
  final bool softEdge;

  @override
  ConsumerState<IconGameButton> createState() => _IconGameButtonState();
}

class _IconGameButtonState extends ConsumerState<IconGameButton>
    with SingleTickerProviderStateMixin, PressableScale<IconGameButton> {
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

  bool get _enabled => widget.onPressed != null && !widget.isDisabled;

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
      label: widget.tooltip,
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
            child: AnimatedBuilder(
              animation: pressAnimation,
              builder: (context, child) => Transform.scale(
                scale: pressScale,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: pressProgress == 0
                        ? fill
                        : Color.lerp(fill, AppColors.navy, 0.12) !,
                    borderRadius: AppRadii.iconButtonAll,
                    boxShadow: widget.softEdge
                        ? const [
                            BoxShadow(
                              color: Color(0x14141B34),
                              blurRadius: 0,
                              offset: Offset(0, 3),
                            ),
                          ]
                        : null,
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
                    size: widget.size * 0.46,
                    color: _enabled ? AppColors.navy : AppColors.disabled,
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
