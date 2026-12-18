import 'dart:ui' show Locale;

import 'package:disedoku/core/purchases/product_catalog.dart';
import 'package:disedoku/core/purchases/purchase_models.dart';
import 'package:disedoku/core/purchases/purchase_mode.dart';
import 'package:disedoku/core/purchases/receipt_validator.dart';
import 'package:disedoku/features/shop/presentation/shop_copy.dart';
import 'package:disedoku/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

ProductSpec _spec(String id) => productSpecById(id)!;

void main() {
  group('catalog', () {
    test('has the six exact product ids in one table', () {
      expect(kProductCatalog.map((s) => s.id).toList(), [
        'remove_ads',
        'coins_500',
        'coins_1500',
        'coins_4000',
        'booster_bundle',
        'unlimited_hearts_24h',
      ]);
      expect(kProductIds, kProductCatalog.map((s) => s.id).toSet());
      expect(kProductIds, hasLength(6));
      expect(productSpecById('missing'), isNull);
    });

    test('ids are unique', () {
      expect(kProductCatalog.map((s) => s.id).toSet(), hasLength(6));
    });

    test('remove_ads is a non-consumable with the ads reward', () {
      final spec = _spec('remove_ads');
      expect(spec.kind, ProductKind.nonConsumable);
      expect(spec.rewardSpec, isA<RemoveAdsReward>());
      expect(spec.shopTab, ShopTab.special);
    });

    test('coin packs are consumables with 500, 1500 and 4000 coins', () {
      for (final (id, amount) in [
        ('coins_500', 500),
        ('coins_1500', 1500),
        ('coins_4000', 4000),
      ]) {
        final spec = _spec(id);
        expect(spec.kind, ProductKind.consumable);
        expect((spec.rewardSpec as CoinsReward).amount, amount);
        expect(spec.shopTab, ShopTab.coins);
      }
    });

    test('coins_1500 carries the best value badge', () {
      expect(_spec('coins_1500').badgeKey, 'shopBadgeBest');
      expect(_spec('coins_500').badgeKey, isNull);
      expect(_spec('coins_4000').badgeKey, isNull);
    });

    test('booster bundle grants 3 undo, 2 clear decoys and 2 reveal', () {
      final spec = _spec('booster_bundle');
      expect(spec.kind, ProductKind.consumable);
      final reward = spec.rewardSpec as BoosterBundleReward;
      expect(reward.undo, 3);
      expect(reward.clearDecoys, 2);
      expect(reward.reveal, 2);
      expect(spec.shopTab, ShopTab.boosters);
    });

    test('unlimited hearts is a consumable for 24 hours on the special tab', () {
      final spec = _spec('unlimited_hearts_24h');
      expect(spec.kind, ProductKind.consumable);
      expect((spec.rewardSpec as UnlimitedHeartsReward).duration, const Duration(hours: 24));
      expect(spec.shopTab, ShopTab.special);
    });

    test('tabs hold the listed products', () {
      final coins = kProductCatalog.where((s) => s.shopTab == ShopTab.coins).map((s) => s.id);
      final boosters = kProductCatalog.where((s) => s.shopTab == ShopTab.boosters).map((s) => s.id);
      final special = kProductCatalog.where((s) => s.shopTab == ShopTab.special).map((s) => s.id);
      expect(coins, ['coins_500', 'coins_1500', 'coins_4000']);
      expect(boosters, ['booster_bundle']);
      expect(special, ['remove_ads', 'unlimited_hearts_24h']);
    });

    test('every product has a title, subtitle, reward and l10n strings', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      for (final spec in kProductCatalog) {
        expect(spec.titleKey, isNotEmpty);
        expect(spec.subtitleKey, isNotEmpty);
        expect(spec.rewardSpec, isNotNull);
        expect(shopSpecTitle(l10n, spec), isNot(spec.titleKey));
        expect(shopSpecSubtitle(l10n, spec), isNot(spec.subtitleKey));
        expect(shopSpecReward(l10n, spec), isNotEmpty);
        expect(shopSpecReward(l10n, spec), matches(RegExp(r'[0-9]|No banner')));
      }
      expect(shopSpecBadge(l10n, _spec('coins_1500')), 'BEST VALUE');
      expect(shopSpecBadge(l10n, _spec('coins_500')), isNull);
    });

    test('reward copy uses Western digits for all reward amounts', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(shopSpecReward(l10n, _spec('coins_500')), '+500 coins');
      expect(shopSpecReward(l10n, _spec('coins_1500')), '+1500 coins');
      expect(shopSpecReward(l10n, _spec('coins_4000')), '+4000 coins');
      expect(
        shopSpecReward(l10n, _spec('booster_bundle')),
        '+3 Undo, +2 Clear Decoys, +2 Reveal',
      );
      expect(shopSpecReward(l10n, _spec('unlimited_hearts_24h')), '24 hours of unlimited hearts');
    });
  });

  group('purchase mode', () {
    test('debug default is fake', () {
      expect(PurchaseMode.fromDefine('', release: false), PurchaseMode.fake);
    });

    test('release default is store', () {
      expect(PurchaseMode.fromDefine('', release: true), PurchaseMode.store);
    });

    test('explicit values are honoured in debug', () {
      expect(PurchaseMode.fromDefine('fake', release: false), PurchaseMode.fake);
      expect(PurchaseMode.fromDefine('store', release: false), PurchaseMode.store);
    });

    test('case and whitespace are tolerated', () {
      expect(PurchaseMode.fromDefine(' FAKE ', release: false), PurchaseMode.fake);
      expect(PurchaseMode.fromDefine(' Store ', release: false), PurchaseMode.store);
    });

    test('unknown value falls back to the build default', () {
      expect(PurchaseMode.fromDefine('bogus', release: false), PurchaseMode.fake);
      expect(PurchaseMode.fromDefine('bogus', release: true), PurchaseMode.store);
    });

    test('release store mode is accepted', () {
      expect(PurchaseMode.fromDefine('store', release: true), PurchaseMode.store);
    });
  });

  group('models and validator', () {
    test('ReceiptValidator rejects unknown products and empty ids', () async {
      const validator = LocalReceiptValidator();
      final known = testRecordFor('coins_500', 'pid-1');
      expect(await validator.verify(known), isTrue);
      expect(await validator.verify(testRecordFor('mystery', 'pid-2')), isFalse);
      expect(await validator.verify(testRecordFor('coins_500', '')), isFalse);
    });

    test('PurchaseEvent maps every record status to one event type', () {
      final base = testRecordFor('coins_500', 'pid');
      expect(PurchaseEvent.fromRecord(base.copyWith(status: RecordStatus.pending)), isA<PurchasePending>());
      expect(PurchaseEvent.fromRecord(base.copyWith(status: RecordStatus.purchased)), isA<PurchasePurchased>());
      expect(PurchaseEvent.fromRecord(base.copyWith(status: RecordStatus.restored)), isA<PurchaseRestored>());
      expect(PurchaseEvent.fromRecord(base.copyWith(status: RecordStatus.canceled)), isA<PurchaseCanceled>());
      final failed = PurchaseEvent.fromRecord(
        base.copyWith(status: RecordStatus.error, errorMessage: 'boom'),
      );
      expect(failed, isA<PurchaseFailed>());
      expect((failed as PurchaseFailed).reason, 'boom');
    });

    test('ProcessedPurchase JSON round trips and rejects bad input', () {
      const item = ProcessedPurchase(purchaseId: 'p1', productId: 'coins_500', utcMillis: 123);
      expect(ProcessedPurchase.fromJson(item.toJson()), item);
      expect(ProcessedPurchase.fromJson(null), isNull);
      expect(ProcessedPurchase.fromJson({'id': '', 'productId': 'x'}), isNull);
      expect(ProcessedPurchase.fromJson({'id': 'p', 'productId': 5}), isNull);
      expect(
        ProcessedPurchase.fromJson({'id': 'p', 'productId': 'x', 'utcMillis': 'bad'})!.utcMillis,
        0,
      );
    });

    test('StoreCatalogResult finds products and carries unavailable info', () {
      final spec = productSpecById('coins_500')!;
      final product = StoreProduct(spec: spec, priceLabel: r'$0.99', rawPrice: 0.99, currencyCode: 'USD');
      const result = StoreCatalogResult(products: [], notFoundIds: {'x'});
      expect(result.productFor('coins_500'), isNull);
      final catalog = StoreCatalogResult(products: [product], notFoundIds: {'x'});
      expect(catalog.productFor('coins_500'), product);
      expect(catalog.productFor('other'), isNull);
      expect(const StoreCatalogResult.unavailable('offline').unavailable, isTrue);
      expect(const StoreCatalogResult.unavailable('offline').reason, 'offline');
    });

    test('PurchaseRecord copyWith keeps values and replaces fields', () {
      final record = testRecordFor('coins_500', 'pid');
      final changed = record.copyWith(status: RecordStatus.error, errorMessage: 'oops');
      expect(changed.status, RecordStatus.error);
      expect(changed.errorMessage, 'oops');
      expect(changed.productId, 'coins_500');
      expect(changed.purchaseId, 'pid');
    });
  });
}

PurchaseRecord testRecordFor(String productId, String id) => PurchaseRecord(
  productId: productId,
  purchaseId: id,
  transactionDate: null,
  status: RecordStatus.purchased,
  verification: const PurchaseVerification(
    localVerificationData: 'l',
    serverVerificationData: 's',
    source: 'test',
  ),
  pendingComplete: true,
);
