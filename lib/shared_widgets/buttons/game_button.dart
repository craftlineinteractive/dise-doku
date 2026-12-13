import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/feedback/ui_feedback_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../l10n/locale_override.dart';
import '../icons/app_icon.dart';
import '../typography/outlined_text.dart';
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

/// Flat game button: solid rounded fill, bold label, spring press.
///
/// Press = scale 0.95 and a slightly darker fill. Release bounces back.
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
    this.isWatchAd = false,
  });

  /// "Watch ad" convenience variant for the rewarded-ad flow.
  const GameButton.watchAd({
    super.key,
    required this.onPressed,
    this.variant = GameButtonVariant.gold,
    this.size = GameButtonSize.medium,
    this.expand = false,
    this.isLoading = false,
  }) : label = '',
       icon = AppIconType.play,
       isDisabled = false,
       semanticLabel = null,
       isWatchAd = true;

  final String label;
  final VoidCallback? onPressed;
  final GameButtonVariant variant;
  final GameButtonSize size;
  final AppIconType? icon;
  final bool isLoading;
  final bool isDisabled;
  final bool expand;
  final String? semanticLabel;

  /// The "Watch ad" label comes from the translations, not the caller.
  final bool isWatchAd;

  @override
  ConsumerState<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends ConsumerState<GameButton>
    with SingleTickerProviderStateMixin, PressableScale<GameButton> {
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
    final label = widget.isWatchAd ? context.l10n.commonWatchAd : widget.label;

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel ?? label,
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
                    color: _pressedFill(palette.fill, pressProgress),
                    borderRadius: AppRadii.buttonAll,
                  ),
                  child: child,
                ),
              ),
              child: SizedBox(
                height: widget.size.height,
                width: widget.expand ? double.infinity : null,
                child: _ButtonFace(
                  palette: palette,
                  size: widget.size,
                  label: label,
                  icon: widget.icon,
                  isLoading: widget.isLoading,
                  expand: widget.expand,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Flat "darkened while pressed" fill. No gradient, no lip.
Color _pressedFill(Color base, double progress) =>
    progress <= 0 ? base : Color.lerp(base, AppColors.navy, 0.16 * progress)!;
