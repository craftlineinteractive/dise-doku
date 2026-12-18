import 'dart:async';

import 'package:disedoku/core/ads/ad_sdk.dart';
import 'package:disedoku/core/ads/ads_gate.dart';
import 'package:disedoku/core/ads/ads_mode.dart';
import 'package:disedoku/core/ads/ads_providers.dart';
import 'package:disedoku/core/ads/consent_service.dart';
import 'package:disedoku/core/purchases/fake_purchase_gateway.dart';
import 'package:disedoku/core/purchases/product_catalog.dart';
import 'package:disedoku/core/purchases/purchase_models.dart';
import 'package:disedoku/core/purchases/purchase_providers.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/hearts/application/hearts_controller.dart';
import 'package:disedoku/features/home/presentation/pages/home_page.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/shop/presentation/pages/shop_page.dart';
import 'package:disedoku/features/shop/presentation/widgets/shop_item_card.dart';
import 'package:disedoku/shared_widgets/ads/banner_host.dart';
import 'package:disedoku/shared_widgets/buttons/game_button.dart';
import 'package:disedoku/shared_widgets/controls/game_tab_bar.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../ads/fakes.dart';
import '../pages/pages_test_helpers.dart';
import 'purchase_test_helpers.dart';

ProductSpec _spec(String id) => productSpecById(id)!;

class _DelayedCatalogGateway extends FakePurchaseGateway {
  final Completer<StoreCatalogResult> catalog = Completer<StoreCatalogResult>();

  @override
  Future<StoreCatalogResult> loadProducts(Set<String> ids) => catalog.future;
}

Future<void> _pumpPurchaseFrames(WidgetTester tester, [int frames = 8]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

void main() {
  group('shop states and store labels', () {
    testWidgets('loading shows the loader, then products appear', (tester) async {
      final gateway = _DelayedCatalogGateway();
      final catalog = await FakePurchaseGateway().loadProducts(kProductIds);
      await pumpRoute(
        tester,
        AppRoutes.shopPath,
        overrides: [purchaseGatewayProvider.overrideWithValue(gateway)],
      );
      expect(find.text('Loading products...'), findsOneWidget);
      expect(find.text('500 coins'), findsNothing);

      gateway.catalog.complete(catalog);
      await _pumpPurchaseFrames(tester);
      expect(find.text('500 coins'), findsOneWidget);
      expect(find.text(r'$0.99'), findsOneWidget);
    });

    testWidgets('prices come from the store label, not the app', (tester) async {
      final gateway = FakePurchaseGateway(
        priceLabels: {
          'coins_500': '€0.89',
          'coins_1500': '€2.49',
          'coins_4000': '€4.99',
        },
      );
      await pumpRoute(
        tester,
        AppRoutes.shopPath,
        overrides: [purchaseGatewayProvider.overrideWithValue(gateway)],
      );
      expect(find.text('€0.89'), findsOneWidget);
      expect(find.text('€2.49'), findsOneWidget);
      expect(find.text('€4.99'), findsOneWidget);
      expect(find.text(r'$0.99'), findsNothing);
    });

    testWidgets('unavailable store shows the flat panel and Retry recovers', (tester) async {
      final gateway = FakePurchaseGateway();
      await gateway.setAvailable(false);
      await pumpRoute(
        tester,
        AppRoutes.shopPath,
        overrides: [purchaseGatewayProvider.overrideWithValue(gateway)],
      );
      expect(find.text('Store not available'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('500 coins'), findsNothing);

      await gateway.setAvailable(true);
      await tester.tap(find.text('Retry'));
      await _pumpPurchaseFrames(tester);
      expect(find.text('500 coins'), findsOneWidget);
      expect(find.text(r'$0.99'), findsOneWidget);
    });

    testWidgets('a product missing from the store is dimmed and unavailable', (tester) async {
      final gateway = FakePurchaseGateway();
      gateway.notFoundIds.add('coins_500');
      await pumpRoute(
        tester,
        AppRoutes.shopPath,
        overrides: [purchaseGatewayProvider.overrideWithValue(gateway)],
      );
      expect(find.text('Not available'), findsOneWidget);
      expect(find.text(r'$0.99'), findsNothing);
      expect(find.text('1,500 coins'), findsOneWidget);
      final card = find.ancestor(
        of: find.text('500 coins'),
        matching: find.byType(ShopItemCard),
      );
      final opacity = tester.widget<Opacity>(
        find.descendant(of: card, matching: find.byType(Opacity)).first,
      );
      expect(opacity.opacity, lessThan(1));
    });

    testWidgets('owned remove ads shows Owned and a disabled button', (tester) async {
      final profile = testProfile(
        adsRemoved: true,
      ).copyWith(entitlementsOwned: {'remove_ads'});
      await pumpRoute(
        tester,
        AppRoutes.shopPath,
        overrides: [initialProfileProvider.overrideWithValue(profile)],
      );
      await tester.tap(find.text('Special'));
      await _pumpPurchaseFrames(tester, 2);
      expect(find.text('Owned'), findsOneWidget);
      expect(find.text(r'$3.99'), findsNothing);
      final buttons = tester.widgetList<GameButton>(
        find.descendant(
          of: find.byType(ShopItemCard),
          matching: find.byType(GameButton),
        ),
      );
      final owned = buttons.firstWhere((b) => b.label == 'Owned');
      expect(owned.isDisabled, isTrue);
      expect(owned.onPressed, isNull);
    });

    testWidgets('buying shows the spinner on the button and ignores double taps', (tester) async {
      final gateway = HookedGateway(holdBuy: true);
      await pumpRoute(
        tester,
        AppRoutes.shopPath,
        overrides: [purchaseGatewayProvider.overrideWithValue(gateway)],
      );
      await tester.tap(find.text(r'$0.99'));
      await tester.tap(find.text(r'$0.99'), warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(gateway.startedBuyProductIds, ['coins_500']);
      final buttons = tester.widgetList<GameButton>(
        find.descendant(
          of: find.byType(ShopItemCard),
          matching: find.byType(GameButton),
        ),
      );
      expect(buttons.where((b) => b.isLoading), hasLength(1));

      gateway.buyCompleter!.complete(false);
      await _pumpPurchaseFrames(tester, 4);
      await flushToasts(tester);
    });

    testWidgets('pending shows Waiting for payment, then the reward dialog', (tester) async {
      final gateway = FakePurchaseGateway(
        pendingDelay: const Duration(milliseconds: 500),
      )..nextOutcome = FakeOutcome.pendingThenSuccess;
      await pumpRoute(
        tester,
        AppRoutes.shopPath,
        overrides: [purchaseGatewayProvider.overrideWithValue(gateway)],
      );
      await tester.tap(find.text(r'$0.99'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Waiting for payment'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 600));
      await _pumpPurchaseFrames(tester, 3);
      expect(find.text('Purchase complete'), findsOneWidget);
      expect(find.text('+500 coins'), findsNWidgets(2));
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ShopPage)),
      );
      expect(container.read(profileProvider).coins, 600);
      await tester.tap(find.text('Claim'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    });

    testWidgets('wallet updates live after a coin grant', (tester) async {
      await pumpRoute(tester, AppRoutes.shopPath);
      expect(find.text('100'), findsOneWidget);
      await tester.tap(find.text(r'$0.99'));
      await _pumpPurchaseFrames(tester, 4);
      expect(find.text('600'), findsOneWidget);
      await tester.tap(find.text('Claim'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    });

    testWidgets('booster bundle purchase shows the bundle reward dialog', (tester) async {
      await pumpRoute(tester, AppRoutes.shopPath);
      await tester.tap(find.text('Boosters'));
      await _pumpPurchaseFrames(tester, 2);
      await tester.tap(find.text(r'$1.99'));
      await _pumpPurchaseFrames(tester, 4);
      expect(find.text('Booster bundle'), findsWidgets);
      expect(find.text('+3 / +2 / +2'), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ShopPage)),
      );
      expect(container.read(profileProvider).purchaseCount, 1);
      await tester.tap(find.text('Claim'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    });
  });

  group('entry points and restore', () {
    testWidgets('Home Remove Ads opens the Special tab at the remove_ads card', (tester) async {
      await pumpRoute(tester, AppRoutes.homePath);
      await tester.tap(find.text('No ads'));
      await _pumpPurchaseFrames(tester);
      expect(find.byType(ShopPage), findsOneWidget);
      final tabBar = tester.widget<GameTabBar>(find.byType(GameTabBar));
      expect(tabBar.selectedIndex, ShopTab.special.index);
      expect(find.text('Remove ads'), findsOneWidget);
      expect(find.text('Unlimited hearts'), findsOneWidget);
      expect(find.text(r'$3.99'), findsOneWidget);
      expect(find.text('500 coins'), findsNothing);
    });

    testWidgets('Home Remove Ads button is hidden when owned', (tester) async {
      await pumpRoute(
        tester,
        AppRoutes.homePath,
        overrides: [
          initialProfileProvider.overrideWithValue(
            testProfile(adsRemoved: true),
          ),
        ],
      );
      expect(find.text('No ads'), findsNothing);
      expect(find.text('Shop'), findsOneWidget);
      expect(find.text('Reward'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Settings restore with nothing shows the nothing toast', (tester) async {
      await pumpRoute(tester, AppRoutes.settingsPath);
      await tester.tap(find.text('Restore purchases'));
      await tester.pump();
      expect(find.text('Restoring...'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Nothing to restore'), findsOneWidget);
      await flushToasts(tester);
    });

    testWidgets('Settings restore brings back remove ads and shows the count', (tester) async {
      final gateway = FakePurchaseGateway();
      await gateway.trigger(FakeOutcome.alreadyOwned, _spec('remove_ads'));
      await pumpRoute(
        tester,
        AppRoutes.settingsPath,
        overrides: [purchaseGatewayProvider.overrideWithValue(gateway)],
      );
      await tester.tap(find.text('Restore purchases'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      // The remove_ads grant toast shows first; the restore result follows.
      await flushToasts(tester);
      expect(find.textContaining('Restored 1'), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomePage).evaluate().isEmpty
            ? find.text('Restore purchases')
            : find.byType(HomePage)),
      );
      expect(container.read(profileProvider).adsRemoved, isTrue);
      await flushToasts(tester);
    });

    testWidgets('Settings restore when the store is unavailable shows the state toast', (tester) async {
      final gateway = FakePurchaseGateway();
      await gateway.setAvailable(false);
      await pumpRoute(
        tester,
        AppRoutes.settingsPath,
        overrides: [purchaseGatewayProvider.overrideWithValue(gateway)],
      );
      await tester.tap(find.text('Restore purchases'));
      await tester.pump();
      await _pumpPurchaseFrames(tester, 4);
      expect(find.text('Store not available'), findsOneWidget);
      await flushToasts(tester);
    });

    testWidgets('Shop restore with an owned purchase shows the restored toast', (tester) async {
      final gateway = FakePurchaseGateway();
      await gateway.trigger(FakeOutcome.alreadyOwned, _spec('remove_ads'));
      await pumpRoute(
        tester,
        AppRoutes.shopPath,
        overrides: [purchaseGatewayProvider.overrideWithValue(gateway)],
      );
      await tester.tap(find.text('Restore purchases'));
      await tester.pump();
      expect(find.text('Restoring...'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 400));
      // The remove_ads grant toast shows first; the restore result follows.
      await flushToasts(tester);
      expect(find.textContaining('Restored 1'), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ShopPage)),
      );
      expect(container.read(profileProvider).adsRemoved, isTrue);
      await flushToasts(tester);
    });

    testWidgets('shop tab follows a new tab deep link on the same route', (tester) async {
      await pumpRoute(tester, AppRoutes.shopPath);
      final context = tester.element(find.byType(ShopPage));
      GoRouter.of(context).go(AppRoutes.shopFor(tab: 'special'));
      await _pumpPurchaseFrames(tester, 4);
      expect(find.text('Remove ads'), findsOneWidget);
      expect(find.text('500 coins'), findsNothing);

      GoRouter.of(context).go(AppRoutes.shopPath);
      await _pumpPurchaseFrames(tester, 4);
      expect(find.text('500 coins'), findsOneWidget);
      expect(find.text('Remove ads'), findsNothing);
    });

    testWidgets('NoHeartsDialog Unlimited hearts button opens the Special tab', (tester) async {
      final t0 = DateTime.utc(2026, 12, 15, 12);
      await pumpRoute(
        tester,
        AppRoutes.homePath,
        overrides: [
          clockProvider.overrideWithValue(TestClockSource(t0).clock),
          initialProfileProvider.overrideWithValue(
            testProfile(
              currentLevel: 11,
              hearts: 0,
              heartState: heartsWithTimer(0, t0),
            ),
          ),
        ],
      );
      await tester.tap(find.text('PLAY').first);
      await pumpDialog(tester);
      expect(find.text('Unlimited hearts'), findsOneWidget);
      await tester.tap(find.text('Unlimited hearts'));
      await _pumpPurchaseFrames(tester);
      expect(find.byType(ShopPage), findsOneWidget);
      final tabBar = tester.widget<GameTabBar>(find.byType(GameTabBar));
      expect(tabBar.selectedIndex, ShopTab.special.index);
      expect(find.text('Remove ads'), findsOneWidget);
      expect(find.text('500 coins'), findsNothing);
    });
  });

  group('remove ads and unlimited hearts live', () {
    testWidgets('remove ads flips AdsGate, collapses the banner and keeps rewarded ads', (tester) async {
      final gateway = FakePurchaseGateway();
      final sdk = FakeAdSdk();
      await pumpRoute(
        tester,
        AppRoutes.homePath,
        size: const Size(360, 640),
        overrides: [
          adsModeProvider.overrideWithValue(AdsMode.test),
          adSdkProvider.overrideWithValue(sdk),
          purchaseGatewayProvider.overrideWithValue(gateway),
        ],
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomePage)),
      );
      container.read(adsRuntimeProvider.notifier)
        ..setConsent(const ConsentState.granted())
        ..setSdkInitialized(true)
        ..setBannerSize(const AdSizeInfo(width: 360, height: 58));
      await tester.pump();
      expect(tester.getSize(find.byType(BannerHost)).height, 58);
      final hostBefore = tester.state(find.byType(BannerHost));

      await gateway.trigger(FakeOutcome.success, _spec('remove_ads'));
      await _pumpPurchaseFrames(tester, 4);

      expect(container.read(profileProvider).adsRemoved, isTrue);
      expect(tester.getSize(find.byType(BannerHost)).height, 0);
      expect(container.read(adsGateProvider).adsAllowed, isFalse);
      expect(container.read(adsGateProvider).rewardedAllowed, isTrue);
      expect(
        identical(tester.state(find.byType(BannerHost)), hostBefore),
        isTrue,
      );
      expect(find.text('No ads'), findsNothing);
      await flushToasts(tester);
    });

    testWidgets('unlimited hearts shows the infinity chip on Home and in game', (tester) async {
      final t0 = DateTime.utc(2026, 12, 15, 12);
      final unlimited = testProfile().copyWith(
        hearts: testProfile().hearts.copyWith(
          unlimitedUntilUtc: t0.add(const Duration(hours: 24)).millisecondsSinceEpoch,
        ),
      );
      await pumpRoute(
        tester,
        AppRoutes.homePath,
        overrides: [
          clockProvider.overrideWithValue(TestClockSource(t0).clock),
          initialProfileProvider.overrideWithValue(unlimited),
        ],
      );
      expect(find.text('∞'), findsOneWidget);
      expect(find.text('5/5'), findsNothing);

      final time = TestClockSource(t0);
      await pumpRoute(
        tester,
        AppRoutes.gameFor(13),
        overrides: [
          clockProvider.overrideWithValue(time.clock),
          initialProfileProvider.overrideWithValue(unlimited),
        ],
      );
      expect(find.byKey(const ValueKey('hud-hearts-infinity')), findsOneWidget);
    });

    testWidgets('a loss during unlimited hearts loses no heart and opens the dialog', (tester) async {
      final t0 = DateTime.utc(2026, 12, 15, 12);
      final unlimited = testProfile(hearts: 2).copyWith(
        hearts: testProfile(hearts: 2).hearts.copyWith(
          unlimitedUntilUtc: t0.add(const Duration(hours: 24)).millisecondsSinceEpoch,
          nextRefillAtUtc: t0.add(const Duration(minutes: 30)).millisecondsSinceEpoch,
          lastSeenUtc: t0.millisecondsSinceEpoch,
        ),
      );
      await pumpRoute(
        tester,
        AppRoutes.gameFor(13),
        overrides: [
          clockProvider.overrideWithValue(TestClockSource(t0).clock),
          initialProfileProvider.overrideWithValue(unlimited),
        ],
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(GameHud)),
      );
      final heartsBefore = container.read(profileProvider).hearts;
      container.read(gameControllerProvider.notifier).debugExpendMoves();
      await pumpDialog(tester);

      expect(find.text('Out of moves'), findsOneWidget);
      expect(container.read(profileProvider).hearts.count, 2);
      expect(container.read(heartsProvider).count, 2);
      expect(
        container.read(profileProvider).hearts.unlimitedUntilUtc,
        heartsBefore.unlimitedUntilUtc,
      );
      expect(
        container.read(profileProvider).hearts.nextRefillAtUtc,
        heartsBefore.nextRefillAtUtc,
      );
      expect(find.byKey(const ValueKey('hud-hearts-infinity')), findsOneWidget);
    });
  });
}
