import 'package:disedoku/core/routing/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

/// Taps the first text layer of an OutlinedText button label.
Future<void> tapLabel(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).first);
}

void main() {
  testWidgets('force win shows the level complete dialog', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(7));

    await tapLabel(tester, 'Force win');
    await pumpDialog(tester);
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Level complete!'), findsOneWidget);
    expect(find.text('Next level'), findsWidgets);
    expect(find.text('MOVES 24'), findsOneWidget);

    await tapLabel(tester, 'Next level');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('Level 8'), findsWidgets);
    expect(find.text('MOVES'), findsOneWidget);
  });

  testWidgets('force lose shows the out-of-moves dialog', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(7));

    await tapLabel(tester, 'Force lose');
    await pumpDialog(tester);

    expect(find.text('Out of moves'), findsOneWidget);
    expect(find.text('Retry · 1 heart'), findsWidgets);
    expect(find.text('+3 moves · Watch ad'), findsWidgets);
  });

  testWidgets('home button asks before leaving the level', (tester) async {
    // Start at home so the level is pushed on top and can be popped again.
    await pumpRoute(tester, AppRoutes.homePath);
    await tapLabel(tester, 'PLAY');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    await tester.tap(iconButton('Home'));
    await pumpDialog(tester);

    expect(find.text('Leave level?'), findsOneWidget);

    await tapLabel(tester, 'Leave');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('MOVES'), findsNothing);
  });

  testWidgets('system back asks before leaving the level', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(7));

    await tester.binding.handlePopRoute();
    await pumpDialog(tester);

    expect(find.text('Leave level?'), findsOneWidget);
  });

  testWidgets('booster with 0 left opens the empty dialog', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(7));

    // The mock player has 1 reveal; spend it, then tap again.
    await tapLabel(tester, 'Reveal');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Reveal used (mock)'), findsOneWidget);
    await flushToasts(tester);

    await tapLabel(tester, 'Reveal');
    await pumpDialog(tester);

    expect(find.text('No reveal left'), findsOneWidget);
    expect(find.text('Watch ad · +1'), findsWidgets);
  });

  testWidgets('level 1 shows the tutorial once', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(1));
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text('Tap a die, then an empty cell to place it.'),
      findsOneWidget,
    );

    await tapLabel(tester, 'Next');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.text('Stuck? Boosters help you out of a corner.'),
      findsOneWidget,
    );

    await tapLabel(tester, 'Got it');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Got it'), findsNothing);
  });
}
