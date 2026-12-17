import 'product_catalog.dart';
import 'purchase_models.dart';

/// Store abstraction. The only real implementation wraps in_app_purchase;
/// tests and debug use [FakePurchaseGateway].
abstract class PurchaseGateway {
  Future<bool> isAvailable();

  /// Loads catalog details for [ids]. A store error returns an unavailable
  /// result. Missing IDs are listed in [StoreCatalogResult.notFoundIds].
  Future<StoreCatalogResult> loadProducts(Set<String> ids);

  /// Starts a store buy flow. Returns false when the flow could not start.
  Future<bool> buy(ProductSpec spec);

  /// Asks the store to restore non-consumable purchases.
  Future<void> restore();

  /// Acknowledges/finishes or consumes the purchase after the grant is saved.
  Future<void> complete(PurchaseRecord record);

  Stream<List<PurchaseRecord>> get updates;

  void dispose();
}
