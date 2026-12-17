import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/game_economy_config.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/time/clock_provider.dart';
import '../../features/hearts/application/hearts_controller.dart';
import '../../features/hearts/domain/heart_rules.dart';
import '../../features/profile/application/economy_service.dart';
import '../../core/ads/ads_providers.dart';
import '../../core/ads/rewarded_ad_service.dart';
import '../../l10n/locale_override.dart';
import '../buttons/game_button.dart';
import '../feedback/game_toast.dart';
import '../icons/app_icon.dart';
import '../icons/heart_shape.dart';
import '../lottie/game_lottie.dart';
import '../lottie/lottie_cache.dart';
import '../lottie/lottie_role.dart';
import 'game_dialog.dart';

/// Out-of-lives layout shell: hearts row, countdown slot, refill options.
/// Presentational; the live dialog is [showNoHeartsDialog].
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
    this.onUnlimitedHearts,
    this.refillCost = GameEconomyConfig.heartRefillPrice,
  });

  final String? title;
  final int hearts;
  final int maxHearts;
  final String? timerText;
  final VoidCallback? onWatchAd;
  final VoidCallback? onRefill;
  final VoidCallback? onClose;
  final VoidCallback? onUnlimitedHearts;
  final int refillCost;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _HeartsRow(hearts: hearts, maxHearts: maxHearts),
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
        if (onUnlimitedHearts != null) ...[
          const SizedBox(height: AppSpacing.md),
          GameButton(
            label: context.l10n.shopHeartsTitle,
            variant: GameButtonVariant.secondary,
            size: GameButtonSize.small,
            expand: true,
            onPressed: onUnlimitedHearts,
          ),
        ],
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

class _HeartsRow extends StatelessWidget {
  const _HeartsRow({required this.hearts, required this.maxHearts});

  final int hearts;
  final int maxHearts;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < maxHearts; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: HeartShape(size: 30, filled: i < hearts),
          ),
      ],
    );
  }
}

/// Live no-hearts dialog: counts down, refills by rewarded ad or coins, and
/// lets the player start as soon as a heart arrives.
Future<void> showNoHeartsDialog(
  BuildContext context, {
  required int level,
  VoidCallback? onStart,
}) {
  return showGameDialog<void>(
    context,
    title: context.l10n.dialogNoHeartsTitle,
    child: _LiveNoHeartsDialog(level: level, onStart: onStart),
  );
}

class _LiveNoHeartsDialog extends ConsumerStatefulWidget {
  const _LiveNoHeartsDialog({required this.level, this.onStart});

  final int level;
  final VoidCallback? onStart;

  @override
  ConsumerState<_LiveNoHeartsDialog> createState() =>
      _LiveNoHeartsDialogState();
}

class _LiveNoHeartsDialogState extends ConsumerState<_LiveNoHeartsDialog> {
  bool _busy = false;
  int _refillCount = 0;

  @override
  void initState() {
    super.initState();
    ref.read(lottieCacheProvider).preload(const [LottieRole.heartRefill]);
  }

  Future<void> _watchAd() async {
    if (_busy) return;
    _busy = true;
    final ok = await ref
        .read(rewardedAdServiceProvider)
        .showRewarded(RewardPlacement.heartRefill);
    if (!mounted) return;
    _busy = false;
    if (!ok) {
      showGameToast(context, context.l10n.toastAdNotAvailable);
      return;
    }
    final millis = ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;
    ref
        .read(heartsProvider.notifier)
        .addHeart(grantId: 'ad-heart-$millis');
  }

  void _refill() {
    final result = ref.read(economyServiceProvider).refillHeartsWithCoins();
    if (result is InsufficientCoins) {
      showGameToast(context, context.l10n.toastNotEnoughCoins);
    }
  }

  void _start() {
    Navigator.of(context).pop();
    widget.onStart?.call();
  }

  void _openUnlimitedHearts() {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go(
      AppRoutes.shopFor(tab: 'special', product: 'unlimited_hearts_24h'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The ticker rebuilds the countdown once per second while this dialog is
    // on screen, and only in the foreground.
    ref.watch(heartTickerProvider);
    // A heart that arrives while the dialog is open plays heart_refill once.
    ref.listen(heartsProvider, (previous, next) {
      if (previous == null) return;
      final nowUtc = ref.read(clockProvider).now().toUtc();
      final gained = next.count > previous.count ||
          (next.isUnlimitedAt(nowUtc) && !previous.isUnlimitedAt(nowUtc));
      if (gained && mounted) setState(() => _refillCount++);
    });
    final hearts = ref.watch(heartsProvider);
    final now = ref.watch(clockProvider).now().toUtc();
    final unlimited = hearts.isUnlimitedAt(now);
    final canStart = HeartRules.canStartLevel(hearts, widget.level, now);
    final count = unlimited ? GameEconomyConfig.maxHearts : hearts.count;
    final remaining = HeartRules.timeToNext(hearts, now);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            _HeartsRow(hearts: count, maxHearts: GameEconomyConfig.maxHearts),
            if (_refillCount > 0)
              Positioned.fill(
                child: GameLottie(
                  key: ValueKey('no-hearts-refill-$_refillCount'),
                  role: LottieRole.heartRefill,
                  fallbackBuilder: (_) => const SizedBox.shrink(),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          canStart
              ? l10n.noHeartsReady
              : l10n.noHeartsNextIn(
                  HeartRules.formatCountdown(
                    remaining ?? GameEconomyConfig.heartRefillInterval,
                  ),
                ),
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        if (canStart)
          GameButton(
            label: l10n.homePlay,
            expand: true,
            onPressed: _start,
          )
        else ...[
          GameButton.watchAd(expand: true, onPressed: _watchAd),
          const SizedBox(height: AppSpacing.md),
          GameButton(
            label: l10n.noHeartsRefill(GameEconomyConfig.heartRefillPrice),
            icon: AppIconType.coinOrStar,
            variant: GameButtonVariant.primary,
            expand: true,
            onPressed: _refill,
          ),
          const SizedBox(height: AppSpacing.md),
          GameButton(
            label: l10n.shopHeartsTitle,
            variant: GameButtonVariant.secondary,
            size: GameButtonSize.small,
            expand: true,
            onPressed: _openUnlimitedHearts,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        GameButton(
          label: l10n.commonNotNow,
          variant: GameButtonVariant.ghost,
          expand: true,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}
