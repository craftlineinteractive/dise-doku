import 'package:disedoku/core/routing/app_routes.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pages/pages_test_helpers.dart';

void main() {
  testWidgets('purchase lab builds with mode, products, prices and controls', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.purchaseLabPath);

    expect(find.textContaining('mode fake'), findsOneWidget);
    expect(find.text('Products'), findsOneWidget);
    expect(find.textContaining('coins_500'), findsWidgets);
    expect(find.textContaining(r'$0.99'), findsWidgets);
    expect(
      find.byKey(const ValueKey('purchase-lab-success')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('purchase-lab-pendingThenSuccess')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('purchase-lab-next-startup')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('purchase-lab-reset-entitlements')),
      findsOneWidget,
    );
    expect(find.textContaining('purchase profile JSON'), findsOneWidget);
  });

  testWidgets('purchase lab success outcome grants the selected product', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.purchaseLabPath);

    await tester.tap(find.byKey(const ValueKey('purchase-lab-success')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.textContaining('Triggered success for remove_ads'),
      findsOneWidget,
    );
    await flushToasts(tester);
  });
}
