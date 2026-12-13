import 'package:disedoku/core/routing/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

/// The lock badges and the lock toast live in their own file: the toast queue
/// is a process-wide singleton, so a toast from another test would hide these.
void main() {
  testWidgets('locked boosters show a level badge, unlocked ones a count', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.gameFor(7));

    expect(find.text('Clear Decoys'), findsOneWidget);
    expect(find.text('Reveal'), findsOneWidget);
    expect(find.text('Lv12'), findsOneWidget);
    expect(find.text('Lv16'), findsOneWidget);
    expect(find.text('Hint'), findsOneWidget);
  });

  testWidgets('tapping a locked booster explains the level', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(7));

    await tester.tap(find.text('Reveal'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Unlocks at level 16'), findsOneWidget);

    await flushToasts(tester);
    await flushToasts(tester);
  });
}
