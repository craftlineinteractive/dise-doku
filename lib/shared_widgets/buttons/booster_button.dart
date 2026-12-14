import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/feedback/ui_feedback_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../l10n/locale_override.dart';
import '../../features/game/presentation/widgets/new_feature_chip.dart';
import '../icons/app_icon.dart';
import '../indicators/count_badge.dart';
import 'pressable.dart';

/// Booster tile: flat rounded face with an icon, a count badge and a label.
///
/// A locked tile shows a grey "Lv12" style pill instead of a count, keeps the
/// icon and label dimmed, and still takes a tap so the screen can explain when
/// the booster unlocks.
class BoosterButton extends ConsumerStatefulWidget {
  const BoosterButton({
    super.key,
    required this.icon,
    required this.label,
    required this.count,
    required this.onPressed,
    this.size = 56,
    this.allowEmpty = false,
    this.lockLabel,
    this.onLockedTap,
    this.freeUse = false,
    this.showNew = false,
  });

  final AppIconType icon;
  final String label;
  final int count;
  final VoidCallback? onPressed;
  final double size;

  /// When true the button stays tappable at 0, so the screen can offer a
  /// refill instead of showing a dead control.
  final bool allowEmpty;

  /// For example "Lv12". Non-null draws the locked look.
  final String? lockLabel;

  /// Fired instead of [onPressed] while the booster is locked.
  final VoidCallback? onLockedTap;

  /// True while this booster costs nothing (the free first use of a level).
  /// It draws a small dot so the player knows the use is free.
  final bool freeUse;

  /// True on the three levels where this feature is new: the yellow NEW
  /// capsule takes the corner instead of the count badge.
  final bool showNew;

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

  bool get _locked => widget.lockLabel != null;

  bool get _enabled =>
      !_locked &&
      (widget.count > 0 || widget.allowEmpty || widget.freeUse) &&
      widget.onPressed != null;

  bool get _tappable => _locked || _enabled;

  void _handleTap() {
    if (!_tappable) return;
    ref.read(uiFeedbackProvider).tap();
    if (_locked) {
      widget.onLockedTap?.call();
      return;
    }
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final fill = _locked
        ? AppColors.cellGrey.withValues(alpha: 0.55)
        : _enabled
        ? AppColors.cream
        : AppColors.cellGrey;
    final inkColor = _locked || !_enabled
        ? AppColors.disabled
        : AppColors.navy;
    final semanticsLabel = _locked
        ? '${widget.label}, ${widget.lockLabel}'
        : widget.freeUse
        ? '${widget.label}, ${context.l10n.boosterFreeUse}'
        : '${widget.label}, ${widget.count} left';

    return Semantics(
      button: true,
      enabled: _tappable,
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _tappable ? (_) => pressDown() : null,
          onTapUp: _tappable ? (_) => pressUp() : null,
          onTapCancel: _tappable ? pressCancel : null,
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
                              color: inkColor,
                            ),
                          ),
                        ),
                      ),
                      if (widget.freeUse && !_locked)
                        Positioned(
                          left: -2,
                          top: -2,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: AppColors.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      Positioned(
                        right: -6,
                        top: -6,
                                                  child: _locked
                            ? _LockPill(label: widget.lockLabel!)
                            : widget.showNew
                            ? const NewBadge(fontSize: 8)
                            : Opacity(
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
                    // "Clear Decoys" takes two lines; other labels take one.
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(color: inkColor),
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

/// The grey pill that replaces the count on a locked booster.
class _LockPill extends StatelessWidget {
  const _LockPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.navy.withValues(alpha: 0.55),
        borderRadius: AppRadii.badgeAll,
      ),
      child: Text(
        label,
        maxLines: 1,
        style: AppTextStyles.caption.copyWith(
          fontSize: 10,
          height: 1.1,
          color: AppColors.textLight,
        ),
      ),
    );
  }
}
