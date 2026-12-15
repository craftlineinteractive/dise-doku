import 'package:disedoku/core/routing/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

void main() {
  testWidgets('shop opens on the coins tab with the wallet', (tester) async {
    await pumpRoute(tester, AppRoutes.shopPath);

    expect(find.text('500 coins'), findsOneWidget);
    expect(find.text('1,500 coins'), findsOneWidget);
    expect(find.text('BEST VALUE'), findsOneWidget);
    expect(find.text('100'), findsOneWidget);
  });

  testWidgets('boosters and special tabs swap the products', (tester) async {
    await pumpRoute(tester, AppRoutes.shopPath);

    await tester.tap(find.text('Boosters'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('5 hints'), findsOneWidget);
    expect(find.text('500 coins'), findsNothing);

    await tester.tap(find.text('Special'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Remove ads'), findsOneWidget);
    expect(find.text('Unlimited hearts'), findsOneWidget);
  });

  testWidgets('purchase buttons only show a toast', (tester) async {
    await pumpRoute(tester, AppRoutes.shopPath);

    await tester.tap(find.text(r'$1.99').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Purchase flow not connected yet'), findsOneWidget);
    await flushToasts(tester);
  });
}
