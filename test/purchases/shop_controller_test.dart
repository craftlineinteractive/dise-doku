import 'package:disedoku/core/purchases/fake_purchase_gateway.dart';
import 'package:disedoku/core/purchases/product_catalog.dart';
import 'package:disedoku/core/purchases/purchase_models.dart';
import 'package:disedoku/features/shop/application/shop_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'purchase_test_helpers.dart';

Future<void> _settle() async {
  for (var i = 0; i < 6; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test('controller starts loading, then becomes ready with store products', () async {
    final h = PurchaseHarness();
    addTearDown(h.dispose);
    final container = h.container;
    final initial = container.read(shopControllerProvider);
    expect(initial.status, ShopStatus.loading);

    h.container.read(shopControllerProvider);
    await _settle();
    final ready = container.read(shopControllerProvider);
    expect(ready.status, ShopStatus.ready);
    expect(ready.products.keys.toSet(), kProductIds);
    expect(ready.products['coins_500']!.priceLabel, r'$0.99');
  });

  test('unavailable store reports storeUnavailable and retry recovers', () async {
    final gateway = FakePurchaseGateway();
    await gateway.setAvailable(false);
    final h = PurchaseHarness(gateway: gateway);
    addTearDown(h.dispose);

    h.container.read(shopControllerProvider);
    await _settle();
    expect(h.container.read(shopControllerProvider).status, ShopStatus.storeUnavailable);

    await gateway.setAvailable(true);
    await h.container.read(shopControllerProvider.notifier).retryStore();
    h.container.read(shopControllerProvider);
    await _settle();
    final ready = h.container.read(shopControllerProvider);
    expect(ready.status, ShopStatus.ready);
    expect(ready.products, hasLength(6));
  });

  test('buying tracks the product, ignores a second buy, and clears on grant', () async {
    final gateway = FakePurchaseGateway();
    final h = PurchaseHarness(gateway: gateway);
    addTearDown(h.dispose);
    await h.start();
    h.container.read(shopControllerProvider);
    await _settle();
    final controller = h.container.read(shopControllerProvider.notifier);

    gateway.nextOutcome = FakeOutcome.success;
    final future = controller.buy(productSpecById('coins_500')!);
    final stateDuring = h.container.read(shopControllerProvider);
    expect(stateDuring.buyingProductId, 'coins_500');
    await controller.buy(productSpecById('coins_1500')!);
    expect(
      h.container.read(shopControllerProvider).buyingProductId,
      'coins_500',
    );
    await future;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await h.service.waitIdle();
    await _settle();

    expect(gateway.startedBuyProductIds, ['coins_500']);
    expect(h.profile.coins, 600);
    final stateAfter = h.container.read(shopControllerProvider);
    expect(stateAfter.buyingProductId, isNull);
    expect(stateAfter.pendingProductIds, isEmpty);
  });

  test('pending marks the product and blocks a second tap on it', () async {
    final gateway = FakePurchaseGateway(
      pendingDelay: const Duration(milliseconds: 100),
    )..nextOutcome = FakeOutcome.pendingThenSuccess;
    final h = PurchaseHarness(gateway: gateway);
    addTearDown(h.dispose);
    await h.start();
    h.container.read(shopControllerProvider);
    await _settle();
    final controller = h.container.read(shopControllerProvider.notifier);

    await controller.buy(productSpecById('coins_500')!);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final pendingState = h.container.read(shopControllerProvider);
    expect(pendingState.pendingProductIds, contains('coins_500'));
    expect(pendingState.buyingProductId, isNull);

    final countBefore = gateway.startedBuyProductIds.length;
    await controller.buy(productSpecById('coins_500')!);
    expect(gateway.startedBuyProductIds.length, countBefore);

    await Future<void>.delayed(const Duration(milliseconds: 150));
    await h.service.waitIdle();
    expect(h.container.read(shopControllerProvider).pendingProductIds, isEmpty);
    expect(h.profile.coins, 600);
  });

  test('failed purchase clears the buying state and shows nothing pending', () async {
    final gateway = FakePurchaseGateway()..nextOutcome = FakeOutcome.error;
    final h = PurchaseHarness(gateway: gateway);
    addTearDown(h.dispose);
    await h.start();
    h.container.read(shopControllerProvider);
    await _settle();
    final controller = h.container.read(shopControllerProvider.notifier);

    await controller.buy(productSpecById('coins_500')!);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    await h.service.waitIdle();
    final state = h.container.read(shopControllerProvider);
    expect(state.buyingProductId, isNull);
    expect(state.pendingProductIds, isEmpty);
    expect(h.profile.coins, 100);
  });

  test('a product not found in the store is never bought', () async {
    final gateway = FakePurchaseGateway()..notFoundIds.add('coins_500');
    final h = PurchaseHarness(gateway: gateway);
    addTearDown(h.dispose);
    await h.start();
    h.container.read(shopControllerProvider);
    await _settle();
    final controller = h.container.read(shopControllerProvider.notifier);
    expect(h.container.read(shopControllerProvider).notFoundIds, {'coins_500'});

    await controller.buy(productSpecById('coins_500')!);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(gateway.startedBuyProductIds, isEmpty);
    expect(h.container.read(shopControllerProvider).buyingProductId, isNull);
  });

  test('restore sets and clears the restoring flag and returns the result', () async {
    final gateway = FakePurchaseGateway();
    await gateway.trigger(FakeOutcome.alreadyOwned, productSpecById('remove_ads')!);
    final h = PurchaseHarness(gateway: gateway);
    addTearDown(h.dispose);
    await h.start();
    h.container.read(shopControllerProvider);
    await _settle();
    final controller = h.container.read(shopControllerProvider.notifier);

    final future = controller.restore();
    expect(h.container.read(shopControllerProvider).restoring, isTrue);
    final result = await future;
    await Future<void>.delayed(Duration.zero);
    expect(result, RestoreResult.restored);
    expect(h.container.read(shopControllerProvider).restoring, isFalse);
    expect(h.profile.adsRemoved, isTrue);
    expect(h.service.lastRestoreCount, 1);
  });

  test('restore guard ignores a second restore while one runs', () async {
    final gateway = FakePurchaseGateway();
    final h = PurchaseHarness(gateway: gateway);
    addTearDown(h.dispose);
    await h.start();
    h.container.read(shopControllerProvider);
    await _settle();
    final controller = h.container.read(shopControllerProvider.notifier);

    final first = controller.restore();
    final second = await controller.restore();
    expect(second, RestoreResult.failed);
    expect(await first, RestoreResult.nothing);
  });
}
