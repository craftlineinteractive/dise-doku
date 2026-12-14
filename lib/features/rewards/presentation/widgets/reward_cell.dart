import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/icons/coin_shape.dart';
import '../../data/mock/daily_reward_mock.dart';
import 'chest_art.dart';

/// One day in the 7-day calendar: claimed, today or locked.
///
/// Flat fills only. "Today" is the gold tile; the pulse only changes its
/// scale, never a glow.
class RewardCell extends StatelessWidget {
  const RewardCell({
    super.key,
    required this.day,
    required this.width,
    this.pulse,
  });

  final DailyRewardDay day;
  final double width;

  /// 0..1 pulse for the "today" tile, shared by the dialog.
  final Animation<double>? pulse;

  AppIconType _iconFor(DailyRewardKind kind) => switch (kind) {
    DailyRewardKind.undo => AppIconType.undo,
    DailyRewardKind.clearDecoys => AppIconType.trash,
    DailyRewardKind.reveal => AppIconType.eye,
    DailyRewardKind.coins || DailyRewardKind.chest => AppIconType.gift,
  };

  @override
  Widget build(BuildContext context) {
    final isToday = day.isToday;
    final isClaimed = day.state == RewardDayState.claimed;

    Widget cell = Container(
      width: width,
      height: 88,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: isClaimed
            ? AppColors.green
            : isToday
                ? AppColors.gold
                : AppColors.panelGrey,
        borderRadius: AppRadii.pillAll,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            context.l10n.rewardDay(day.day),
            maxLines: 1,
            style: AppTextStyles.caption.copyWith(
              color: isClaimed || isToday
                  ? AppColors.white
                  : AppColors.navy.withValues(alpha: 0.6),
              fontSize: 11,
            ),
          ),
          if (day.isChest)
            const ChestArt(size: 38)
          else if (day.reward.kind == DailyRewardKind.coins)
            // Cream coins keep contrast on the green and gold tiles.
            CoinShape(
              size: 28,
              color: isClaimed || isToday
                  ? AppColors.cream
                  : AppColors.gold,
            )
          else
            AppIcon(
              _iconFor(day.reward.kind),
              size: 26,
              color: isClaimed || isToday
                  ? AppColors.cream
                  : AppColors.navy,
            ),
          Text(
            isClaimed ? '✓' : '${day.amount}',
            maxLines: 1,
            style: AppTextStyles.numberSmall.copyWith(
              fontSize: 14,
              color: isClaimed
                  ? AppColors.white
                  : AppColors.navy.withValues(alpha: isToday ? 1 : 0.6),
            ),
          ),
        ],
      ),
    );

    if (day.state == RewardDayState.locked) {
      cell = Stack(
        children: [
          Opacity(opacity: 0.8, child: cell),
          Positioned.fill(
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: AppColors.navy,
                  shape: BoxShape.circle,
                ),
                child: const AppIcon(
                  AppIconType.lock,
                  size: 16,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (isToday && pulse != null) {
      cell = AnimatedBuilder(
        animation: pulse!,
        builder: (context, child) => Transform.scale(
          scale: 1 + 0.03 * Curves.easeInOut.transform(pulse!.value),
          child: child,
        ),
        child: cell,
      );
    }

    return Semantics(
      label: isClaimed
          ? context.l10n.rewardDayClaimed(day.day)
          : isToday
          ? context.l10n.rewardDayToday(day.day, day.amount)
          : context.l10n.rewardDayLocked(day.day),
      child: ExcludeSemantics(child: cell),
    );
  }
}
