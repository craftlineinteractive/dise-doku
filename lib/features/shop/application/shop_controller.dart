import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/purchases/product_catalog.dart';
import '../../../../core/purchases/purchase_models.dart';
import '../../../../core/purchases/purchase_providers.dart';
import '../../../../core/purchases/purchase_service.dart';

enum ShopStatus { loading, ready, storeUnavailable, error }

class ShopState extends Equatable {
  const ShopState({
    this.status = ShopStatus.loading,
    this.products = const {},
    this.notFoundIds = const {},
    this.buyingProductId,
    this.pendingProductIds = const {},
    this.restoring = false,
    this.errorMessage,
  });

  final ShopStatus status;
  final Map<String, StoreProduct> products;
  final Set<String> notFoundIds;
  final String? buyingProductId;
  final Set<String> pendingProductIds;
  final bool restoring;
  final String? errorMessage;

  static const Object _unset = Object();

  ShopState copyWith({
    ShopStatus? status,
    Map<String, StoreProduct>? products,
    Set<String>? notFoundIds,
    Object? buyingProductId = _unset,
    Set<String>? pendingProductIds,
    bool? restoring,
    Object? errorMessage = _unset,
  }) => ShopState(
    status: status ?? this.status,
    products: products ?? this.products,
    notFoundIds: notFoundIds ?? this.notFoundIds,
    buyingProductId: buyingProductId == _unset
        ? this.buyingProductId
        : buyingProductId as String?,
    pendingProductIds: pendingProductIds ?? this.pendingProductIds,
    restoring: restoring ?? this.restoring,
    errorMessage: errorMessage == _unset
        ? this.errorMessage
        : errorMessage as String?,
  );

  @override
  List<Object?> get props => [
    status,
    products,
    notFoundIds,
    buyingProductId,
    pendingProductIds,
    restoring,
    errorMessage,
  ];
}

/// Shop state driven by the store catalog and purchase outcomes.
class ShopController extends Notifier<ShopState> {
  StreamSubscription<PurchaseOutcome>? _sub;
  PurchaseService? _service;

  @override
  ShopState build() {
    final catalog = ref.watch(storeProductsProvider);
    final service = ref.watch(purchaseServiceProvider);
    _bind(service);
    final mapped = _mapCatalog(catalog);
    return mapped.copyWith(
      buyingProductId: service.buyingProductId,
      pendingProductIds: {...service.pendingProductIds},
    );
  }

  void _bind(PurchaseService service) {
    if (identical(_service, service) && _sub != null) return;
    _service = service;
    unawaited(_sub?.cancel());
    _sub = service.outcomes.listen(_onOutcome);
    ref.onDispose(() {
      unawaited(_sub?.cancel());
      _sub = null;
    });
  }

  ShopState _mapCatalog(AsyncValue<StoreCatalogResult> catalog) {
    final base = ShopState(
      pendingProductIds: {...?stateOrNull?.pendingProductIds},
    );
    return catalog.when(
      loading: () => base.copyWith(status: ShopStatus.loading),
      error: (error, _) => base.copyWith(
        status: ShopStatus.error,
        errorMessage: error.toString(),
      ),
      data: (result) {
        if (result.unavailable) {
          return base.copyWith(
            status: ShopStatus.storeUnavailable,
            errorMessage: result.reason,
          );
        }
        return base.copyWith(
          status: ShopStatus.ready,
          products: {
            for (final product in result.products)
              product.spec.id: product,
          },
          notFoundIds: result.notFoundIds,
        );
      },
    );
  }

  void _onOutcome(PurchaseOutcome outcome) {
    switch (outcome) {
      case PurchasePendingOutcome(:final spec):
        state = state.copyWith(
          pendingProductIds: {...state.pendingProductIds, spec.id},
          buyingProductId: state.buyingProductId == spec.id
              ? null
              : state.buyingProductId,
        );
      case PurchaseGranted():
      case PurchaseAlreadyProcessed():
      case PurchaseFailedOutcome():
      case PurchaseVerifyFailedOutcome():
      case PurchaseSaveFailedOutcome():
        final id = switch (outcome) {
          PurchaseGranted(:final spec) => spec.id,
          PurchaseAlreadyProcessed(:final spec) => spec.id,
          PurchaseVerifyFailedOutcome(:final spec) => spec.id,
          PurchaseSaveFailedOutcome(:final spec) => spec.id,
          _ => null,
        };
        final pending = {...state.pendingProductIds};
        if (id != null) pending.remove(id);
        state = state.copyWith(
          pendingProductIds: pending,
          buyingProductId: state.buyingProductId == null || id == null
              ? null
              : state.buyingProductId,
        );
      case PurchaseCanceledOutcome():
        state = state.copyWith(buyingProductId: null);
      case PurchaseIgnoredOutcome():
      case PurchaseRestoreCompleted():
        break;
    }
  }

  Future<void> buy(ProductSpec spec) async {
    if (state.buyingProductId != null || state.restoring) return;
    if (state.pendingProductIds.contains(spec.id)) return;
    if (state.status != ShopStatus.ready || !state.products.containsKey(spec.id)) {
      return;
    }
    state = state.copyWith(buyingProductId: spec.id);
    final started = await ref.read(purchaseServiceProvider).buy(spec);
    if (!started && state.buyingProductId == spec.id) {
      // A start failure emits its own toast; double taps are ignored above.
      state = state.copyWith(buyingProductId: null);
    }
  }

  Future<RestoreResult> restore() async {
    if (state.restoring) return RestoreResult.failed;
    state = state.copyWith(restoring: true);
    final result = await ref.read(purchaseServiceProvider).restore();
    if (ref.mounted) state = state.copyWith(restoring: false);
    return result;
  }

  Future<void> retryStore() => ref.read(storeProductsProvider.notifier).retry();
}

final NotifierProvider<ShopController, ShopState> shopControllerProvider =
    NotifierProvider<ShopController, ShopState>(ShopController.new);
