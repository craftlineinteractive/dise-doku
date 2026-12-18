import 'package:clock/clock.dart';
import 'package:disedoku/core/purchases/fake_purchase_gateway.dart';
import 'package:disedoku/core/purchases/product_catalog.dart';
import 'package:disedoku/core/purchases/purchase_providers.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/hearts/application/hearts_controller.dart';
import 'package:disedoku/features/home/presentation/pages/home_page.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/shop/application/shop_controller.dart';
import 'package:disedoku/shared_widgets/ads/banner_host.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';

import 'app_harness.dart';

/// Emulator purchase flows on the fake store, plus one real-store smoke test.
///
/// Fake flows:
/// flutter test integration_test/purchases_flow_test.dart -d emulator-5554 \
///   --dart-define=INITIAL_ROUTE=/home \
///   --dart-define=PURCHASE_MODE=fake --plain-name "fake"
/// Real-store smoke:
/// flutter test integration_test/purchases_flow_test.dart -d emulator-5554 \
///   --dart-define=INITIAL_ROUTE=/home \
///   --dart-define=PURCHASE_MODE=store --plain-name "smoke"
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpFor(WidgetTester tester, Duration total) async {
    const step = Duration(milliseconds: 100);
    var elapsed = Duration.zero;
    while (elapsed < total) {
      await tester.pump(step);
      elapsed += step;
    }
  }

  Future<void> go(WidgetTester tester, String location) async {
    final context = find.byType(HomePage).evaluate().isNotEmpty
        ? tester.element(find.byType(HomePage))
        : tester.element(find.byType(Navigator).first);
    GoRouter.of(context).go(location);
    await pumpFor(tester, const Duration(seconds: 2));
  }

  Future<void> waitRewardDialog(WidgetTester tester) async {
    await pumpFor(tester, const Duration(seconds: 2));
  }

  testWidgets('fake a: buy coins_500, reward dialog, restart keeps one grant', (
    tester,
  ) async {
    final dir = await tempSaveDir();
    var container = await pumpApp(tester, directory: dir);
    expect(container.read(purchaseModeProvider).name, 'fake');
    await go(tester, AppRoutes.shopPath);

    await tester.tap(find.text(r'$0.99'));
    await waitRewardDialog(tester);
    expect(find.text('Purchase complete'), findsOneWidget);
    expect(find.text('+500 coins'), findsWidgets);
    expect(container.read(profileProvider).coins, 600);
    expect(container.read(profileProvider).processedPurchaseIds, hasLength(1));

    await tester.tap(find.text('Claim'));
    await pumpFor(tester, const Duration(milliseconds: 500));
    await stopApp(tester, container);

    container = await pumpApp(tester, directory: dir);
    expect(container.read(profileProvider).coins, 600);
    expect(container.read(profileProvider).purchaseCount, 1);
    expect(container.read(profileProvider).processedPurchaseIds, hasLength(1));
    expect(find.text('600'), findsOneWidget);
  });

  testWidgets('fake b: buy remove_ads collapses the banner and hides Home no ads', (
    tester,
  ) async {
    final dir = await tempSaveDir();
    var container = await pumpApp(tester, directory: dir);
    await go(tester, AppRoutes.homePath);
    expect(tester.getSize(find.byType(BannerHost)).height, greaterThan(0));
    expect(find.text('No ads'), findsOneWidget);

    await tester.tap(find.text('No ads'));
    await pumpFor(tester, const Duration(seconds: 2));
    await tester.tap(find.text(r'$3.99'));
    await pumpFor(tester, const Duration(milliseconds: 900));
    expect(container.read(profileProvider).adsRemoved, isTrue);
    expect(find.text('Ads removed'), findsOneWidget);
    expect(tester.getSize(find.byType(BannerHost)).height, 0);

    await pumpFor(tester, const Duration(seconds: 3));
    await stopApp(tester, container);
    container = await pumpApp(tester, directory: dir);
    await go(tester, AppRoutes.homePath);
    expect(container.read(profileProvider).adsRemoved, isTrue);
    expect(tester.getSize(find.byType(BannerHost)).height, 0);
    expect(find.text('No ads'), findsNothing);
    expect(find.text('Shop'), findsOneWidget);
  });

  testWidgets('fake c: buy unlimited hearts, lose a level with no heart lost', (
    tester,
  ) async {
    final dir = await tempSaveDir();
    final t0 = DateTime.utc(2026, 12, 17, 12);
    final clock = Clock(() => t0);
    var container = await pumpApp(tester, directory: dir, clock: clock);
    await go(tester, AppRoutes.shopFor(tab: 'special'));
    await tester.tap(find.text(r'$2.99'));
    await waitRewardDialog(tester);
    expect(container.read(profileProvider).hearts.unlimitedUntilUtc,
        t0.add(const Duration(hours: 24)).millisecondsSinceEpoch);
    await pumpFor(tester, const Duration(seconds: 3));

    await go(tester, AppRoutes.gameFor(13));
    expect(find.byKey(const ValueKey('hud-hearts-infinity')), findsOneWidget);
    final before = container.read(profileProvider).hearts;
    expect(before.count, 5);
    container.read(gameControllerProvider.notifier).debugExpendMoves();
    await pumpFor(tester, const Duration(seconds: 1));
    expect(find.text('Out of moves'), findsOneWidget);
    expect(container.read(profileProvider).hearts.count, 5);
    expect(container.read(heartsProvider).count, 5);
    expect(container.read(profileProvider).hearts.nextRefillAtUtc, before.nextRefillAtUtc);
    await stopApp(tester, container);

    container = await pumpApp(tester, directory: dir, clock: clock);
    expect(container.read(profileProvider).hearts.isUnlimitedAt(t0), isTrue);
    expect(container.read(profileProvider).purchaseCount, 1);
  });

  testWidgets('fake d: queued purchase at next startup grants exactly once', (
    tester,
  ) async {
    final dir = await tempSaveDir();
    var container = await pumpApp(tester, directory: dir);
    await go(tester, AppRoutes.purchaseLabPath);
    await tester.tap(find.byKey(const ValueKey('purchase-lab-next-startup')));
    await pumpFor(tester, const Duration(milliseconds: 500));
    expect(find.textContaining('Queued remove_ads'), findsOneWidget);
    await stopApp(tester, container);

    container = await pumpApp(tester, directory: dir);
    expect(container.read(profileProvider).adsRemoved, isTrue);
    expect(container.read(profileProvider).purchaseCount, 1);
    expect(container.read(profileProvider).processedPurchaseIds, hasLength(1));
    await stopApp(tester, container);

    container = await pumpApp(tester, directory: dir);
    expect(container.read(profileProvider).purchaseCount, 1);
    expect(container.read(profileProvider).processedPurchaseIds, hasLength(1));
  });

  testWidgets('fake e: duplicate delivery grants once and completes both', (
    tester,
  ) async {
    final dir = await tempSaveDir();
    final container = await pumpApp(tester, directory: dir);
    await go(tester, AppRoutes.purchaseLabPath);
    await tester.tap(find.byKey(const ValueKey('purchase-lab-duplicateDelivery')));
    await pumpFor(tester, const Duration(seconds: 2));

    expect(container.read(profileProvider).purchaseCount, 1);
    expect(container.read(profileProvider).adsRemoved, isTrue);
    expect(container.read(profileProvider).processedPurchaseIds, hasLength(1));
    final gateway = container.read(purchaseGatewayProvider) as FakePurchaseGateway;
    expect(gateway.completedRecords, hasLength(2));
    await pumpFor(tester, const Duration(seconds: 3));
  });

  testWidgets('fake f: cancel and error give no grant and no reward', (
    tester,
  ) async {
    final dir = await tempSaveDir();
    final container = await pumpApp(tester, directory: dir);
    await go(tester, AppRoutes.shopPath);
    final gateway = container.read(purchaseGatewayProvider) as FakePurchaseGateway;

    gateway.nextOutcome = FakeOutcome.cancel;
    await tester.tap(find.text(r'$0.99'));
    await pumpFor(tester, const Duration(seconds: 2));
    expect(container.read(profileProvider).coins, 100);
    expect(container.read(profileProvider).purchaseCount, 0);
    expect(find.text('Purchase complete'), findsNothing);
    expect(container.read(shopControllerProvider).buyingProductId, isNull);

    gateway.nextOutcome = FakeOutcome.error;
    await tester.tap(find.text(r'$0.99'));
    await pumpFor(tester, const Duration(milliseconds: 700));
    expect(find.text('Purchase failed. Try again.'), findsOneWidget);
    expect(container.read(profileProvider).coins, 100);
    expect(container.read(profileProvider).purchaseCount, 0);
    expect(find.text('Purchase complete'), findsNothing);
    await pumpFor(tester, const Duration(seconds: 3));
  });

  testWidgets('smoke: real store availability and catalog report', (
    tester,
  ) async {
    final dir = await tempSaveDir();
    final container = await pumpApp(tester, directory: dir);
    final mode = container.read(purchaseModeProvider);
    expect(mode.name, 'store');
    final gateway = container.read(purchaseGatewayProvider);
    final available = await gateway.isAvailable();
    final result = await gateway.loadProducts(kProductIds);
    // Report exactly what the store says; unavailable is a valid result on an
    // emulator without a Play account or a store build.
    // ignore: avoid_print
    print(
      'REAL_STORE_SMOKE mode=${mode.name} available=$available '
      'unavailable=${result.unavailable} '
      'products=${result.products.map((p) => '${p.spec.id}:${p.priceLabel}').join(',')} '
      'notFound=${result.notFoundIds.join(',')} reason=${result.reason}',
    );
    expect(mode.name, 'store');
  });
}
