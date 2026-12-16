import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ads/ads_providers.dart';
import '../../../../core/ads/rewarded_ad_service.dart';
import '../../../../core/config/game_economy_config.dart';
import '../../../../core/time/clock_provider.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/locale_override.dart';
import '../../../../shared_widgets/buttons/game_button.dart';
import '../../../../shared_widgets/dialogs/game_dialog.dart';
import '../../../../shared_widgets/feedback/game_toast.dart';
import '../../../profile/application/economy_service.dart';
import '../../../profile/domain/booster_kind.dart';
import '../booster_names.dart';

/// Shown when a booster tap finds 0 left: watch an ad for +1, buy one with
/// coins, or close. A failed buy keeps the dialog open and shows a toast.
Future<void> showBoosterEmptyDialog(
  BuildContext context, {
  required BoosterKind kind,
  VoidCallback? onAcquired,
}) {
  final l10n = context.l10n;
  final booster = boosterName(l10n, kind);
  final price = switch (kind) {
    BoosterKind.undo => GameEconomyConfig.priceUndo,
    BoosterKind.clearDecoys => GameEconomyConfig.priceClearDecoys,
    BoosterKind.reveal => GameEconomyConfig.priceReveal,
    BoosterKind.hint => 0,
  };
  return showGameDialog<void>(
    context,
    title: l10n.dialogBoosterEmptyTitle(booster),
    child: _BoosterEmptyBody(
      kind: kind,
      booster: booster,
      price: price,
      onAcquired: onAcquired,
    ),
  );
}

class _BoosterEmptyBody extends ConsumerStatefulWidget {
  const _BoosterEmptyBody({
    required this.kind,
    required this.booster,
    required this.price,
    this.onAcquired,
  });

  final BoosterKind kind;
  final String booster;
  final int price;
  final VoidCallback? onAcquired;

  @override
  ConsumerState<_BoosterEmptyBody> createState() => _BoosterEmptyBodyState();
}

class _BoosterEmptyBodyState extends ConsumerState<_BoosterEmptyBody> {
  bool _busy = false;

  Future<void> _watchAd() async {
    if (_busy) return;
    _busy = true;
    final ok = await ref
        .read(rewardedAdServiceProvider)
        .showRewarded(RewardPlacement.boosterRefill);
    if (!mounted) return;
    if (!ok) {
      _busy = false;
      showGameToast(context, context.l10n.toastAdNotAvailable);
      return;
    }
    final millis = ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;
    ref
        .read(economyServiceProvider)
        .addBooster(
          widget.kind,
          1,
          grantId: 'ad-boost-${widget.kind.name}-$millis',
        );
    Navigator.of(context).pop();
    widget.onAcquired?.call();
  }

  void _buy() {
    if (_busy) return;
    final result = ref.read(economyServiceProvider).buyBooster(widget.kind);
    switch (result) {
      case Success():
        Navigator.of(context).pop();
        widget.onAcquired?.call();
      case InsufficientCoins():
        showGameToast(context, context.l10n.toastNotEnoughCoins);
      case LimitReached():
      case AlreadyClaimed():
        showGameToast(context, context.l10n.toastNotEnoughCoins);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.dialogBoosterEmptyBody(widget.booster),
          textAlign: TextAlign.center,
          style: AppTextStyles.body,
        ),
        const SizedBox(height: AppSpacing.xl),
        GameButton(
          label: l10n.buttonWatchAdPlusOne,
          variant: GameButtonVariant.gold,
          expand: true,
          onPressed: _watchAd,
        ),
        const SizedBox(height: AppSpacing.sm),
        GameButton(
          label: l10n.buttonBuyCoins(widget.price),
          expand: true,
          onPressed: _buy,
        ),
        const SizedBox(height: AppSpacing.sm),
        GameButton(
          label: l10n.commonClose,
          variant: GameButtonVariant.ghost,
          size: GameButtonSize.small,
          expand: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
