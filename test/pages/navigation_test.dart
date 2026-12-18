import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/home/presentation/widgets/home_round_action.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

Finder homeAction(String label) => find.byWidgetPredicate(
  (widget) => widget is HomeRoundAction && widget.label == label,
);

void main() {
  testWidgets('splash shows the brand, then routes to home', (tester) async {
    await pumpRoute(tester, AppRoutes.splashPath, frames: 2);
    expect(find.text('DiceDoku'), findsWidgets);
    expect(find.text('PLAY'), findsNothing);

    // Minimum splash time is 1.6 s; the route change adds the page
    // transition on top of it.
    for (var i = 0; i < 16; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('PLAY'), findsWidgets);
  });

  testWidgets('home PLAY opens the current level', (tester) async {
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [initialProfileProvider.overrideWithValue(testProfile(currentLevel: 7))],
    );
    expect(find.text('Level 7'), findsWidgets);

    await tester.tap(find.text('PLAY').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('MOVES'), findsOneWidget);
    expect(find.text('DiceDoku'), findsNothing);
  });

  testWidgets('home secondary actions reach every page', (tester) async {
    await pumpRoute(tester, AppRoutes.homePath);

    expect(homeAction('Map'), findsOneWidget);
    expect(homeAction('Levels'), findsNothing);

    await tester.tap(homeAction('Shop'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Restore purchases'), findsWidgets);

    await tester.tap(iconButton('Back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('PLAY'), findsWidgets, reason: 'back to home');
  });

  testWidgets('the Map home action opens the level map', (tester) async {
    await pumpRoute(tester, AppRoutes.homePath);
    await tester.tap(homeAction('Map'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Section 1'), findsWidgets);
    expect(find.text('404'), findsNothing);
    await tester.pump(const Duration(milliseconds: 400));
  });

  testWidgets('the level map route opens without a 404', (tester) async {
    await pumpRoute(tester, '/levels');

    expect(find.text('404'), findsNothing);
    expect(find.text('Section 1'), findsWidgets);
  });

  testWidgets('unknown route shows the game-style 404 page', (tester) async {
    await pumpRoute(tester, '/nope');

    expect(find.text('404'), findsWidgets);
    expect(find.text('Back home'), findsWidgets);
  });
}
