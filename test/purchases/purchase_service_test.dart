import 'package:disedoku/core/config/game_economy_config.dart';
import 'package:disedoku/core/purchases/fake_purchase_gateway.dart';
import 'package:disedoku/core/purchases/product_catalog.dart';
import 'package:disedoku/core/purchases/purchase_grant_service.dart';
import 'package:disedoku/core/purchases/purchase_models.dart';
import 'package:disedoku/core/purchases/purchase_providers.dart';
import 'package:disedoku/core/storage/memory_json_store.dart';
import 'package:disedoku/features/profile/domain/booster_kind.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:flutter_test/flutter_test.dart';

import '../audio/fakes.dart';
import 'purchase_test_helpers.dart';

ProductSpec _spec(String id) => productSpecById(id)!;

void main() {
  group('grant paths for every product', () {
    test('coins_500 adds 500 coins and plays the coin reward event', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      await h.start();
      await h.deliverSuccess(_spec('coins_500'));

      expect(h.profile.coins, 600);
      expect(h.profile.purchaseCount, 1);
      expect(h.profile.processedPurchaseIds.single.productId, 'coins_500');
      expect(h.profile.processedPurchaseIds.single.purchaseId, 'pid-coins_500');
      expect(h.profile.hasGrant('iap-pid-coins_500'), isTrue);
      expect((h.events as FakeGameEvents).log, ['rewardClaimed:true']);
      expect(h.gateway.completedRecords, hasLength(1));
      expect(h.outcomes.single, isA<PurchaseGranted>());
      final saved = await h.store.read('profile');
      expect(saved!['processedPurchaseIds'], hasLength(1));
    });

    test('coins_1500 adds 1500 coins', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      await h.start();
      await h.deliverSuccess(_spec('coins_1500'));
      expect(h.profile.coins, 1600);
      expect((h.events as FakeGameEvents).log, ['rewardClaimed:true']);
    });

    test('coins_4000 adds 4000 coins', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      await h.start();
      await h.deliverSuccess(_spec('coins_4000'));
      expect(h.profile.coins, 4100);
    });

    test('booster_bundle adds 3 Undo, 2 Clear Decoys and 2 Reveal', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      await h.start();
      final before = h.profile;
      await h.deliverSuccess(_spec('booster_bundle'));
      expect(h.profile.boosterCount(BoosterKind.undo), before.boosterCount(BoosterKind.undo) + 3);
      expect(
        h.profile.boosterCount(BoosterKind.clearDecoys),
        before.boosterCount(BoosterKind.clearDecoys) + 2,
      );
      expect(h.profile.boosterCount(BoosterKind.reveal), before.boosterCount(BoosterKind.reveal) + 2);
      expect((h.events as FakeGameEvents).log, ['rewardClaimed:false']);
    });

    test('remove_ads sets adsRemoved and the entitlement', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      await h.start();
      await h.deliverSuccess(_spec('remove_ads'));
      expect(h.profile.adsRemoved, isTrue);
      expect(h.profile.entitlementsOwned, contains('remove_ads'));
      expect(h.profile.purchaseCount, 1);
      expect(h.container.read(ownedEntitlementsProvider), contains('remove_ads'));
      expect((h.events as FakeGameEvents).log, ['rewardClaimed:false']);
      // The single flag AdsGate reads mirrors adsRemoved.
      expect(h.profile.toJson()['entitlements'], {
        'removeAds': true,
        'owned': ['remove_ads'],
      });
    });

    test('unlimited_hearts_24h sets the 24 hour window and syncs hearts', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      await h.start();
      final now = h.time.now;
      await h.deliverSuccess(_spec('unlimited_hearts_24h'));
      expect(
        h.profile.hearts.unlimitedUntilUtc,
        now.add(const Duration(hours: 24)).millisecondsSinceEpoch,
      );
      expect(h.profile.hearts.isUnlimitedAt(now.add(const Duration(hours: 23))), isTrue);
      expect(h.profile.hearts.isUnlimitedAt(now.add(const Duration(hours: 24))), isFalse);
      expect((h.events as FakeGameEvents).log, ['rewardClaimed:false']);
    });

    test('unlimited_hearts_24h stacks on top of an active window', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      final now = h.time.now;
      final start = PlayerProfile.fresh(now).copyWith(
        hearts: PlayerProfile.fresh(now).hearts.copyWith(
          unlimitedUntilUtc: now.add(const Duration(hours: 5)).millisecondsSinceEpoch,
        ),
      );
      final h2 = PurchaseHarness(now: now, profile: start);
      addTearDown(h2.dispose);
      await h2.start();
      await h2.deliverSuccess(_spec('unlimited_hearts_24h'));
      expect(
        h2.profile.hearts.unlimitedUntilUtc,
        now.add(const Duration(hours: 29)).millisecondsSinceEpoch,
      );
    });
  });

  group('idempotency and crash safety', () {
    for (final count in [2, 5]) {
      test('the same purchase delivered $count times grants once and completes each', () async {
        final h = PurchaseHarness();
        addTearDown(h.dispose);
        await h.start();
        final record = testRecord(spec: _spec('coins_500'), purchaseId: 'same-id');
        await h.emit(List.filled(count, record));

        expect(h.profile.coins, 600);
        expect(h.profile.purchaseCount, 1);
        expect(h.profile.processedPurchaseIds, hasLength(1));
        expect(h.gateway.completedRecords, hasLength(count));
        expect(
          h.outcomes.whereType<PurchaseGranted>().length,
          1,
        );
        expect(
          h.outcomes.whereType<PurchaseAlreadyProcessed>().length,
          count - 1,
        );
      });
    }

    test('grant persisted but complete not called: replay grants nothing and completes', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      await h.start();
      final record = testRecord(spec: _spec('coins_500'), purchaseId: 'crash-id');
      await h.emitOne(record);
      expect(h.profile.coins, 600);

      // Simulate the app dying after the grant save but before complete.
      h.gateway.completedRecords.clear();
      await h.emitOne(record);

      expect(h.profile.coins, 600);
      expect(h.profile.purchaseCount, 1);
      expect(h.profile.processedPurchaseIds, hasLength(1));
      expect(h.gateway.completedRecords, hasLength(1));
      expect(h.outcomes.last, isA<PurchaseAlreadyProcessed>());
    });

    test('grant is flushed to disk before complete is called', () async {
      final store = MemoryJsonStore();
      var logAtComplete = <String>[];
      final gateway = HookedGateway(
        store: store,
        onComplete: (record) {
          logAtComplete = [...store.writeLog];
        },
      );
      final h = PurchaseHarness(store: store, gateway: gateway);
      addTearDown(h.dispose);
      await h.start();
      await h.deliverSuccess(_spec('coins_500'));

      expect(logAtComplete, contains('profile'));
      final saved = await store.read('profile');
      expect((saved!['processedPurchaseIds'] as List), hasLength(1));
      expect(saved['coins'], 600);
    });

    test('save failure: no complete, grant rolls back, re-delivery grants once', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      await h.start();
      h.store.failWrites = true;

      final record = testRecord(spec: _spec('coins_500'), purchaseId: 'save-fail');
      await h.emitOne(record);

      expect(h.profile.coins, 100);
      expect(h.profile.processedPurchaseIds, isEmpty);
      expect(h.profile.purchaseCount, 0);
      expect(h.gateway.completedRecords, isEmpty);
      expect(h.outcomes.last, isA<PurchaseSaveFailedOutcome>());

      h.store.failWrites = false;
      await h.emitOne(record);

      expect(h.profile.coins, 600);
      expect(h.profile.processedPurchaseIds, hasLength(1));
      expect(h.profile.purchaseCount, 1);
      expect(h.gateway.completedRecords, hasLength(1));
      expect(h.outcomes.last, isA<PurchaseGranted>());
    });

    test('verification failure grants nothing and explains the failure', () async {
      final h = PurchaseHarness(validator: const AlwaysFailValidator());
      addTearDown(h.dispose);
      await h.start();
      await h.deliverSuccess(_spec('coins_500'));

      expect(h.profile.coins, 100);
      expect(h.profile.processedPurchaseIds, isEmpty);
      expect(h.profile.purchaseCount, 0);
      expect(h.outcomes.single, isA<PurchaseVerifyFailedOutcome>());
      expect(h.warnings.any((w) => w.contains('verification failed')), isTrue);
    });

    test('processed history keeps the last 200 purchase ids', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      final grants = h.container.read(purchaseGrantServiceProvider);
      final spec = _spec('coins_500');
      for (var i = 0; i < 205; i++) {
        await grants.grant(
          spec,
          testRecord(spec: spec, purchaseId: 'pid-$i'),
        );
      }
      expect(h.profile.processedPurchaseIds, hasLength(200));
      expect(h.profile.processedPurchaseIds.first.purchaseId, 'pid-5');
      expect(h.profile.processedPurchaseIds.last.purchaseId, 'pid-204');
      expect(h.profile.purchaseCount, 205);
      expect(
        h.profile.processedPurchaseIds,
        hasLength(GameEconomyConfig.processedPurchasesLimit),
      );
    });

    test('replayed grant with the same economy grant id is idempotent', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      final grants = h.container.read(purchaseGrantServiceProvider);
      final spec = _spec('coins_500');
      final record = testRecord(spec: spec, purchaseId: 'dup');
      expect(await grants.grant(spec, record), GrantResult.granted);
      expect(await grants.grant(spec, record), GrantResult.alreadyProcessed);
      expect(h.profile.coins, 600);
      expect(h.profile.purchaseCount, 1);
    });
  });

  group('pending, cancel, error and unknown products', () {
    test('pending grants nothing, does not complete, then success grants once', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      await h.start();
      final spec = _spec('coins_500');
      final pending = testRecord(
        spec: spec,
        purchaseId: 'pending-1',
        status: RecordStatus.pending,
      );
      await h.emitOne(pending);

      expect(h.service.pendingProductIds, contains('coins_500'));
      expect(h.profile.coins, 100);
      expect(h.gateway.completedRecords, isEmpty);
      expect(h.outcomes.single, isA<PurchasePendingOutcome>());

      await h.emitOne(
        testRecord(spec: spec, purchaseId: 'pending-1'),
      );
      expect(h.service.pendingProductIds, isEmpty);
      expect(h.profile.coins, 600);
      expect(h.gateway.completedRecords, hasLength(1));
    });

    test('pending then success through the fake gateway timer', () async {
      final gateway = FakePurchaseGateway(pendingDelay: const Duration(milliseconds: 5));
      final h = PurchaseHarness(gateway: gateway);
      addTearDown(h.dispose);
      await h.start();
      await gateway.buy(_spec('coins_500'));
      await Future<void>.delayed(const Duration(milliseconds: 40));
      await h.service.waitIdle();

      expect(h.service.pendingProductIds, isEmpty);
      expect(h.profile.coins, 600);
      expect(h.gateway.completedRecords, hasLength(1));
    });

    test('cancel is silent, grants nothing and unlocks buying', () async {
      final gateway = FakePurchaseGateway();
      final h = PurchaseHarness(gateway: gateway);
      addTearDown(h.dispose);
      await h.start();
      gateway.nextOutcome = FakeOutcome.cancel;
      expect(await h.service.buy(_spec('coins_500')), isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await h.service.waitIdle();

      expect(h.profile.coins, 100);
      expect(h.gateway.completedRecords, isEmpty);
      expect(h.service.buying, isFalse);
      expect(h.outcomes.whereType<PurchaseCanceledOutcome>(), hasLength(1));
      expect(h.outcomes.whereType<PurchaseGranted>(), isEmpty);
    });

    test('error emits failure, completes when the platform asks, no grant', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      await h.start();
      final record = testRecord(
        spec: _spec('coins_500'),
        purchaseId: 'err-1',
        status: RecordStatus.error,
        errorMessage: 'declined',
      );
      await h.emitOne(record);

      expect(h.profile.coins, 100);
      expect(h.gateway.completedRecords, hasLength(1));
      expect(h.outcomes.single, isA<PurchaseFailedOutcome>());
      expect((h.outcomes.single as PurchaseFailedOutcome).reason, 'declined');
    });

    test('error without pendingComplete is not completed', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      await h.start();
      await h.emitOne(
        testRecord(
          spec: _spec('coins_500'),
          purchaseId: 'err-2',
          status: RecordStatus.error,
          pendingComplete: false,
          errorMessage: 'cancelled by store',
        ),
      );
      expect(h.gateway.completedRecords, isEmpty);
      expect(h.outcomes.single, isA<PurchaseFailedOutcome>());
    });

    test('unknown product is logged, completed and grants nothing', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      await h.start();
      final record = PurchaseRecord(
        productId: 'mystery_product',
        purchaseId: 'unknown-1',
        transactionDate: null,
        status: RecordStatus.purchased,
        verification: const PurchaseVerification(
          localVerificationData: 'l',
          serverVerificationData: 's',
          source: 'test',
        ),
        pendingComplete: true,
      );
      await h.emitOne(record);

      expect(h.profile.coins, 100);
      expect(h.profile.processedPurchaseIds, isEmpty);
      expect(h.gateway.completedRecords, hasLength(1));
      expect(h.outcomes.single, isA<PurchaseIgnoredOutcome>());
      expect(h.warnings.any((w) => w.contains('unknown product mystery_product')), isTrue);
    });

    test('unknown pending product is ignored without complete', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      await h.start();
      await h.emitOne(
        PurchaseRecord(
          productId: 'mystery',
          purchaseId: 'unknown-pending',
          transactionDate: null,
          status: RecordStatus.pending,
          verification: const PurchaseVerification(
            localVerificationData: '',
            serverVerificationData: '',
            source: '',
          ),
          pendingComplete: false,
        ),
      );
      expect(h.gateway.completedRecords, isEmpty);
      expect(h.outcomes.single, isA<PurchaseIgnoredOutcome>());
    });
  });

  group('restore', () {
    test('restores a non-consumable and grants it once', () async {
      final gateway = FakePurchaseGateway();
      await gateway.trigger(FakeOutcome.alreadyOwned, _spec('remove_ads'));
      final h = PurchaseHarness(gateway: gateway);
      addTearDown(h.dispose);
      await h.start();

      final result = await h.service.restore();
      await Future<void>.delayed(Duration.zero);
      expect(result, RestoreResult.restored);
      expect(h.service.lastRestoreCount, 1);
      expect(h.profile.adsRemoved, isTrue);
      expect(h.profile.purchaseCount, 1);
      expect(h.profile.processedPurchaseIds.single.purchaseId, 'fake-owned-remove_ads');
      expect(h.outcomes.whereType<PurchaseRestoreCompleted>(), isNotEmpty);
    });

    test('second restore does not grant twice', () async {
      final gateway = FakePurchaseGateway();
      await gateway.trigger(FakeOutcome.alreadyOwned, _spec('remove_ads'));
      final h = PurchaseHarness(gateway: gateway);
      addTearDown(h.dispose);
      await h.start();
      await h.service.restore();
      final result = await h.service.restore();
      expect(result, RestoreResult.restored);
      expect(h.profile.purchaseCount, 1);
      expect(h.profile.coins, 100);
      expect(h.profile.processedPurchaseIds, hasLength(1));
    });

    test('nothing to restore reports nothing and a zero count', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      await h.start();
      final result = await h.service.restore();
      expect(result, RestoreResult.nothing);
      expect(h.service.lastRestoreCount, 0);
      expect(h.profile.purchaseCount, 0);
    });

    test('store unavailable during restore reports unavailable', () async {
      final gateway = FakePurchaseGateway();
      await gateway.setAvailable(false);
      final h = PurchaseHarness(gateway: gateway);
      addTearDown(h.dispose);
      await h.start();
      final result = await h.service.restore();
      expect(result, RestoreResult.unavailable);
      expect(h.service.lastRestoreCount, 0);
    });

    test('restore never restores consumables', () async {
      final gateway = FakePurchaseGateway();
      await gateway.trigger(FakeOutcome.success, _spec('coins_500'));
      final h = PurchaseHarness(gateway: gateway);
      addTearDown(h.dispose);
      await h.start();
      final result = await h.service.restore();
      expect(result, RestoreResult.nothing);
      expect(h.profile.coins, 100);
    });
  });

  group('buy lock and failures', () {
    test('double tap starts only one purchase flow', () async {
      final gateway = SilentGateway();
      final h = PurchaseHarness(gateway: gateway);
      addTearDown(h.dispose);
      await h.start();
      final first = h.service.buy(_spec('coins_500'));
      final second = await h.service.buy(_spec('coins_1500'));
      expect(second, isFalse);
      expect(await first, isTrue);
      expect(gateway.buyCalls, 1);
      expect(gateway.startedBuyProductIds, ['coins_500']);
    });

    test('false start emits failure and clears the lock', () async {
      final gateway = SilentGateway()..startResult = false;
      final h = PurchaseHarness(gateway: gateway);
      addTearDown(h.dispose);
      await h.start();
      expect(await h.service.buy(_spec('coins_500')), isFalse);
      await Future<void>.delayed(Duration.zero);
      expect(h.service.buying, isFalse);
      expect(h.outcomes.single, isA<PurchaseFailedOutcome>());
      expect(await h.service.buy(_spec('coins_500')), isFalse);
      expect(gateway.buyCalls, 2);
    });

    test('unavailable store cannot start a purchase and emits failure', () async {
      final gateway = SilentGateway();
      await gateway.setAvailable(false);
      final h = PurchaseHarness(gateway: gateway);
      addTearDown(h.dispose);
      await h.start();
      expect(await h.service.buy(_spec('coins_500')), isFalse);
      await Future<void>.delayed(Duration.zero);
      expect(h.service.buying, isFalse);
      expect(gateway.buyCalls, 0);
      expect((h.outcomes.single as PurchaseFailedOutcome).reason, 'Store not available');
    });

    test('lock times out and clears so a later buy can start', () async {
      final gateway = SilentGateway();
      final h = PurchaseHarness(
        gateway: gateway,
        lockTimeout: const Duration(milliseconds: 20),
      );
      addTearDown(h.dispose);
      await h.start();
      expect(await h.service.buy(_spec('coins_500')), isTrue);
      expect(h.service.buying, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(h.service.buying, isFalse);
      expect((h.outcomes.single as PurchaseFailedOutcome).reason, 'Purchase timed out');
      gateway.startResult = false;
      expect(await h.service.buy(_spec('coins_500')), isFalse);
      expect(gateway.buyCalls, 2);
    });

    test('a throwing gateway is reported as a failed start and unlocks', () async {
      final gateway = _ThrowingGateway();
      final h = PurchaseHarness(gateway: gateway);
      addTearDown(h.dispose);
      await h.start();
      expect(await h.service.buy(_spec('coins_500')), isFalse);
      await Future<void>.delayed(Duration.zero);
      expect(h.service.buying, isFalse);
      expect(h.outcomes.single, isA<PurchaseFailedOutcome>());
    });

    test('a stream outcome clears the buying lock', () async {
      final gateway = FakePurchaseGateway();
      final h = PurchaseHarness(gateway: gateway);
      addTearDown(h.dispose);
      await h.start();
      gateway.nextOutcome = FakeOutcome.success;
      expect(await h.service.buy(_spec('coins_500')), isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      await h.service.waitIdle();
      expect(h.service.buying, isFalse);
      expect(h.profile.coins, 600);
    });
  });

  group('startup subscription', () {
    test('start subscribes once and handles startup records', () async {
      final h = PurchaseHarness();
      addTearDown(h.dispose);
      await h.start();
      await h.start();
      await h.emitOne(testRecord(spec: _spec('remove_ads'), purchaseId: 'startup-1'));
      expect(h.profile.adsRemoved, isTrue);
      expect(h.profile.purchaseCount, 1);
    });

    test('dispose ignores later buy calls', () async {
      final h = PurchaseHarness();
      await h.start();
      expect(h.service.started, isTrue);
      h.dispose();
      expect(await h.service.buy(_spec('coins_500')), isFalse);
    });
  });
}

class _ThrowingGateway extends FakePurchaseGateway {
  @override
  Future<bool> buy(ProductSpec spec) async => throw StateError('store crashed');
}
