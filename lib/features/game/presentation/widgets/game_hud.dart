import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared_widgets/buttons/icon_game_button.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/layout/game_top_bar.dart';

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

  /// Moves left, or null for a level with unlimited moves.
  final int? moves;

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

  /// Null means unlimited: the pill shows an infinity sign.
  final int? moves;

  @override
  Widget build(BuildContext context) {
    final label = moves == null ? 'unlimited moves' : '$moves moves';
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: const BoxDecoration(
            color: AppColors.navy,
            borderRadius: AppRadii.pillAll,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                moves == null ? '∞' : '$moves',
                maxLines: 1,
                style: AppTextStyles.number.copyWith(
                  fontSize: 20,
                  color: AppColors.textLight,
                  height: 1.0,
                ),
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
