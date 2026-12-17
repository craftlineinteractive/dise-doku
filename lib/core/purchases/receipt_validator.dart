import 'product_catalog.dart';
import 'purchase_models.dart';

/// Checks a store purchase record before a grant.
///
/// LIMIT: local validation only checks that the product is in our catalog.
/// It can be bypassed on rooted or jailbroken devices. Replace
/// [LocalReceiptValidator] with a server validator before relying on this for
/// high-value purchases.
abstract interface class ReceiptValidator {
  Future<bool> verify(PurchaseRecord record);
}

class LocalReceiptValidator implements ReceiptValidator {
  const LocalReceiptValidator();

  @override
  Future<bool> verify(PurchaseRecord record) async {
    if (productSpecById(record.productId) == null) return false;
    if (record.purchaseId.isEmpty) return false;
    // Server validator hook: POST record.verification to your backend and
    // check the store response here when a backend exists.
    return true;
  }
}
