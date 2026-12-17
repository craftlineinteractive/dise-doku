import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

void main() {
  testWidgets('shop opens on the coins tab with the wallet and store prices', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.shopPath);

    expect(find.text('500 coins'), findsOneWidget);
    expect(find.text('1,500 coins'), findsOneWidget);
    expect(find.text('BEST VALUE'), findsOneWidget);
    expect(find.text('100'), findsOneWidget);
    expect(find.text(r'$0.99'), findsOneWidget);
    expect(find.text(r'$2.99'), findsOneWidget);
    expect(find.text(r'$5.99'), findsOneWidget);
  });

  testWidgets('boosters and special tabs swap the products', (tester) async {
    await pumpRoute(tester, AppRoutes.shopPath);

    await tester.tap(find.text('Boosters'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Booster bundle'), findsOneWidget);
    expect(find.text(r'$1.99'), findsOneWidget);
    expect(find.text('500 coins'), findsNothing);

    await tester.tap(find.text('Special'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Remove ads'), findsOneWidget);
    expect(find.text('Unlimited hearts'), findsOneWidget);
    expect(find.text(r'$3.99'), findsOneWidget);
    expect(find.text(r'$2.99'), findsOneWidget);
  });

  testWidgets('buying a coin pack grants coins and shows the reward dialog', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.shopPath);
    final container = ProviderScope.containerOf(
      tester.element(find.text('500 coins')),
    );

    await tester.tap(find.text(r'$0.99'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Purchase complete'), findsOneWidget);
    // One on the card reward line, one inside the reward dialog.
    expect(find.text('+500 coins'), findsNWidgets(2));
    expect(container.read(profileProvider).coins, 600);
    expect(container.read(profileProvider).processedPurchaseIds, hasLength(1));
  });
}
