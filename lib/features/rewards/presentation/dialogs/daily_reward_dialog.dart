import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/dialogs/game_dialog.dart';
import '../../../../shared_widgets/dialogs/reward_dialog.dart';
import '../../../game/presentation/booster_names.dart';
import '../../../home/data/mock/player_mock.dart';
import '../../../settings/data/mock/settings_mock.dart';
import '../../../../shared_widgets/icons/app_icon.dart';
import '../../data/mock/daily_reward_mock.dart';
import '../widgets/reward_cell.dart';

/// 7-day reward calendar. The claim flips today to claimed and shows the
/// RewardDialog with the amount (mock, no backend).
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
    if (!ref.read(settingsMockProvider).reduceMotion) {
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
    final state = ref.read(dailyRewardMockProvider);
    final today = state.today;
    if (today == null) return;

    final claimed = ref.read(dailyRewardMockProvider.notifier).claimToday();
    if (claimed == null) return;

    // Credit the mock player state first, then say what it was.
    final entry = claimed.reward;
    final player = ref.read(playerMockProvider.notifier);
    if (entry.coins > 0) player.addCoins(entry.coins);
    switch (entry.kind) {
      case DailyRewardKind.coins:
        break;
      case DailyRewardKind.undo:
        player.addBoosters(BoosterKind.undo, entry.amount);
      case DailyRewardKind.clearDecoys:
        player.addBoosters(BoosterKind.clearDecoys, entry.amount);
      case DailyRewardKind.reveal:
        player.addBoosters(BoosterKind.reveal, entry.amount);
      case DailyRewardKind.chest:
        player.addChests(entry.amount);
    }

    RewardDialog.show(
      context,
      title: context.l10n.rewardDayTitle(today.day),
      amount: _rewardText(context, entry),
      icon: _iconFor(entry.kind),
    );
  }

  String _rewardText(BuildContext context, DailyRewardEntry entry) {
    final l10n = context.l10n;
    return switch (entry.kind) {
      DailyRewardKind.coins => '+${entry.amount}',
      DailyRewardKind.undo => '+${entry.amount} ${boosterName(l10n, BoosterKind.undo)}',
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
    final state = ref.watch(dailyRewardMockProvider);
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
