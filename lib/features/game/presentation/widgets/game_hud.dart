import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared_widgets/buttons/icon_game_button.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/layout/game_top_bar.dart';
import '../../../../shared_widgets/typography/outlined_text.dart';

/// In-game HUD: home, restart, level title, moves pill and optional hearts.
///
/// Built on [GameTopBar] so it keeps the exact spacing of the rest of the kit.
class GameHud extends StatelessWidget {
  const GameHud({
    super.key,
    this.title = 'Level 7',
    this.moves = 24,
    this.hearts,
    this.onHome,
    this.onRestart,
  });

  final String title;
  final int moves;

  /// Optional heart indicator slot on the right.
  final Widget? hearts;

  final VoidCallback? onHome;
  final VoidCallback? onRestart;

  @override
  Widget build(BuildContext context) {
    return GameTopBar(
      leading: [
        IconGameButton(
          icon: AppIconType.home,
          tooltip: 'Home',
          size: 44,
          onPressed: onHome ?? () {},
        ),
        IconGameButton(
          icon: AppIconType.restart,
          tooltip: 'Restart level',
          size: 44,
          onPressed: onRestart ?? () {},
        ),
      ],
      title: title,
      trailing: [
        _MovesPill(moves: moves),
        ?hearts,
      ],
    );
  }
}

class _MovesPill extends StatelessWidget {
  const _MovesPill({required this.moves});

  final int moves;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$moves moves',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.navyLight, AppColors.navy],
            ),
            borderRadius: AppRadii.pillAll,
            border: Border.all(color: AppColors.white, width: 2),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadowMedium,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedText(
                '$moves',
                style: AppTextStyles.number.copyWith(
                  fontSize: 20,
                  color: AppColors.textLight,
                  height: 1.0,
                ),
                strokeWidth: 3,
                shadowColor: AppColors.navy,
                shadowOffset: Offset.zero,
                maxLines: 1,
              ),
              const SizedBox(height: 2),
              Text(
                'MOVES',
                style: AppTextStyles.caption.copyWith(
                  fontSize: 8,
                  letterSpacing: 1.0,
                  color: AppColors.textLight.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
