import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../buttons/game_button.dart';
import '../icons/app_icon.dart';
import '../icons/coin_shape.dart';
import 'game_dialog.dart';

/// Reward claim dialog: amount + a slot reserved for a Lottie celebration.
class RewardDialog extends StatelessWidget {
  const RewardDialog({
    super.key,
    required this.title,
    required this.amount,
    this.icon = AppIconType.coinOrStar,
    this.celebrateWidget,
    this.onClaim,
    this.claimLabel = 'Claim',
  });

  final String title;
  final String amount;
  final AppIconType icon;

  /// Space reserved for the Lottie celebration layer (added later).
  final Widget? celebrateWidget;
  final VoidCallback? onClaim;
  final String claimLabel;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String amount,
    AppIconType icon = AppIconType.coinOrStar,
    VoidCallback? onClaim,
    String claimLabel = 'Claim',
  }) {
    return showGameDialog<void>(
      context,
      title: title,
      ribbonColor: AppColors.goldLip,
      child: Builder(
        builder: (dialogContext) => RewardDialog(
          title: title,
          amount: amount,
          icon: icon,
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
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.goldLight, AppColors.gold],
                ),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 3),
                boxShadow: const [
                  BoxShadow(color: AppColors.shadowMedium, blurRadius: 18),
                ],
              ),
              child: Center(
                child: icon == AppIconType.coinOrStar
                    ? const CoinShape(size: 52)
                    : AppIcon(icon, size: 46, color: AppColors.navy),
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
            const SizedBox(height: AppSpacing.sm),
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
