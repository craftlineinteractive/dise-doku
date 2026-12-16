import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/feedback/app_game_events.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/dialogs/game_dialog.dart';
import '../../../../shared_widgets/dialogs/reward_dialog.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../../game/presentation/booster_names.dart';
import '../../../profile/domain/booster_kind.dart';
import '../../../settings/application/settings_controller.dart';
import '../../application/daily_reward_controller.dart';
import '../../domain/daily_reward_table.dart';
import '../widgets/reward_cell.dart';

/// 7-day reward calendar driven by the real claim date and streak.
class DailyRewardDialog extends ConsumerStatefulWidget {
  const DailyRewardDialog({super.key});

  @override
  ConsumerState<DailyRewardDialog> createState() => _DailyRewardDialogState();
}

class _DailyRewardDialogState extends ConsumerState<DailyRewardDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (!ref.read(settingsProvider).reduceMotion) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse.value = 0.5;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _claim() {
    final claimed = ref.read(dailyRewardProvider.notifier).claim();
    if (claimed == null) return;
    final includesCoins = claimed.reward.coins > 0;
    ref.read(gameEventsProvider).rewardClaimed(includesCoins: includesCoins);
    if (includesCoins) ref.read(gameEventsProvider).coinsEarned();
    RewardDialog.show(
      context,
      title: context.l10n.rewardDayTitle(claimed.day),
      amount: _rewardText(context, claimed.reward),
      icon: _iconFor(claimed.reward.kind),
      coinBurst: includesCoins,
    );
  }

  String _rewardText(BuildContext context, DailyRewardEntry entry) {
    final l10n = context.l10n;
    return switch (entry.kind) {
      DailyRewardKind.coins => '+${entry.amount}',
      DailyRewardKind.undo =>
        '+${entry.amount} ${boosterName(l10n, BoosterKind.undo)}',
      DailyRewardKind.clearDecoys =>
        '+${entry.amount} ${boosterName(l10n, BoosterKind.clearDecoys)}',
      DailyRewardKind.reveal =>
        '+${entry.amount} ${boosterName(l10n, BoosterKind.reveal)}',
      DailyRewardKind.chest => '+${entry.amount} ${l10n.featureChest}',
    };
  }

  AppIconType _iconFor(DailyRewardKind kind) => switch (kind) {
    DailyRewardKind.coins => AppIconType.coinOrStar,
    DailyRewardKind.undo => AppIconType.undo,
    DailyRewardKind.clearDecoys => AppIconType.trash,
    DailyRewardKind.reveal => AppIconType.eye,
    DailyRewardKind.chest => AppIconType.gift,
  };

  String _claimLabel(DailyRewardDay today) {
    if (today.reward.kind == DailyRewardKind.coins) {
      return context.l10n.rewardClaim(today.amount);
    }
    return context.l10n.rewardClaimReward;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dailyRewardProvider);
    final today = state.today;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.l10n.rewardDailyIntro,
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(
            color: AppColors.navy.withValues(alpha: 0.75),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = AppSpacing.sm;
            final cellWidth = (constraints.maxWidth - gap * 3) / 4;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final day in state.days)
                  RewardCell(day: day, width: cellWidth, pulse: _pulse),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        GameButton(
          label: today == null
              ? context.l10n.rewardComeBack
              : _claimLabel(today),
          variant: GameButtonVariant.gold,
          expand: true,
          isDisabled: today == null,
          onPressed: today == null ? null : _claim,
        ),
      ],
    );
  }
}

/// Opens the daily reward calendar in the standard game dialog.
Future<void> showDailyRewardDialog(BuildContext context) {
  return showGameDialog<void>(
    context,
    title: context.l10n.rewardDailyTitle,
    child: const DailyRewardDialog(),
  );
}
