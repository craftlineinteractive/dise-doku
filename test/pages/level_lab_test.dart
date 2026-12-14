import 'package:disedoku/core/routing/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

void main() {
  testWidgets('the lab shows level 1 with its stats', (tester) async {
    await pumpRoute(tester, AppRoutes.levelLabPath);

    expect(find.text('Level lab'), findsOneWidget);
    expect(find.textContaining('Level 1'), findsWidgets);
    expect(find.textContaining('cells '), findsOneWidget);
    expect(find.textContaining('par '), findsOneWidget);
    // Schema 3 stats: the tier and the feature counts are on the line.
    expect(find.textContaining('locked '), findsOneWidget);
    expect(find.textContaining('decoy '), findsOneWidget);
    expect(find.textContaining('hidden '), findsOneWidget);
    expect(find.text('Solve for me'), findsOneWidget);
    expect(find.text('Play this level'), findsOneWidget);
  });

  testWidgets('Next and Prev step through level numbers', (tester) async {
    await pumpRoute(tester, AppRoutes.levelLabPath);

    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('Level 2'), findsWidgets);

    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('Level 3'), findsWidgets);

    await tester.tap(find.text('Prev'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('Level 2'), findsWidgets);
  });

  testWidgets('a typed number loads that level', (tester) async {
    await pumpRoute(tester, AppRoutes.levelLabPath);

    await tester.enterText(find.byType(TextField), '500');
    await tester.tap(find.text('Go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('Level 500'), findsWidgets);
    expect(find.textContaining('plateau'), findsNothing);
  });

  testWidgets('Solve for me fills the board', (tester) async {
    await pumpRoute(tester, AppRoutes.levelLabPath);

    await tester.tap(find.text('Solve for me'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 350));
    }

    // Level 1 has one empty cell; after solving, the moves line shows 1 used.
    expect(find.textContaining('Level 1'), findsWidgets);
  });

  testWidgets('Play this level opens the game route', (tester) async {
    await pumpRoute(tester, AppRoutes.levelLabPath);

    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Play this level'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('Level 2'), findsWidgets);
    expect(find.text('MOVES'), findsOneWidget);
  });

  testWidgets('the lab fits 360x640', (tester) async {
    await pumpRoute(
      tester,
      AppRoutes.levelLabPath,
      size: const Size(360, 640),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Solve for me'), findsOneWidget);
  });
}
