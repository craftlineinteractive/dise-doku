import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/hearts/domain/heart_rules.dart';
import '../../features/profile/application/economy_service.dart';
import '../../features/profile/application/profile_controller.dart';
import '../../features/profile/domain/booster_kind.dart';
import '../../features/profile/domain/player_profile.dart';
import '../config/game_economy_config.dart';
import '../time/clock_provider.dart';
import 'product_catalog.dart';
import 'purchase_models.dart';

enum GrantResult { granted, alreadyProcessed, saveFailed }

/// Maps one verified purchase to rewards through EconomyService in ONE atomic
/// profile update that also records the purchase id. Idempotent by purchase id.
class PurchaseGrantService {
  PurchaseGrantService(this._ref);

  final Ref _ref;

  bool alreadyProcessed(PlayerProfile profile, String purchaseId) => profile
      .processedPurchaseIds
      .any((item) => item.purchaseId == purchaseId);

  Future<GrantResult> grant(ProductSpec spec, PurchaseRecord record) async {
    final nowUtc = _ref.read(clockProvider).now().toUtc();
    final profile = _ref.read(profileProvider);
    if (alreadyProcessed(profile, record.purchaseId)) {
      return GrantResult.alreadyProcessed;
    }

    final nowMs = nowUtc.millisecondsSinceEpoch;
    var coins = 0;
    var boosters = const <BoosterKind, int>{};
    switch (spec.rewardSpec) {
      case RemoveAdsReward():
        break;
      case CoinsReward(:final amount):
        coins = amount;
      case BoosterBundleReward(:final undo, :final clearDecoys, :final reveal):
        boosters = {
          BoosterKind.undo: undo,
          BoosterKind.clearDecoys: clearDecoys,
          BoosterKind.reveal: reveal,
        };
      case UnlimitedHeartsReward():
        break;
    }

    final economy = _ref.read(economyServiceProvider);
    final result = economy.applyGrant(
      grantId: 'iap-${record.purchaseId}',
      coins: coins,
      boosters: boosters,
      also: (p) {
        var next = p;
        switch (spec.rewardSpec) {
          case RemoveAdsReward():
            next = next.copyWith(adsRemoved: true);
          case CoinsReward():
          case BoosterBundleReward():
            break;
          case UnlimitedHeartsReward(:final duration):
            final current = next.hearts.unlimitedUntilUtc ?? 0;
            final base = current > nowMs ? current : nowMs;
            final until = base + duration.inMilliseconds;
            var hearts = next.hearts.copyWith(unlimitedUntilUtc: until);
            if (hearts.count < GameEconomyConfig.maxHearts &&
                hearts.nextRefillAtUtc == null) {
              hearts = hearts.copyWith(
                nextRefillAtUtc:
                    nowMs +
                    GameEconomyConfig.heartRefillInterval.inMilliseconds,
              );
            }
            next = next.copyWith(hearts: HeartRules.sync(hearts, nowUtc));
        }
        final owned = {...next.entitlementsOwned};
        if (spec.kind == ProductKind.nonConsumable) owned.add(spec.id);
        final history = [
          ...next.processedPurchaseIds,
          ProcessedPurchase(
            purchaseId: record.purchaseId,
            productId: spec.id,
            utcMillis: nowMs,
          ),
        ];
        if (history.length > GameEconomyConfig.processedPurchasesLimit) {
          history.removeRange(
            0,
            history.length - GameEconomyConfig.processedPurchasesLimit,
          );
        }
        return next.copyWith(
          entitlementsOwned: owned,
          processedPurchaseIds: history,
          purchaseCount: next.purchaseCount + 1,
        );
      },
    );
    if (result is AlreadyClaimed) {
      // The economy already has this grant id.
      return GrantResult.alreadyProcessed;
    }
    try {
      await _ref.read(writeQueueProvider).flushChecked();
      return GrantResult.granted;
    } catch (error) {
      // The profile is still in memory but not on disk. Roll the in-memory
      // copy back so a replay in this session grants again rather than
      // completing without a saved grant.
      debugPrint('Purchases: saving the grant failed: $error');
      _ref.read(profileProvider.notifier).commit(profile);
      return GrantResult.saveFailed;
    }
  }
}
