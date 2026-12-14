import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

const ValueKey<String> _sceneKey = ValueKey<String>('golden-scene');

Future<void> _pumpScene(WidgetTester tester, String route) async {
  tester.view.physicalSize = const Size(420, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    KeyedSubtree(
      key: _sceneKey,
      child: routerApp(initialLocation: route),
    ),
  );
  await tester.pump();
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
  // Let the real asset I/O for the icons finish, then paint once more.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 120)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

Future<void> _expectGolden(WidgetTester tester, String name) async {
  // Dialogs build after the scene prelude; give their icon I/O a real slice.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 150)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));

  await expectLater(
    find.byKey(_sceneKey),
    matchesGoldenFile('goldens/$name.png'),
  );
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('home', (tester) async {
    await _pumpScene(tester, AppRoutes.homePath);
    await _expectGolden(tester, 'home');
  });

  testWidgets('shop coins tab', (tester) async {
    await _pumpScene(tester, AppRoutes.shopPath);
    await _expectGolden(tester, 'shop_coins');
  });

  testWidgets('settings', (tester) async {
    await _pumpScene(tester, AppRoutes.settingsPath);
    await _expectGolden(tester, 'settings');
  });

  for (final level in const [2, 5]) {
    testWidgets('game level $level', (tester) async {
      await _pumpScene(tester, AppRoutes.gameFor(level));
      await _expectGolden(tester, 'game_level$level');
    });
  }

  testWidgets('level completed screen', (tester) async {
    await _pumpScene(tester, AppRoutes.gameFor(7));
    ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    ).read(gameControllerProvider.notifier).debugSolve();
    await pumpDialog(tester);
    // The board finishes first, then the completed screen opens.
    await tester.pump(const Duration(milliseconds: 700));
    await pumpDialog(tester);
    await tester.pump(const Duration(milliseconds: 1200));
    await _expectGolden(tester, 'level_complete');
  });

  testWidgets('lose dialog', (tester) async {
    // Level 13 is the first level with a move budget.
    await _pumpScene(tester, AppRoutes.gameFor(13));
    ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    ).read(gameControllerProvider.notifier).debugExpendMoves();
    await pumpDialog(tester);
    await _expectGolden(tester, 'lose_dialog');
  });

  testWidgets('language sheet', (tester) async {
    await _pumpScene(tester, AppRoutes.settingsPath);
    await tester.tap(find.text('Language'));
    await pumpDialog(tester);
    await tester.pump(const Duration(milliseconds: 400));
    await _expectGolden(tester, 'language_sheet');
  });

  testWidgets('daily reward dialog', (tester) async {
    await _pumpScene(tester, AppRoutes.homePath);
    await tester.tap(find.text('Reward'));
    await pumpDialog(tester);
    await tester.pump(const Duration(milliseconds: 600));
    await _expectGolden(tester, 'daily_reward');
  });
}
