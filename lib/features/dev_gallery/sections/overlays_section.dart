import 'package:flutter/widgets.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared_widgets/buttons/game_button.dart';
import '../../../shared_widgets/dialogs/confirm_dialog.dart';
import '../../../shared_widgets/dialogs/game_dialog.dart';
import '../../../shared_widgets/dialogs/info_dialog.dart';
import '../../../shared_widgets/dialogs/no_hearts_dialog.dart';
import '../../../shared_widgets/dialogs/reward_dialog.dart';
import '../../../shared_widgets/feedback/game_toast.dart';
import '../../../shared_widgets/icons/app_icon.dart';
import '../../../shared_widgets/panels/game_bottom_sheet.dart';
import '../../../shared_widgets/typography/outlined_text.dart';
import '../../../core/theme/app_text_styles.dart';
import '../gallery_section.dart';

class OverlaysSection extends StatelessWidget {
  const OverlaysSection({super.key});

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: 'Overlays',
      ribbonColor: AppColors.redLip,
      children: [
        const GalleryLabel('Dialogs'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            GameButton(
              label: 'Confirm',
              size: GameButtonSize.small,
              onPressed: () => ConfirmDialog.show(
                context,
                title: 'Leave level?',
                message: 'Your progress in this level will be lost.',
                confirmLabel: 'Leave',
                confirmVariant: GameButtonVariant.danger,
                onConfirm: () {},
              ),
            ),
            GameButton(
              label: 'Info',
              size: GameButtonSize.small,
              variant: GameButtonVariant.secondary,
              onPressed: () => InfoDialog.show(
                context,
                title: 'How to play',
                message:
                    'Drop dice on the board so every row and column reaches '
                    'the target sum.',
              ),
            ),
            GameButton(
              label: 'Reward',
              size: GameButtonSize.small,
              variant: GameButtonVariant.gold,
              onPressed: () => RewardDialog.show(
                context,
                title: 'Daily bonus',
                amount: '+150',
                onClaim: () => showGameToast(
                  context,
                  'Reward claimed',
                  tone: GameToastTone.reward,
                  icon: AppIconType.coinOrStar,
                ),
              ),
            ),
            GameButton(
              label: 'No hearts',
              size: GameButtonSize.small,
              variant: GameButtonVariant.danger,
              onPressed: () => showNoHeartsDialog(
                context,
                onWatchAd: () {},
                onRefill: () {},
              ),
            ),
            GameButton(
              label: 'Custom',
              size: GameButtonSize.small,
              variant: GameButtonVariant.ghost,
              onPressed: () => showGameDialog<void>(
                context,
                title: 'Custom dialog',
                child: const OutlinedText(
                  'Any content goes here',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 16,
                    color: AppColors.navy,
                  ),
                  strokeColor: AppColors.white,
                  strokeWidth: 0,
                ),
              ),
            ),
            GameButton(
              label: 'Non-dismissible',
              size: GameButtonSize.small,
              variant: GameButtonVariant.ghost,
              onPressed: () => ConfirmDialog.show(
                context,
                title: 'Locked',
                message: 'Barrier taps and back are disabled in this dialog.',
                dismissible: false,
                onConfirm: () {},
              ),
            ),
          ],
        ),
        const GalleryLabel('Bottom sheet'),
        GameButton(
          label: 'Open sheet',
          icon: AppIconType.shop,
          size: GameButtonSize.small,
          variant: GameButtonVariant.secondary,
          onPressed: () => showGameBottomSheet<void>(
            context,
            title: 'Daily deals',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Sheet content slot — same panel language as the dialogs.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: AppSpacing.lg),
                GameButton(
                  label: 'Buy',
                  variant: GameButtonVariant.gold,
                  expand: true,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ),
        const GalleryLabel('Toasts (queued)'),
        GameButton(
          label: 'Queue 3 toasts',
          size: GameButtonSize.small,
          variant: GameButtonVariant.gold,
          onPressed: () {
            showGameToast(context, 'First toast — info',
                icon: AppIconType.info);
            showGameToast(context, 'Second toast — success',
                tone: GameToastTone.success, icon: AppIconType.check);
            showGameToast(context, 'Third toast — error',
                tone: GameToastTone.error, icon: AppIconType.close);
          },
        ),
      ],
    );
  }
}
