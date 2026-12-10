import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../../shared_widgets/icons/coin_shape.dart';
import '../../data/mock/daily_reward_mock.dart';
import 'chest_art.dart';

/// One day in the 7-day calendar: claimed, today (glowing) or locked.
class RewardCell extends StatelessWidget {
  const RewardCell({
    super.key,
    required this.day,
    required this.width,
    this.pulse,
  });

  final DailyRewardDay day;
  final double width;

  /// 0..1 pulse for the "today" glow, shared by the dialog.
  final Animation<double>? pulse;

  @override
  Widget build(BuildContext context) {
    final isToday = day.isToday;
    final isClaimed = day.state == RewardDayState.claimed;

    Widget cell = Container(
      width: width,
      height: 92,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        gradient: isClaimed
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.greenLight, AppColors.green],
              )
            : isToday
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.goldLight, AppColors.gold],
                  )
                : const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.panelGrey, AppColors.cellGrey],
                  ),
        borderRadius: AppRadii.pillAll,
        border: Border.all(
          color: isToday ? AppColors.white : AppColors.white,
          width: isToday ? 4 : 2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            'Day ${day.day}',
            maxLines: 1,
            style: AppTextStyles.caption.copyWith(
              color: isClaimed || isToday
                  ? AppColors.white
                  : AppColors.navy.withValues(alpha: 0.6),
              fontSize: 11,
            ),
          ),
          if (day.isChest)
            const ChestArt(size: 40)
          else
            CoinShape(size: 30),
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
          Opacity(opacity: 0.75, child: cell),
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
        builder: (context, child) {
          final glow = Curves.easeInOut.transform(pulse!.value);
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AppRadii.pillAll,
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.35 + glow * 0.4),
                  blurRadius: 10 + glow * 12,
                  spreadRadius: 1 + glow * 2,
                ),
              ],
            ),
            child: child,
          );
        },
        child: cell,
      );
    }

    return Semantics(
      label: isClaimed
          ? 'Day ${day.day}, claimed'
          : isToday
              ? 'Day ${day.day}, today, ${day.amount} coins'
              : 'Day ${day.day}, locked',
      child: ExcludeSemantics(child: cell),
    );
  }
}
