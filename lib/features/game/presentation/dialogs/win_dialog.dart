import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_curves.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/buttons/icon_game_button.dart';
import '../../../../shared_widgets/dialogs/game_dialog.dart';
import '../../../../shared_widgets/feedback/confetti_layer.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/icons/coin_shape.dart';
import '../../../../shared_widgets/indicators/star_rating.dart';

/// Level complete: stars, moves vs par, the coin reward and three actions.
/// Low density on purpose: everything fits a 360x640 phone with the banner.
class WinDialog extends StatelessWidget {
  const WinDialog({
    super.key,
    required this.level,
    required this.stars,
    required this.moves,
    required this.par,
    required this.coins,
    this.onNext,
    this.onReplay,
    this.onHome,
    this.onDoubleCoins,
  });

  final int level;
  final int stars;
  final int moves;
  final int par;
  final int coins;
  final VoidCallback? onNext;
  final VoidCallback? onReplay;
  final VoidCallback? onHome;

  /// Reserved for the rewarded ad ("x2 coins").
  final VoidCallback? onDoubleCoins;

  static Future<void> show(
    BuildContext context, {
    required int level,
    required int stars,
    required int moves,
    required int par,
    required int coins,
    VoidCallback? onNext,
    VoidCallback? onReplay,
    VoidCallback? onHome,
    VoidCallback? onDoubleCoins,
  }) {
    return showGameDialog<void>(
      context,
      title: 'Level complete!',
      dismissible: false,
      showCloseButton: false,
      child: Builder(
        builder: (dialogContext) {
          void close(VoidCallback? callback) {
            Navigator.of(dialogContext).pop();
            callback?.call();
          }

          return WinDialog(
            level: level,
            stars: stars,
            moves: moves,
            par: par,
            coins: coins,
            onNext: () => close(onNext),
            onReplay: () => close(onReplay),
            onHome: () => close(onHome),
            onDoubleCoins: onDoubleCoins,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: SizedBox(
            height: 84,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Lottie slot: swap ConfettiLayer for Lottie.asset when a
                // celebration file ships. Code-drawn fallback stays.
                const Positioned.fill(child: ConfettiLayer()),
                StarRating(value: stars, size: 42),
              ],
            ),
          ),
        ),
        // Scales down instead of overflowing on a narrow phone at 1.3x text.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Stat(label: 'MOVES', value: '$moves'),
              const SizedBox(width: AppSpacing.sm),
              _Stat(label: 'PAR', value: '$par'),
              const SizedBox(width: AppSpacing.md),
              const CoinShape(size: 20),
              const SizedBox(width: AppSpacing.xs),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: coins.toDouble()),
                duration: const Duration(milliseconds: 900),
                curve: AppCurves.settle,
                builder: (context, value, _) => Text(
                  '+${value.round()}',
                  style: AppTextStyles.numberSmall.copyWith(
                    fontSize: 18,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        GameButton(
          label: 'Next level',
          expand: true,
          onPressed: onNext,
          semanticLabel: 'Next level, level ${level + 1}',
        ),
        const SizedBox(height: AppSpacing.sm),
        GameButton(
          label: 'x2 coins · Ad',
          icon: AppIconType.play,
          variant: GameButtonVariant.gold,
          expand: true,
          semanticLabel: 'Double coins with a rewarded ad',
          onPressed: onDoubleCoins,
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconGameButton(
              icon: AppIconType.restart,
              tooltip: 'Replay',
              onPressed: onReplay,
            ),
            const SizedBox(width: AppSpacing.md),
            IconGameButton(
              icon: AppIconType.home,
              tooltip: 'Home',
              onPressed: onHome,
            ),
          ],
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label $value',
      style: AppTextStyles.caption.copyWith(
        color: AppColors.navy.withValues(alpha: 0.75),
        letterSpacing: 0.6,
      ),
    );
  }
}
