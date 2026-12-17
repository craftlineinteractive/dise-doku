import 'package:equatable/equatable.dart';

import 'product_catalog.dart';

/// A product with the store's localized price. The UI shows [priceLabel].
class StoreProduct extends Equatable {
  const StoreProduct({
    required this.spec,
    required this.priceLabel,
    required this.rawPrice,
    required this.currencyCode,
  });

  final ProductSpec spec;
  final String priceLabel;
  final double rawPrice;
  final String currencyCode;

  @override
  List<Object?> get props => [spec.id, priceLabel, rawPrice, currencyCode];
}

/// Result of one product query.
class StoreCatalogResult extends Equatable {
  const StoreCatalogResult({
    this.products = const [],
    this.notFoundIds = const {},
    this.unavailable = false,
    this.reason,
  });

  const StoreCatalogResult.unavailable([this.reason])
    : products = const [],
      notFoundIds = const {},
      unavailable = true;

  final List<StoreProduct> products;
  final Set<String> notFoundIds;
  final bool unavailable;
  final String? reason;

  StoreProduct? productFor(String id) {
    for (final product in products) {
      if (product.spec.id == id) return product;
    }
    return null;
  }

  @override
  List<Object?> get props => [products, notFoundIds, unavailable, reason];
}

/// One completed purchase recorded in the profile (last 200 kept).
class ProcessedPurchase extends Equatable {
  const ProcessedPurchase({
    required this.purchaseId,
    required this.productId,
    required this.utcMillis,
  });

  final String purchaseId;
  final String productId;
  final int utcMillis;

  Map<String, Object?> toJson() => {
    'id': purchaseId,
    'productId': productId,
    'utcMillis': utcMillis,
  };

  static ProcessedPurchase? fromJson(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    final productId = value['productId'];
    if (id is! String || id.isEmpty || productId is! String) return null;
    final millis = value['utcMillis'];
    return ProcessedPurchase(
      purchaseId: id,
      productId: productId,
      utcMillis: millis is int ? millis : 0,
    );
  }

  @override
  List<Object?> get props => [purchaseId, productId, utcMillis];
}

class PurchaseVerification extends Equatable {
  const PurchaseVerification({
    required this.localVerificationData,
    required this.serverVerificationData,
    required this.source,
  });

  final String localVerificationData;
  final String serverVerificationData;
  final String source;

  @override
  List<Object?> get props => [
    localVerificationData,
    serverVerificationData,
    source,
  ];
}

enum RecordStatus { pending, purchased, restored, error, canceled }

/// Store-neutral purchase record converted from platform `PurchaseDetails`.
class PurchaseRecord extends Equatable {
  const PurchaseRecord({
    required this.productId,
    required this.purchaseId,
    required this.transactionDate,
    required this.status,
    required this.verification,
    this.pendingComplete = false,
    this.errorMessage,
  });

  final String productId;
  final String purchaseId;
  final String? transactionDate;
  final RecordStatus status;
  final PurchaseVerification verification;
  final bool pendingComplete;
  final String? errorMessage;

  PurchaseRecord copyWith({
    String? productId,
    String? purchaseId,
    String? transactionDate,
    RecordStatus? status,
    PurchaseVerification? verification,
    bool? pendingComplete,
    String? errorMessage,
  }) => PurchaseRecord(
    productId: productId ?? this.productId,
    purchaseId: purchaseId ?? this.purchaseId,
    transactionDate: transactionDate ?? this.transactionDate,
    status: status ?? this.status,
    verification: verification ?? this.verification,
    pendingComplete: pendingComplete ?? this.pendingComplete,
    errorMessage: errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    productId,
    purchaseId,
    transactionDate,
    status,
    verification,
    pendingComplete,
    errorMessage,
  ];
}

/// Incoming event from a gateway, normalized for the service.
sealed class PurchaseEvent {
  const PurchaseEvent();

  static PurchaseEvent fromRecord(PurchaseRecord record) =>
      switch (record.status) {
        RecordStatus.pending => PurchasePending(record),
        RecordStatus.purchased => PurchasePurchased(record),
        RecordStatus.restored => PurchaseRestored(record),
        RecordStatus.canceled => PurchaseCanceled(record),
        RecordStatus.error => PurchaseFailed(
          record.errorMessage ?? 'Purchase failed',
          record: record,
        ),
      };
}

final class PurchasePurchased extends PurchaseEvent {
  const PurchasePurchased(this.record);
  final PurchaseRecord record;
}

final class PurchaseRestored extends PurchaseEvent {
  const PurchaseRestored(this.record);
  final PurchaseRecord record;
}

final class PurchasePending extends PurchaseEvent {
  const PurchasePending(this.record);
  final PurchaseRecord record;
}

final class PurchaseCanceled extends PurchaseEvent {
  const PurchaseCanceled(this.record);
  final PurchaseRecord record;
}

final class PurchaseFailed extends PurchaseEvent {
  const PurchaseFailed(this.reason, {this.record});
  final String reason;
  final PurchaseRecord? record;
}

final class PurchaseVerified extends PurchaseEvent {
  const PurchaseVerified(this.record);
  final PurchaseRecord record;
}

/// Service result for the UI. The shop controller turns these into toasts,
/// pending flags and reward dialogs.
sealed class PurchaseOutcome {
  const PurchaseOutcome();
}

final class PurchaseGranted extends PurchaseOutcome {
  const PurchaseGranted(this.spec, {this.restored = false});
  final ProductSpec spec;
  final bool restored;
}

final class PurchaseAlreadyProcessed extends PurchaseOutcome {
  const PurchaseAlreadyProcessed(this.spec);
  final ProductSpec spec;
}

final class PurchasePendingOutcome extends PurchaseOutcome {
  const PurchasePendingOutcome(this.spec);
  final ProductSpec spec;
}

final class PurchaseCanceledOutcome extends PurchaseOutcome {
  const PurchaseCanceledOutcome();
}

final class PurchaseFailedOutcome extends PurchaseOutcome {
  const PurchaseFailedOutcome(this.reason);
  final String reason;
}

final class PurchaseVerifyFailedOutcome extends PurchaseOutcome {
  const PurchaseVerifyFailedOutcome(this.spec);
  final ProductSpec spec;
}

final class PurchaseSaveFailedOutcome extends PurchaseOutcome {
  const PurchaseSaveFailedOutcome(this.spec);
  final ProductSpec spec;
}

final class PurchaseIgnoredOutcome extends PurchaseOutcome {
  const PurchaseIgnoredOutcome(this.productId);
  final String productId;
}

final class PurchaseRestoreCompleted extends PurchaseOutcome {
  const PurchaseRestoreCompleted(this.restoredCount, {this.unavailable = false});
  final int restoredCount;
  final bool unavailable;
}

enum RestoreResult { restored, nothing, unavailable, failed }
