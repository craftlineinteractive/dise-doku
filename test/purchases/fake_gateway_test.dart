import 'package:disedoku/core/purchases/fake_purchase_gateway.dart';
import 'package:disedoku/core/purchases/product_catalog.dart';
import 'package:disedoku/core/purchases/purchase_models.dart';
import 'package:disedoku/core/storage/memory_json_store.dart';
import 'package:flutter_test/flutter_test.dart';

ProductSpec _spec(String id) => productSpecById(id)!;

Future<List<PurchaseRecord>> _nextUpdate(FakePurchaseGateway gateway) {
  return gateway.updates.first.timeout(const Duration(seconds: 1));
}

void main() {
  group('fake gateway catalog', () {
    test('returns every product with clearly fake dollar prices', () async {
      final gateway = FakePurchaseGateway();
      final result = await gateway.loadProducts(kProductIds);
      expect(result.unavailable, isFalse);
      expect(result.products, hasLength(6));
      expect(result.notFoundIds, isEmpty);
      expect(result.productFor('coins_500')!.priceLabel, r'$0.99');
      expect(result.productFor('coins_1500')!.priceLabel, r'$2.99');
      expect(result.productFor('coins_4000')!.priceLabel, r'$5.99');
      expect(result.productFor('booster_bundle')!.priceLabel, r'$1.99');
      expect(result.productFor('remove_ads')!.priceLabel, r'$3.99');
      expect(result.productFor('unlimited_hearts_24h')!.priceLabel, r'$2.99');
    });

    test('keeps custom store price labels', () async {
      final gateway = FakePurchaseGateway(
        priceLabels: {'coins_500': '€0.89', 'remove_ads': '£3.49'},
      );
      final result = await gateway.loadProducts(kProductIds);
      expect(result.productFor('coins_500')!.priceLabel, '€0.89');
      expect(result.productFor('remove_ads')!.priceLabel, '£3.49');
      final raw = await gateway.loadProducts({'coins_500'});
      expect(raw.productFor('coins_500')!.rawPrice, 0.89);
      expect(raw.productFor('coins_500')!.currencyCode, 'USD');
    });

    test('reports notFoundIds and leaves those products out', () async {
      final gateway = FakePurchaseGateway();
      gateway.notFoundIds.add('coins_1500');
      final result = await gateway.loadProducts(kProductIds);
      expect(result.notFoundIds, {'coins_1500'});
      expect(result.productFor('coins_1500'), isNull);
      expect(result.products, hasLength(5));
    });

    test('unavailable store returns an unavailable result', () async {
      final gateway = FakePurchaseGateway();
      await gateway.setAvailable(false);
      final result = await gateway.loadProducts(kProductIds);
      expect(result.unavailable, isTrue);
      expect(result.reason, 'Fake store unavailable');
      expect(result.products, isEmpty);
    });

    test('buy returns false when unavailable and starts no outcome', () async {
      final gateway = FakePurchaseGateway();
      await gateway.setAvailable(false);
      expect(await gateway.buy(_spec('coins_500')), isFalse);
      expect(gateway.startedBuyProductIds, ['coins_500']);
    });
  });

  group('fake gateway outcomes', () {
    test('success emits one purchased record and starts the product', () async {
      final gateway = FakePurchaseGateway();
      final updates = _nextUpdate(gateway);
      expect(await gateway.buy(_spec('coins_500')), isTrue);
      final records = await updates;
      expect(records, hasLength(1));
      expect(records.single.status, RecordStatus.purchased);
      expect(records.single.productId, 'coins_500');
      expect(gateway.startedBuyProductIds, ['coins_500']);
    });

    test('cancel emits a canceled record', () async {
      final gateway = FakePurchaseGateway()..nextOutcome = FakeOutcome.cancel;
      final updates = _nextUpdate(gateway);
      await gateway.buy(_spec('coins_500'));
      final record = (await updates).single;
      expect(record.status, RecordStatus.canceled);
      expect(record.productId, 'coins_500');
    });

    test('error emits an error record with a message', () async {
      final gateway = FakePurchaseGateway()..nextOutcome = FakeOutcome.error;
      final updates = _nextUpdate(gateway);
      await gateway.buy(_spec('coins_500'));
      final record = (await updates).single;
      expect(record.status, RecordStatus.error);
      expect(record.errorMessage, 'Fake store error');
    });

    test('pendingThenSuccess emits pending first, then purchased', () async {
      final gateway = FakePurchaseGateway(pendingDelay: const Duration(milliseconds: 5));
      final updates = <List<PurchaseRecord>>[];
      final sub = gateway.updates.listen(updates.add);
      gateway.trigger(FakeOutcome.pendingThenSuccess, _spec('remove_ads'));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      await sub.cancel();
      expect(updates, hasLength(2));
      expect(updates[0].single.status, RecordStatus.pending);
      expect(updates[0].single.purchaseId, updates[1].single.purchaseId);
      expect(updates[1].single.status, RecordStatus.purchased);
    });

    test('duplicateDelivery emits the same record twice', () async {
      final gateway = FakePurchaseGateway();
      final updates = <List<PurchaseRecord>>[];
      final sub = gateway.updates.listen(updates.add);
      await gateway.trigger(FakeOutcome.duplicateDelivery, _spec('coins_500'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await sub.cancel();
      expect(updates, hasLength(2));
      expect(updates[0].single.purchaseId, updates[1].single.purchaseId);
      expect(updates[0].single.status, RecordStatus.purchased);
    });

    test('alreadyOwned emits a restored record for the product', () async {
      final gateway = FakePurchaseGateway();
      final updates = _nextUpdate(gateway);
      await gateway.trigger(FakeOutcome.alreadyOwned, _spec('remove_ads'));
      final record = (await updates).single;
      expect(record.status, RecordStatus.restored);
      expect(record.purchaseId, 'fake-owned-remove_ads');
    });

    test('storeUnavailable outcome marks the store unavailable', () async {
      final gateway = FakePurchaseGateway();
      await gateway.trigger(FakeOutcome.storeUnavailable, _spec('coins_500'));
      expect(gateway.available, isFalse);
      expect((await gateway.loadProducts(kProductIds)).unavailable, isTrue);
    });

    test('complete records the completed purchase', () async {
      final gateway = FakePurchaseGateway();
      final record = PurchaseRecord(
        productId: 'coins_500',
        purchaseId: 'p1',
        transactionDate: null,
        status: RecordStatus.purchased,
        verification: const PurchaseVerification(
          localVerificationData: 'l',
          serverVerificationData: 's',
          source: 'fake',
        ),
      );
      await gateway.complete(record);
      expect(gateway.completedRecords, [record]);
    });
  });

  group('fake gateway restore and startup delivery', () {
    test('restore emits only owned non-consumables, never consumables', () async {
      final gateway = FakePurchaseGateway();
      await gateway.trigger(FakeOutcome.success, _spec('remove_ads'));
      await gateway.trigger(FakeOutcome.success, _spec('coins_500'));
      await gateway.trigger(FakeOutcome.success, _spec('unlimited_hearts_24h'));
      final updates = _nextUpdate(gateway);
      await gateway.restore();
      final records = await updates;
      expect(records, hasLength(1));
      expect(records.single.productId, 'remove_ads');
      expect(records.single.status, RecordStatus.restored);
    });

    test('restore emits nothing when no non-consumable is owned', () async {
      final gateway = FakePurchaseGateway();
      final updates = _nextUpdate(gateway);
      await gateway.restore();
      expect(await updates, isEmpty);
    });

    test('restore does nothing when unavailable', () async {
      final gateway = FakePurchaseGateway();
      await gateway.trigger(FakeOutcome.success, _spec('remove_ads'));
      await gateway.setAvailable(false);
      final updates = <List<PurchaseRecord>>[];
      final sub = gateway.updates.listen(updates.add);
      await gateway.restore();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(updates, isEmpty);
    });

    test('ownership persists in the store and survives a new gateway', () async {
      final store = MemoryJsonStore();
      final first = FakePurchaseGateway(store: store);
      await first.trigger(FakeOutcome.success, _spec('remove_ads'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      first.clearFakeOwnership();
      final second = FakePurchaseGateway(store: store);
      final updates = _nextUpdate(second);
      await second.restore();
      final records = await updates;
      expect(records.single.productId, 'remove_ads');
    });

    test('deliverAtNextStartup queues and delivers once at stream listen', () async {
      final store = MemoryJsonStore();
      final first = FakePurchaseGateway(store: store);
      await first.deliverAtNextStartup(_spec('coins_500'));
      final second = FakePurchaseGateway(
        store: store,
        startupDelay: Duration.zero,
      );
      final updates = _nextUpdate(second);
      final records = await updates;
      expect(records.single.productId, 'coins_500');
      expect(records.single.status, RecordStatus.purchased);
      final doc = await store.read(FakePurchaseGateway.storeDocument);
      expect(doc!['pendingAtStartup'], isNull);
    });

    test('deliverAtNextStartup works in memory without a store', () async {
      final gateway = FakePurchaseGateway(startupDelay: Duration.zero);
      await gateway.deliverAtNextStartup(_spec('remove_ads'));
      final updates = _nextUpdate(gateway);
      final records = await updates;
      expect(records.single.productId, 'remove_ads');
    });

    test('startup delivery skips unknown queued ids', () async {
      final store = MemoryJsonStore({
        FakePurchaseGateway.storeDocument: {
          'pendingAtStartup': ['mystery', 'coins_500'],
        },
      });
      final gateway = FakePurchaseGateway(store: store, startupDelay: Duration.zero);
      final records = await _nextUpdate(gateway);
      expect(records.single.productId, 'coins_500');
    });

    test('dispose cancels timers and closes the stream', () async {
      final gateway = FakePurchaseGateway(pendingDelay: const Duration(seconds: 5));
      gateway.trigger(FakeOutcome.pendingThenSuccess, _spec('coins_500'));
      await Future<void>.delayed(Duration.zero);
      gateway.dispose();
      expect(gateway.disposed, isTrue);
      await expectLater(gateway.updates, emitsDone);
    });
  });
}
