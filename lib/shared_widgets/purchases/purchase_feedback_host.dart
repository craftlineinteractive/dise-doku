import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/purchases/product_catalog.dart';
import '../../core/purchases/purchase_models.dart';
import '../../core/purchases/purchase_providers.dart';
import '../../l10n/locale_override.dart';
import '../dialogs/reward_dialog.dart';
import '../feedback/game_toast.dart';
import '../icons/app_icon.dart';

/// Listens to purchase outcomes for the whole app and shows the reward dialog
/// or toast. Lives above the navigator and uses [navigatorKey] to present.
class PurchaseFeedbackHost extends ConsumerStatefulWidget {
  const PurchaseFeedbackHost({super.key, required this.navigatorKey});

  final GlobalKey<NavigatorState> navigatorKey;

  @override
  ConsumerState<PurchaseFeedbackHost> createState() =>
      _PurchaseFeedbackHostState();
}

class _PurchaseFeedbackHostState extends ConsumerState<PurchaseFeedbackHost> {
  StreamSubscription<PurchaseOutcome>? _sub;
  bool _presenting = false;
  final List<PurchaseOutcome> _queue = [];

  @override
  void initState() {
    super.initState();
    final service = ref.read(purchaseServiceProvider);
    unawaited(service.start());
    _sub = service.outcomes.listen(_enqueueOutcome);
  }

  void _enqueueOutcome(PurchaseOutcome outcome) {
    if (!mounted) return;
    _queue.add(outcome);
    if (!_presenting) unawaited(_drain());
  }

  Future<void> _drain() async {
    _presenting = true;
    while (_queue.isNotEmpty && mounted) {
      final outcome = _queue.removeAt(0);
      await _present(outcome);
    }
    _presenting = false;
  }

  /// The navigator context sits above its overlay, so the toast queue gets
  /// the overlay state directly instead of looking it up from that context.
  Future<void> _showToast(
    String message, {
    required GameToastTone tone,
    AppIconType? icon,
  }) {
    final overlay = widget.navigatorKey.currentState?.overlay;
    if (overlay == null) return Future<void>.value();
    return GameToastQueue.instance.enqueue(
      overlay,
      message: message,
      tone: tone,
      icon: icon,
    );
  }

  Future<void> _present(PurchaseOutcome outcome) async {
    if (!mounted) return;
    final context = widget.navigatorKey.currentContext;
    if (context == null) return;
    final l10n = context.l10n;
    switch (outcome) {
      case PurchaseGranted(:final spec):
        await _presentGrant(context, spec);
      case PurchaseFailedOutcome(:final reason):
        debugPrint('Purchases: failed: $reason');
        await _showToast(
          l10n.shopPurchaseFailed,
          tone: GameToastTone.error,
        );
      case PurchaseSaveFailedOutcome():
        await _showToast(
          l10n.shopPurchaseSaveFailed,
          tone: GameToastTone.error,
        );
      case PurchaseVerifyFailedOutcome():
        await _showToast(
          l10n.shopPurchaseVerifyFailed,
          tone: GameToastTone.error,
        );
      case PurchaseAlreadyProcessed():
      case PurchaseCanceledOutcome():
      case PurchasePendingOutcome():
      case PurchaseIgnoredOutcome():
      case PurchaseRestoreCompleted():
        break;
    }
  }

  Future<void> _presentGrant(
    BuildContext context,
    ProductSpec spec,
  ) async {
    final l10n = context.l10n;
    switch (spec.rewardSpec) {
      case CoinsReward(:final amount):
        await RewardDialog.show(
          context,
          title: l10n.shopRewardTitle,
          amount: l10n.shopRewardCoins(amount.toString()),
          coinBurst: true,
          claimLabel: l10n.shopRewardClaim,
        );
      case BoosterBundleReward(:final undo, :final clearDecoys, :final reveal):
        await RewardDialog.show(
          context,
          title: l10n.shopBoosterBundleTitle,
          amount: l10n.shopBoosterRewardAmount(
            undo.toString(),
            clearDecoys.toString(),
            reveal.toString(),
          ),
          icon: AppIconType.undo,
          claimLabel: l10n.shopRewardClaim,
        );
      case RemoveAdsReward():
        await _showToast(
          l10n.shopNoAdsActive,
          tone: GameToastTone.success,
          icon: AppIconType.check,
        );
      case UnlimitedHeartsReward():
        await _showToast(
          l10n.shopUnlimitedHeartsActive,
          tone: GameToastTone.success,
          icon: AppIconType.heart,
        );
    }
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
