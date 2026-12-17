import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/profile/application/profile_controller.dart';
import '../feedback/app_game_events.dart';
import 'fake_purchase_gateway.dart';
import 'in_app_purchase_gateway.dart';
import 'product_catalog.dart';
import 'purchase_gateway.dart';
import 'purchase_grant_service.dart';
import 'purchase_mode.dart';
import 'purchase_models.dart';
import 'purchase_service.dart';
import 'receipt_validator.dart';

/// `--dart-define=PURCHASE_MODE=fake|store`; debug defaults to fake, release
/// defaults to store. Release can never run fake mode.
final Provider<PurchaseMode> purchaseModeProvider = Provider<PurchaseMode>((ref) {
  return PurchaseMode.fromDefine(
    const String.fromEnvironment('PURCHASE_MODE'),
    release: kReleaseMode,
  );
});

final Provider<PurchaseGateway> purchaseGatewayProvider =
    Provider<PurchaseGateway>((ref) {
      final mode = ref.watch(purchaseModeProvider);
      final PurchaseGateway gateway;
      if (mode == PurchaseMode.fake) {
        gateway = FakePurchaseGateway(store: ref.watch(storeProvider));
      } else {
        gateway = InAppPurchaseGateway(onWarning: debugPrint);
      }
      ref.onDispose(gateway.dispose);
      return gateway;
    });

final Provider<ReceiptValidator> receiptValidatorProvider =
    Provider<ReceiptValidator>((ref) => const LocalReceiptValidator());

final Provider<PurchaseGrantService> purchaseGrantServiceProvider =
    Provider<PurchaseGrantService>((ref) => PurchaseGrantService(ref));

final Provider<PurchaseService> purchaseServiceProvider =
    Provider<PurchaseService>((ref) {
      final service = PurchaseService(
        ref: ref,
        gateway: ref.watch(purchaseGatewayProvider),
        validator: ref.watch(receiptValidatorProvider),
        grants: ref.watch(purchaseGrantServiceProvider),
        events: ref.watch(gameEventsProvider),
      );
      ref.onDispose(service.dispose);
      return service;
    });

/// Store catalog for the shop. Cached by the real gateway once per session;
/// [StoreProductsNotifier.retry] reloads after an unavailable state.
class StoreProductsNotifier extends AsyncNotifier<StoreCatalogResult> {
  @override
  Future<StoreCatalogResult> build() => _load();

  Future<StoreCatalogResult> _load() async {
    final gateway = ref.read(purchaseGatewayProvider);
    if (!await gateway.isAvailable()) {
      return const StoreCatalogResult.unavailable('Store is not available');
    }
    return gateway.loadProducts(kProductIds);
  }

  Future<void> retry() async {
    state = const AsyncLoading<StoreCatalogResult>();
    state = await AsyncValue.guard(_load);
  }
}

final AsyncNotifierProvider<StoreProductsNotifier, StoreCatalogResult>
storeProductsProvider =
    AsyncNotifierProvider<StoreProductsNotifier, StoreCatalogResult>(
      StoreProductsNotifier.new,
    );

/// Owned non-consumable product ids, with `remove_ads` mirroring the single
/// `adsRemoved` flag that AdsGate reads.
final Provider<Set<String>> ownedEntitlementsProvider = Provider<Set<String>>((
  ref,
) {
  final profile = ref.watch(profileProvider);
  return {
    ...profile.entitlementsOwned,
    if (profile.adsRemoved) 'remove_ads',
  };
});
