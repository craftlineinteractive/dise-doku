import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/indicators/star_rating.dart';
import '../../../rewards/presentation/widgets/chest_art.dart';

/// Flat sheet shown when tapping a completed or current map node:
/// big level title, best stars, chest note on chest levels and one big Play.
class LevelStartSheet extends StatelessWidget {
  const LevelStartSheet({
    super.key,
    required this.level,
    required this.stars,
    required this.isChestLevel,
    required this.onPlay,
  });

  final int level;
  final int stars;
  final bool isChestLevel;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.l10n.commonLevelTitle(level),
          key: const ValueKey<String>('map-sheet-level'),
          textAlign: TextAlign.center,
          style: AppTextStyles.titleLarge.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: AppSpacing.md),
        StarRating(value: stars.clamp(0, 3), size: 40),
        if (isChestLevel) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ChestArt(size: 34),
              const SizedBox(width: AppSpacing.sm),
              Text(
                context.l10n.chestTitle,
                key: const ValueKey<String>('map-sheet-chest'),
                style: AppTextStyles.body.copyWith(color: AppColors.textDark),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        GameButton(
          key: const ValueKey<String>('map-sheet-play'),
          label: context.l10n.mapPlay,
          size: GameButtonSize.large,
          expand: true,
          onPressed: onPlay,
        ),
      ],
    );
  }
}
