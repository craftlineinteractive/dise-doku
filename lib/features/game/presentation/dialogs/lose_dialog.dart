import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/dialogs/game_dialog.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/indicators/heart_indicator.dart';
import '../../../../shared_widgets/typography/outlined_text.dart';
import '../widgets/dice_widget.dart';

/// Out of moves: sad die, hearts left (with a break animation) and the retry,
/// extra-moves and home actions.
class LoseDialog extends StatefulWidget {
  const LoseDialog({
    super.key,
    required this.hearts,
    required this.maxHearts,
    this.onRetry,
    this.onWatchAd,
    this.onHome,
  });

  final int hearts;
  final int maxHearts;
  final VoidCallback? onRetry;
  final VoidCallback? onWatchAd;
  final VoidCallback? onHome;

  static Future<void> show(
    BuildContext context, {
    required int hearts,
    required int maxHearts,
    VoidCallback? onRetry,
    VoidCallback? onWatchAd,
    VoidCallback? onHome,
  }) {
    return showGameDialog<void>(
      context,
      title: 'Out of moves',
      ribbonColor: AppColors.redLip,
      dismissible: false,
      showCloseButton: false,
      child: Builder(
        builder: (dialogContext) {
          void close(VoidCallback? callback) {
            Navigator.of(dialogContext).pop();
            callback?.call();
          }

          return LoseDialog(
            hearts: hearts,
            maxHearts: maxHearts,
            onRetry: () => close(onRetry),
            onWatchAd: () => close(onWatchAd),
            onHome: () => close(onHome),
          );
        },
      ),
    );
  }

  @override
  State<LoseDialog> createState() => _LoseDialogState();
}

class _LoseDialogState extends State<LoseDialog> {
  final HeartIndicatorController _hearts = HeartIndicatorController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _hearts.breakHeart();
    });
  }

  @override
  void dispose() {
    _hearts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Transform.rotate(
                angle: -0.18,
                child: const DiceWidget(value: 1, size: 72),
              ),
              Positioned(
                right: 34,
                top: 40,
                child: Container(
                  width: 10,
                  height: 14,
                  decoration: BoxDecoration(
                    color: AppColors.blueLight,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(8),
                      bottomRight: Radius.circular(8),
                      topLeft: Radius.circular(8),
                    ),
                    border: Border.all(color: AppColors.blueLip, width: 2),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlinedText(
          'OUT OF MOVES',
          style: AppTextStyles.sectionTitle.copyWith(
            color: AppColors.red,
          ),
          strokeColor: AppColors.navy,
          strokeWidth: 3,
          maxLines: 1,
        ),
        const SizedBox(height: AppSpacing.md),
        HeartIndicator(
          count: widget.hearts,
          max: widget.maxHearts,
          controller: _hearts,
          size: 24,
          timerText: 'Next heart in 12:34',
        ),
        const SizedBox(height: AppSpacing.lg),
        GameButton(
          label: 'Retry · 1 heart',
          expand: true,
          onPressed: widget.onRetry,
        ),
        const SizedBox(height: AppSpacing.sm),
        GameButton(
          label: '+3 moves · Watch ad',
          icon: AppIconType.play,
          variant: GameButtonVariant.gold,
          expand: true,
          semanticLabel: 'Get three extra moves with a rewarded ad',
          onPressed: widget.onWatchAd,
        ),
        const SizedBox(height: AppSpacing.sm),
        GameButton(
          label: 'Home',
          variant: GameButtonVariant.ghost,
          size: GameButtonSize.small,
          expand: true,
          onPressed: widget.onHome,
        ),
      ],
    );
  }
}
