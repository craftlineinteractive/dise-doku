import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
// The endorsed Android implementation ships with in_app_purchase.
// ignore: depend_on_referenced_packages
import 'package:in_app_purchase_android/billing_client_wrappers.dart'
    show BillingResponse;
// ignore: depend_on_referenced_packages
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import 'product_catalog.dart';
import 'purchase_gateway.dart';
import 'purchase_models.dart';

/// The only file that imports in_app_purchase and its platform packages.
class InAppPurchaseGateway implements PurchaseGateway {
  InAppPurchaseGateway({
    InAppPurchase? iap,
    this.maxLoadAttempts = 3,
    Future<void> Function(Duration)? delay,
    void Function(String)? onWarning,
  }) : _iap = iap ?? InAppPurchase.instance,
       _delay = delay ?? Future<void>.delayed,
       _onWarning = onWarning ?? debugPrint {
    _sub = _iap.purchaseStream.listen(
      _onUpdates,
      onError: (Object error) => _warn('Purchase stream error: $error'),
    );
  }

  final InAppPurchase _iap;
  final int maxLoadAttempts;
  final Future<void> Function(Duration) _delay;
  final void Function(String) _onWarning;

  final StreamController<List<PurchaseRecord>> _controller =
      StreamController<List<PurchaseRecord>>.broadcast();
  final Map<String, PurchaseDetails> _detailsById = {};
  final Map<String, ProductDetails> _productDetailsById = {};
  StreamSubscription<List<PurchaseDetails>>? _sub;
  StoreCatalogResult? _cachedCatalog;
  Set<String> _cachedIds = const {};
  bool _disposed = false;

  void _warn(String message) => _onWarning(message);

  @override
  Stream<List<PurchaseRecord>> get updates => _controller.stream;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _iap.isAvailable();
    } catch (error) {
      _warn('Store availability check failed: $error');
      return false;
    }
  }

  @override
  Future<StoreCatalogResult> loadProducts(Set<String> ids) async {
    if (ids.isEmpty) {
      return const StoreCatalogResult(products: []);
    }
    final cached = _cachedCatalog;
    if (cached != null && _cachedIds.containsAll(ids)) return cached;
    Object? lastError;
    for (var attempt = 0; attempt < maxLoadAttempts; attempt++) {
      if (attempt > 0) {
        await _delay(Duration(seconds: 1 << (attempt - 1)));
      }
      if (!await isAvailable()) {
        lastError = 'Store is not available';
        continue;
      }
      try {
        final response = await _iap.queryProductDetails(ids);
        if (response.error != null) {
          lastError = response.error;
          continue;
        }
        final products = <StoreProduct>[];
        _productDetailsById.clear();
        for (final detail in response.productDetails) {
          final spec = productSpecById(detail.id);
          if (spec == null) continue;
          _productDetailsById[detail.id] = detail;
          products.add(
            StoreProduct(
              spec: spec,
              priceLabel: detail.price,
              rawPrice: detail.rawPrice,
              currencyCode: detail.currencyCode,
            ),
          );
        }
        final result = StoreCatalogResult(
          products: products,
          notFoundIds: response.notFoundIDs.toSet(),
        );
        if (response.notFoundIDs.isEmpty) {
          _cachedCatalog = result;
          _cachedIds = {...ids};
        }
        return result;
      } catch (error) {
        lastError = error;
      }
    }
    return StoreCatalogResult.unavailable(lastError?.toString());
  }

  @override
  Future<bool> buy(ProductSpec spec) async {
    final details = _productDetailsById[spec.id];
    if (details == null) {
      _warn('Product ${spec.id} has no loaded store details.');
      return false;
    }
    try {
      final param = PurchaseParam(productDetails: details);
      if (spec.kind == ProductKind.consumable) {
        // Android needs autoConsume false so consumption waits for our grant.
        // StoreKit asserts autoConsume true; completePurchase finishes it.
        return await _iap.buyConsumable(
          purchaseParam: param,
          autoConsume: !Platform.isAndroid,
        );
      }
      return await _iap.buyNonConsumable(purchaseParam: param);
    } catch (error) {
      _warn('Buy ${spec.id} failed to start: $error');
      return false;
    }
  }

  @override
  Future<void> restore() async {
    await _iap.restorePurchases();
  }

  @override
  Future<void> complete(PurchaseRecord record) async {
    final details = _detailsById[record.purchaseId];
    if (details == null) {
      _warn('No platform details for purchase ${record.purchaseId}.');
      return;
    }
    final spec = productSpecById(record.productId);
    if (spec == null) {
      await _iap.completePurchase(details);
      return;
    }
    if (spec.kind == ProductKind.consumable && Platform.isAndroid) {
      final addition = _iap.getPlatformAddition<
          InAppPurchaseAndroidPlatformAddition>();
      final result = await addition.consumePurchase(details);
      if (result.responseCode != BillingResponse.ok) {
        throw StateError('Consume failed: ${result.responseCode}');
      }
      return;
    }
    await _iap.completePurchase(details);
  }

  void _onUpdates(List<PurchaseDetails> list) {
    if (_disposed) return;
    final records = <PurchaseRecord>[];
    for (final details in list) {
      if (details.purchaseID == null && details.productID.isEmpty) continue;
      final ver = details.verificationData;
      var id = details.purchaseID ?? '';
      if (id.isEmpty) id = ver.serverVerificationData;
      if (id.isEmpty) {
        id = '${details.productID}:${details.transactionDate ?? ''}';
      }
      final record = PurchaseRecord(
        productId: details.productID,
        purchaseId: id,
        transactionDate: details.transactionDate,
        status: _statusOf(details.status),
        verification: PurchaseVerification(
          localVerificationData: ver.localVerificationData,
          serverVerificationData: ver.serverVerificationData,
          source: ver.source,
        ),
        pendingComplete: details.pendingCompletePurchase,
        errorMessage: details.error?.message ?? details.error?.code,
      );
      _detailsById[id] = details;
      records.add(record);
    }
    if (records.isNotEmpty || list.isEmpty) _controller.add(records);
  }

  RecordStatus _statusOf(PurchaseStatus status) => switch (status) {
    PurchaseStatus.pending => RecordStatus.pending,
    PurchaseStatus.purchased => RecordStatus.purchased,
    PurchaseStatus.restored => RecordStatus.restored,
    PurchaseStatus.error => RecordStatus.error,
    PurchaseStatus.canceled => RecordStatus.canceled,
  };

  @override
  void dispose() {
    _disposed = true;
    unawaited(_sub?.cancel());
    unawaited(_controller.close());
  }
}
