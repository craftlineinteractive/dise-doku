import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../buttons/game_button.dart';
import '../icons/app_icon.dart';
import '../icons/coin_shape.dart';
import '../lottie/game_lottie.dart';
import '../lottie/lottie_role.dart';
import 'game_dialog.dart';

/// Reward claim dialog: amount + a slot reserved for a Lottie celebration.
class RewardDialog extends StatelessWidget {
  const RewardDialog({
    super.key,
    required this.title,
    required this.amount,
    this.icon = AppIconType.coinOrStar,
    this.celebrateWidget,
    this.coinBurst = false,
    this.onClaim,
    this.claimLabel = 'Claim',
  });

  final String title;
  final String amount;
  final AppIconType icon;

  /// Plays `coins_burst` once behind the reward icon (rewards with coins).
  final bool coinBurst;

  /// Space reserved for the Lottie celebration layer (added later).
  final Widget? celebrateWidget;
  final VoidCallback? onClaim;
  final String claimLabel;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String amount,
    AppIconType icon = AppIconType.coinOrStar,
    bool coinBurst = false,
    VoidCallback? onClaim,
    String claimLabel = 'Claim',
  }) {
    return showGameDialog<void>(
      context,
      title: title,
      child: Builder(
        builder: (dialogContext) => RewardDialog(
          title: title,
          amount: amount,
          icon: icon,
          coinBurst: coinBurst,
          claimLabel: claimLabel,
          onClaim: () {
            Navigator.of(dialogContext).pop();
            onClaim?.call();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // Reserved celebration layer: sits behind the content, taps pass through.
        Positioned.fill(
          child: IgnorePointer(
            child: celebrateWidget ??
                const SizedBox.shrink(key: ValueKey('lottie-slot')),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 88,
              height: 88,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  // Coins burst behind the icon; empty fallback keeps the
                  // reserved slot. Never changes the dialog layout.
                  if (coinBurst)
                    Positioned(
                      left: -36,
                      top: -36,
                      width: 160,
                      height: 160,
                      child: GameLottie(
                        key: const ValueKey('reward-coins-burst'),
                        role: LottieRole.coinsBurst,
                        fallbackBuilder: (_) => const SizedBox.shrink(),
                      ),
                    ),
                  Container(
                    width: 88,
                    height: 88,
                    decoration: const BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: icon == AppIconType.coinOrStar
                          ? const CoinShape(size: 50)
                          : AppIcon(icon, size: 44, color: AppColors.navy),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              amount,
              style: AppTextStyles.number.copyWith(
                fontSize: 34,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              width: 48,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.panelGrey,
                borderRadius: AppRadii.pillAll,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            GameButton(
              label: claimLabel,
              variant: GameButtonVariant.gold,
              expand: true,
              onPressed: onClaim ?? () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      ],
    );
  }
}
