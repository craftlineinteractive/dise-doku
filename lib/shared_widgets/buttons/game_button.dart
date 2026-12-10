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
import '../typography/outlined_text.dart';
import 'chunky_face.dart';
import 'pressable.dart';

part 'game_button_parts.dart';

enum GameButtonVariant { primary, secondary, danger, gold, ghost }

enum GameButtonSize {
  large(64, 24),
  medium(56, 21),
  small(44, 18);

  const GameButtonSize(this.height, this.iconSize);

  final double height;
  final double iconSize;

  TextStyle get labelStyle => switch (this) {
    GameButtonSize.large => AppTextStyles.buttonLarge,
    GameButtonSize.medium => AppTextStyles.buttonMedium,
    GameButtonSize.small => AppTextStyles.buttonSmall,
  };
}

/// Chunky 3D button: gradient face, gloss, dark lip and a spring press.
class GameButton extends ConsumerStatefulWidget {
  const GameButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = GameButtonVariant.primary,
    this.size = GameButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isDisabled = false,
    this.expand = false,
    this.semanticLabel,
  });

  /// "Watch ad" convenience variant for the rewarded-ad flow.
  const GameButton.watchAd({
    super.key,
    required this.onPressed,
    this.variant = GameButtonVariant.gold,
    this.size = GameButtonSize.medium,
    this.expand = false,
    this.isLoading = false,
  }) : label = 'Watch ad',
       icon = AppIconType.play,
       isDisabled = false,
       semanticLabel = 'Watch a rewarded ad';

  final String label;
  final VoidCallback? onPressed;
  final GameButtonVariant variant;
  final GameButtonSize size;
  final AppIconType? icon;
  final bool isLoading;
  final bool isDisabled;
  final bool expand;
  final String? semanticLabel;

  @override
  ConsumerState<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends ConsumerState<GameButton>
    with
        SingleTickerProviderStateMixin,
        PressableScale<GameButton>,
        PressableSink<GameButton> {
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
      widget.onPressed != null && !widget.isDisabled && !widget.isLoading;

  void _handleTap() {
    if (!_enabled) return;
    ref.read(uiFeedbackProvider).tap();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final palette = _paletteFor(widget.variant, !_enabled);
    final faceHeight = widget.size.height - AppShadows.lipHeight;

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel ?? widget.label,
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
              height: widget.size.height,
              width: widget.expand ? double.infinity : null,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: AppShadows.lipHeight,
                    bottom: 0,
                    child: ChunkyLip(
                      color: palette.lip,
                      radius: AppRadii.buttonAll,
                    ),
                  ),
                  AnimatedBuilder(
                    animation: pressAnimation,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(0, sinkOffset),
                      child: Transform.scale(scale: pressScale, child: child),
                    ),
                    child: SizedBox(
                      height: faceHeight,
                      width: widget.expand ? double.infinity : null,
                      child: _ButtonFace(
                        palette: palette,
                        size: widget.size,
                        label: widget.label,
                        icon: widget.icon,
                        isLoading: widget.isLoading,
                        expand: widget.expand,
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
