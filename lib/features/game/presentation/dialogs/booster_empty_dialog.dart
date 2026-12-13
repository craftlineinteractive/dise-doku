import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/dialogs/game_dialog.dart';
import '../../../home/data/mock/player_mock.dart';
import '../booster_names.dart';

/// Shown when a booster tap finds 0 left: watch an ad, buy with coins or close.
Future<void> showBoosterEmptyDialog(
  BuildContext context, {
  required BoosterKind kind,
  VoidCallback? onWatchAd,
  VoidCallback? onBuy,
  int coinCost = 150,
}) {
  final l10n = context.l10n;
  final booster = boosterName(l10n, kind);
  return showGameDialog<void>(
    context,
    title: l10n.dialogBoosterEmptyTitle(booster),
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
              context.l10n.dialogBoosterEmptyBody(booster),
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.xl),
            GameButton(
              label: context.l10n.buttonWatchAdPlusOne,
              variant: GameButtonVariant.gold,
              expand: true,
              onPressed: () => close(onWatchAd),
            ),
            const SizedBox(height: AppSpacing.sm),
            GameButton(
              label: context.l10n.buttonBuyCoins(coinCost),
              expand: true,
              onPressed: () => close(onBuy),
            ),
            const SizedBox(height: AppSpacing.sm),
            GameButton(
              label: context.l10n.commonClose,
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
