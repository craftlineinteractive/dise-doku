import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_curves.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/dialogs/game_dialog.dart';
import '../../../../shared_widgets/feedback/confetti_layer.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/icons/coin_shape.dart';
import '../../../../shared_widgets/indicators/star_rating.dart';

/// Level complete: 3 stars, moves vs par, coin count-up and the next actions.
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
      ribbonColor: AppColors.green,
      dismissible: false,
      showCloseButton: false,
      child: Builder(
        builder: (dialogContext) => WinDialog(
          level: level,
          stars: stars,
          moves: moves,
          par: par,
          coins: coins,
          onNext: () {
            Navigator.of(dialogContext).pop();
            onNext?.call();
          },
          onReplay: () {
            Navigator.of(dialogContext).pop();
            onReplay?.call();
          },
          onHome: () {
            Navigator.of(dialogContext).pop();
            onHome?.call();
          },
          onDoubleCoins: onDoubleCoins,
        ),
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
            height: 150,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Lottie slot: swap ConfettiLayer for Lottie.asset when a
                // celebration file ships. Code-drawn fallback stays.
                const Positioned.fill(child: ConfettiLayer()),
                StarRating(value: stars, size: 46),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _StatPill(label: 'MOVES', value: '$moves'),
            const SizedBox(width: AppSpacing.sm),
            _StatPill(label: 'PAR', value: '$par'),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CoinShape(size: 26),
            const SizedBox(width: AppSpacing.sm),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: coins.toDouble()),
              duration: const Duration(milliseconds: 900),
              curve: AppCurves.settle,
              builder: (context, value, _) => Text(
                '+${value.round()}',
                style: AppTextStyles.number.copyWith(
                  fontSize: 26,
                  color: AppColors.navy,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        GameButton(
          label: 'Next level',
          expand: true,
          onPressed: onNext,
          semanticLabel: 'Next level, level ${level + 1}',
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: GameButton(
                label: 'Replay',
                variant: GameButtonVariant.secondary,
                expand: true,
                onPressed: onReplay,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: GameButton(
                label: 'x2 · Ad',
                icon: AppIconType.play,
                variant: GameButtonVariant.gold,
                expand: true,
                semanticLabel: 'Double coins with a rewarded ad',
                onPressed: onDoubleCoins,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        GameButton(
          label: 'Home',
          variant: GameButtonVariant.ghost,
          size: GameButtonSize.small,
          expand: true,
          onPressed: onHome,
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.panelGrey,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        '$label $value',
        style: AppTextStyles.caption.copyWith(
          color: AppColors.navy,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
