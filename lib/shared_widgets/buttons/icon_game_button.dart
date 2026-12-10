import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/feedback/ui_feedback_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../icons/app_icon.dart';
import 'pressable.dart';

/// Rounded-square icon button used for home, restart, settings and close.
class IconGameButton extends ConsumerStatefulWidget {
  const IconGameButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 52,
    this.tooltip,
    this.isDisabled = false,
  });

  final AppIconType icon;
  final VoidCallback? onPressed;
  final double size;
  final String? tooltip;
  final bool isDisabled;

  @override
  ConsumerState<IconGameButton> createState() => _IconGameButtonState();
}

class _IconGameButtonState extends ConsumerState<IconGameButton>
    with
        SingleTickerProviderStateMixin,
        PressableScale<IconGameButton>,
        PressableSink<IconGameButton> {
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
    final lip = _enabled ? AppColors.cellGrey : AppColors.disabled;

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
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 4,
                    bottom: 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: lip,
                        borderRadius: AppRadii.iconButtonAll,
                      ),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: pressAnimation,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(0, sinkOffset),
                      child: Transform.scale(scale: pressScale, child: child),
                    ),
                    child: Container(
                      height: widget.size - 4,
                      width: widget.size,
                      decoration: BoxDecoration(
                        gradient: _enabled
                            ? AppGradients.lightFace
                            : AppGradients.disabledFace,
                        borderRadius: AppRadii.iconButtonAll,
                        border: Border.all(
                          color: _enabled ? AppColors.white : AppColors.disabled,
                          width: 2,
                        ),
                        boxShadow: AppShadows.soft,
                      ),
                      child: Center(
                        child: AppIcon(
                          widget.icon,
                          size: widget.size * 0.46,
                          color:
                              _enabled ? AppColors.navy : AppColors.disabled,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
