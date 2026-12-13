import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../l10n/locale_override.dart';
import '../buttons/game_button.dart';
import '../icons/app_icon.dart';
import '../icons/heart_shape.dart';
import 'game_dialog.dart';

/// Out-of-lives layout shell: hearts row, countdown slot, refill options.
class NoHeartsDialog extends StatelessWidget {
  const NoHeartsDialog({
    super.key,
    this.title,
    this.hearts = 0,
    this.maxHearts = 5,
    this.timerText,
    this.onWatchAd,
    this.onRefill,
    this.onClose,
    this.refillCost = 50,
  });

  final String? title;
  final int hearts;
  final int maxHearts;
  final String? timerText;
  final VoidCallback? onWatchAd;
  final VoidCallback? onRefill;
  final VoidCallback? onClose;
  final int refillCost;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < maxHearts; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: HeartShape(
                  size: 30,
                  filled: i < hearts,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          timerText ?? context.l10n.noHeartsDefaultTimer,
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        GameButton.watchAd(
          expand: true,
          onPressed: onWatchAd,
        ),
        const SizedBox(height: AppSpacing.md),
        GameButton(
          label: context.l10n.noHeartsRefill(refillCost),
          icon: AppIconType.coinOrStar,
          variant: GameButtonVariant.primary,
          expand: true,
          onPressed: onRefill,
        ),
        const SizedBox(height: AppSpacing.md),
        GameButton(
          label: context.l10n.commonNotNow,
          variant: GameButtonVariant.ghost,
          expand: true,
          onPressed: onClose ?? () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}

/// Convenience launcher for [NoHeartsDialog].
Future<void> showNoHeartsDialog(
  BuildContext context, {
  String? title,
  int hearts = 0,
  int maxHearts = 5,
  String? timerText,
  VoidCallback? onWatchAd,
  VoidCallback? onRefill,
  int refillCost = 50,
}) {
  final heading = title ?? context.l10n.dialogNoHeartsTitle;
  return showGameDialog<void>(
    context,
    title: heading,
    child: NoHeartsDialog(
      title: heading,
      hearts: hearts,
      maxHearts: maxHearts,
      timerText: timerText,
      refillCost: refillCost,
      onWatchAd: onWatchAd == null
          ? null
          : () {
              Navigator.of(context).maybePop();
              onWatchAd();
            },
      onRefill: onRefill == null
          ? null
          : () {
              Navigator.of(context).maybePop();
              onRefill();
            },
      onClose: () => Navigator.of(context).maybePop(),
    ),
  );
}
