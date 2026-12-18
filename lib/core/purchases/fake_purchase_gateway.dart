import 'dart:async';

import '../storage/json_store.dart';
import 'product_catalog.dart';
import 'purchase_gateway.dart';
import 'purchase_models.dart';

enum FakeOutcome {
  success,
  cancel,
  pendingThenSuccess,
  error,
  alreadyOwned,
  storeUnavailable,
  duplicateDelivery,
}

/// Debug/test store. It makes no SDK calls and clearly uses fake prices.
class FakePurchaseGateway implements PurchaseGateway {
  FakePurchaseGateway({
    this.priceLabels = const {
      'remove_ads': r'$3.99',
      'coins_500': r'$0.99',
      'coins_1500': r'$2.99',
      'coins_4000': r'$5.99',
      'booster_bundle': r'$1.99',
      'unlimited_hearts_24h': r'$2.99',
    },
    this.pendingDelay = const Duration(seconds: 3),
    this.startupDelay = const Duration(milliseconds: 50),
    this.store,
  });

  static const String storeDocument = 'purchase_lab';

  final JsonStore? store;
  final Map<String, String> priceLabels;
  Duration pendingDelay;
  final Duration startupDelay;
  final Set<String> notFoundIds = {};
  bool available = true;

  /// The outcome used by the next [buy] call from the shop.
  FakeOutcome nextOutcome = FakeOutcome.success;

  final StreamController<List<PurchaseRecord>> _updates =
      StreamController<List<PurchaseRecord>>.broadcast();
  final Set<String> _owned = {};
  final List<PurchaseRecord> completedRecords = [];
  final List<String> startedBuyProductIds = [];
  final List<Timer> _timers = [];
  int _sequence = 0;
  bool _startupQueued = false;
  bool _startupDelivered = false;
  bool _startupLoading = false;

  @override
  Stream<List<PurchaseRecord>> get updates {
    if (!_startupQueued) {
      _startupQueued = true;
      // A listener subscribes before its onListen runs, so the startup
      // delivery still reaches it.
      scheduleMicrotask(_deliverStartup);
    }
    return _updates.stream;
  }

  bool get disposed => _updates.isClosed;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<StoreCatalogResult> loadProducts(Set<String> ids) async {
    if (!available) {
      return const StoreCatalogResult.unavailable('Fake store unavailable');
    }
    final products = <StoreProduct>[];
    final missing = <String>{};
    for (final id in ids) {
      final spec = productSpecById(id);
      if (spec == null || notFoundIds.contains(id)) {
        missing.add(id);
        continue;
      }
      final label = priceLabels[id] ?? r'$0.99';
      final numeric = double.tryParse(label.replaceAll(RegExp(r'[^0-9.]'), ''));
      products.add(
        StoreProduct(
          spec: spec,
          priceLabel: label,
          rawPrice: numeric ?? 0,
          currencyCode: 'USD',
        ),
      );
    }
    return StoreCatalogResult(products: products, notFoundIds: missing);
  }

  @override
  Future<bool> buy(ProductSpec spec) async {
    startedBuyProductIds.add(spec.id);
    if (!available) return false;
    final outcome = nextOutcome;
    nextOutcome = FakeOutcome.success;
    scheduleMicrotask(() => trigger(outcome, spec));
    return true;
  }

  /// Emits the record(s) for one outcome. Used by the buy flow and the lab.
  Future<void> trigger(
    FakeOutcome outcome,
    ProductSpec spec, {
    int? pendingSeconds,
  }) async {
    if (disposed) return;
    switch (outcome) {
      case FakeOutcome.success:
        _emitOne(_record(spec, RecordStatus.purchased));
      case FakeOutcome.cancel:
        _emitOne(
          _record(spec, RecordStatus.canceled, purchaseId: _nextId('cancel')),
        );
      case FakeOutcome.error:
        _emitOne(
          _record(
            spec,
            RecordStatus.error,
            purchaseId: _nextId('error'),
            errorMessage: 'Fake store error',
          ),
        );
      case FakeOutcome.pendingThenSuccess:
        final pendingId = _nextId('pending');
        final pending = _record(
          spec,
          RecordStatus.pending,
          purchaseId: pendingId,
          pendingComplete: false,
        );
        _emitOne(pending);
        final delay =
            pendingSeconds == null
                ? pendingDelay
                : Duration(seconds: pendingSeconds);
        final timer = Timer(delay, () {
          if (disposed) return;
          _emitOne(
            _record(
              spec,
              RecordStatus.purchased,
              purchaseId: pendingId,
              pendingComplete: true,
            ),
          );
        });
        _timers.add(timer);
      case FakeOutcome.alreadyOwned:
        _emitOne(
          _record(
            spec,
            RecordStatus.restored,
            purchaseId: 'fake-owned-${spec.id}',
          ),
        );
      case FakeOutcome.storeUnavailable:
        available = false;
      case FakeOutcome.duplicateDelivery:
        final record = _record(spec, RecordStatus.purchased);
        _emitOne(record);
        _emitOne(record);
    }
  }

  Future<void> setAvailable(bool value) async {
    available = value;
  }

  /// Queues one purchase that is delivered when the app starts next time.
  Future<void> deliverAtNextStartup(ProductSpec spec) async {
    final store = this.store;
    if (store == null) {
      _memoryStartup.add(spec.id);
      return;
    }
    final doc = await store.read(storeDocument) ?? const <String, dynamic>{};
    final ids = [
      for (final item in (doc['pendingAtStartup'] as List? ?? const []))
        if (item is String) item,
    ];
    ids.add(spec.id);
    await store.write(storeDocument, {...doc, 'pendingAtStartup': ids});
  }

  final List<String> _memoryStartup = [];

  Future<void> _deliverStartup() async {
    if (_startupDelivered || _startupLoading || disposed) return;
    _startupLoading = true;
    try {
      if (startupDelay > Duration.zero) {
        await Future<void>.delayed(startupDelay);
      }
      if (disposed) return;
      final store = this.store;
      List<String> ids;
      if (store == null) {
        ids = List<String>.of(_memoryStartup);
        _memoryStartup.clear();
      } else {
        final doc = await store.read(storeDocument);
        if (doc == null || doc['pendingAtStartup'] is! List) {
          ids = const [];
        } else {
          ids = [
            for (final item in doc['pendingAtStartup'] as List)
              if (item is String) item,
          ];
          await store.write(storeDocument, Map.of(doc)..remove('pendingAtStartup'));
        }
      }
      _startupDelivered = true;
      for (final id in ids) {
        final spec = productSpecById(id);
        if (spec == null || disposed) continue;
        _emitOne(_record(spec, RecordStatus.purchased));
      }
    } finally {
      _startupLoading = false;
    }
  }

  @override
  Future<void> restore() async {
    if (!available) return;
    final owned = await _ownedNonConsumables();
    final records = <PurchaseRecord>[];
    for (final id in owned) {
      final spec = productSpecById(id);
      if (spec == null || spec.kind != ProductKind.nonConsumable) continue;
      records.add(
        _record(
          spec,
          RecordStatus.restored,
          purchaseId: 'fake-owned-${spec.id}',
        ),
      );
    }
    if (disposed) return;
    _updates.add(records);
  }

  @override
  Future<void> complete(PurchaseRecord record) async {
    completedRecords.add(record);
  }

  PurchaseRecord _record(
    ProductSpec spec,
    RecordStatus status, {
    String? purchaseId,
    bool pendingComplete = true,
    String? errorMessage,
  }) {
    final id = purchaseId ?? _nextId('purchase');
    if (status == RecordStatus.purchased &&
        spec.kind == ProductKind.nonConsumable) {
      _rememberOwned(spec.id);
    }
    if (status == RecordStatus.restored &&
        spec.kind == ProductKind.nonConsumable) {
      _rememberOwned(spec.id);
    }
    return PurchaseRecord(
      productId: spec.id,
      purchaseId: id,
      transactionDate:
          DateTime.now().toUtc().millisecondsSinceEpoch.toString(),
      status: status,
      verification: const PurchaseVerification(
        localVerificationData: 'fake-local-receipt',
        serverVerificationData: 'fake-server-token',
        source: 'fake_store',
      ),
      pendingComplete:
          status == RecordStatus.pending ? false : pendingComplete,
      errorMessage: errorMessage,
    );
  }

  String _nextId(String kind) => 'fake-$kind-${++_sequence}';

  void _emitOne(PurchaseRecord record) {
    if (disposed) return;
    _updates.add([record]);
  }

  void _rememberOwned(String id) {
    _owned.add(id);
    final store = this.store;
    if (store == null) return;
    unawaited(() async {
      try {
        final doc = await store.read(storeDocument) ?? const <String, dynamic>{};
        final owned = {
          for (final item in (doc['ownedNonConsumables'] as List? ?? const []))
            if (item is String) item,
          ..._owned,
        }.toList();
        await store.write(storeDocument, {
          ...doc,
          'ownedNonConsumables': owned,
        });
      } catch (_) {
        // A write failure only affects fake restore across restarts.
      }
    }());
  }

  Future<Set<String>> _ownedNonConsumables() async {
    final result = {..._owned};
    final store = this.store;
    if (store != null) {
      try {
        final doc = await store.read(storeDocument);
        final list = doc?['ownedNonConsumables'];
        if (list is List) {
          for (final item in list) {
            if (item is String) result.add(item);
          }
        }
      } catch (_) {}
    }
    return result;
  }

  /// Test/debug helper: forget fake store ownership (not the profile).
  void clearFakeOwnership() => _owned.clear();

  /// Test/debug helper: emit raw records exactly as the store would.
  void emitRecords(List<PurchaseRecord> records) {
    if (disposed) return;
    _updates.add(records);
  }

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
    unawaited(_updates.close());
  }
}
