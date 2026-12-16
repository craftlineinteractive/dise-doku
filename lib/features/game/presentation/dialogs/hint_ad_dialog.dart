import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/dialogs/game_dialog.dart';
import '../../../../shared_widgets/icons/app_icon.dart';

/// Offers one more hint for a rewarded ad, after the free hint is spent.
///
/// The dialog closes and [onWatchAd] runs; the caller shows the ad and grants
/// the hint only when the rewarded ad returns true.
Future<void> showHintAdDialog(
  BuildContext context, {
  required Future<void> Function() onWatchAd,
}) {
  return showGameDialog<void>(
    context,
    title: context.l10n.hintFreeUsedTitle,
    child: Builder(
      builder: (dialogContext) {
        final l10n = dialogContext.l10n;
        void close() => Navigator.of(dialogContext).pop();

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.hintFreeUsedBody,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.35,
                color: Color(0xFF161D33),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            GameButton(
              label: l10n.commonWatchAd,
              icon: AppIconType.play,
              variant: GameButtonVariant.gold,
              expand: true,
              semanticLabel: l10n.commonWatchAd,
              onPressed: () {
                close();
                onWatchAd();
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            GameButton(
              label: l10n.commonNotNow,
              variant: GameButtonVariant.secondary,
              expand: true,
              onPressed: close,
            ),
          ],
        );
      },
    ),
  );
}
