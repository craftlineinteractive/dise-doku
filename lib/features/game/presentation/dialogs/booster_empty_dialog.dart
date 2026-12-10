import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/dialogs/game_dialog.dart';
import '../../../home/data/mock/player_mock.dart';

/// Shown when a booster tap finds 0 left: watch an ad, buy with coins or close.
Future<void> showBoosterEmptyDialog(
  BuildContext context, {
  required BoosterKind kind,
  VoidCallback? onWatchAd,
  VoidCallback? onBuy,
  int coinCost = 150,
}) {
  return showGameDialog<void>(
    context,
    title: 'No ${kind.label.toLowerCase()} left',
    ribbonColor: AppColors.blueLip,
    child: Builder(
      builder: (dialogContext) {
        void close(VoidCallback? callback) {
          Navigator.of(dialogContext).pop();
          callback?.call();
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'You are out of ${kind.label.toLowerCase()}s.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.xl),
            GameButton(
              label: 'Watch ad · +1',
              variant: GameButtonVariant.gold,
              expand: true,
              onPressed: () => close(onWatchAd),
            ),
            const SizedBox(height: AppSpacing.sm),
            GameButton(
              label: 'Buy · $coinCost coins',
              expand: true,
              onPressed: () => close(onBuy),
            ),
            const SizedBox(height: AppSpacing.sm),
            GameButton(
              label: 'Close',
              variant: GameButtonVariant.ghost,
              size: GameButtonSize.small,
              expand: true,
              onPressed: () => close(null),
            ),
          ],
        );
      },
    ),
  );
}
