import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_game_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/buttons/icon_game_button.dart';
import '../../../../shared_widgets/dialogs/game_dialog.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/indicators/heart_indicator.dart';
import '../../../../shared_widgets/lottie/game_lottie.dart';
import '../../../../shared_widgets/lottie/lottie_role.dart';
import '../widgets/dice_widget.dart';

/// Out of moves: sad die, hearts left (with a break animation) and the retry,
/// extra-moves and home actions. Fits a 360x640 phone with the banner.
class LoseDialog extends StatefulWidget {
  const LoseDialog({
    super.key,
    required this.hearts,
    required this.maxHearts,
    this.heartLost = false,
    this.onRetry,
    this.onWatchAd,
    this.onHome,
  });

  final int hearts;
  final int maxHearts;

  /// True only when this loss consumed a heart (levels 11 and up).
  final bool heartLost;
  final VoidCallback? onRetry;
  final VoidCallback? onWatchAd;
  final VoidCallback? onHome;

  static Future<void> show(
    BuildContext context, {
    required int hearts,
    required int maxHearts,
    bool heartLost = false,
    VoidCallback? onRetry,
    VoidCallback? onWatchAd,
    VoidCallback? onHome,
  }) {
    return showGameDialog<void>(
      context,
      title: context.l10n.dialogLoseTitle,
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
            heartLost: heartLost,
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
          // The die is cream; a flat grey tile keeps it readable on the panel.
          child: Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: GameColors.cellFlat,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Center(
              child: Transform.rotate(
                angle: -0.18,
                child: const DiceWidget(value: 1, size: 56),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Stack(
          alignment: Alignment.center,
          children: [
            HeartIndicator(
              count: widget.hearts,
              max: widget.maxHearts,
              controller: _hearts,
              size: 22,
              timerText: context.l10n.homeNextHeartIn('12:34'),
            ),
            if (widget.heartLost)
              Positioned.fill(
                child: GameLottie(
                  key: const ValueKey('lose-heart-break'),
                  role: LottieRole.heartBreak,
                  fallbackBuilder: (_) => const SizedBox.shrink(),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        GameButton(
          label: context.l10n.loseRetry,
          expand: true,
          onPressed: widget.onRetry,
        ),
        const SizedBox(height: AppSpacing.sm),
        GameButton(
          label: context.l10n.loseExtraMoves,
          icon: AppIconType.play,
          variant: GameButtonVariant.gold,
          expand: true,
          semanticLabel: context.l10n.loseExtraMovesSemantics,
          onPressed: widget.onWatchAd,
        ),
        const SizedBox(height: AppSpacing.sm),
        IconGameButton(
          icon: AppIconType.home,
          tooltip: context.l10n.commonHome,
          onPressed: widget.onHome ?? () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}
