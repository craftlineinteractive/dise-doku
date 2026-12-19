import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/home/presentation/widgets/home_round_action.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../pages/pages_test_helpers.dart';

Finder homeAction(String label) => find.byWidgetPredicate(
  (widget) => widget is HomeRoundAction && widget.label == label,
);

Future<void> settle(WidgetTester tester, [int ms = 700]) async {
  await tester.pump();
  await tester.pump(Duration(milliseconds: ms));
}

/// System back through the same binding path the Android back key uses.
Future<void> systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settle(tester, 400);
}

void main() {
  late List<String> systemPopCalls;

  setUp(() {
    systemPopCalls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'SystemNavigator.pop') {
            systemPopCalls.add(call.method);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  testWidgets('splash ignores back', (tester) async {
    await pumpRoute(tester, AppRoutes.splashPath, frames: 2);
    await systemBack(tester);
    expect(find.text('DiceDoku'), findsWidgets);
    expect(find.text('PLAY'), findsNothing);
    expect(systemPopCalls, isEmpty);
    await settle(tester, 1600);
    await flushToasts(tester);
  });

  testWidgets('home first back shows toast, second back exits', (tester) async {
    await pumpRoute(tester, AppRoutes.homePath);
    await systemBack(tester);
    expect(find.text('Press back again to exit'), findsOneWidget);
    expect(systemPopCalls, isEmpty);
    await systemBack(tester);
    expect(systemPopCalls, ['SystemNavigator.pop']);
    await flushToasts(tester);
  });

  testWidgets('home window resets after 2 seconds', (tester) async {
    final time = TestClockSource(DateTime.utc(2026, 12, 19, 12));
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [clockProvider.overrideWithValue(time.clock)],
    );
    await systemBack(tester);
    time.elapse(const Duration(seconds: 3));
    await systemBack(tester);
    expect(systemPopCalls, isEmpty);
    expect(find.text('Press back again to exit'), findsWidgets);
    await flushToasts(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 400));
  });

  testWidgets('settings from home pops to home', (tester) async {
    await pumpRoute(tester, AppRoutes.homePath);
    await tester.tap(iconButton('Settings'));
    await settle(tester);
    expect(find.text('Settings'), findsWidgets);
    await systemBack(tester);
    expect(find.text('PLAY'), findsWidgets);
    expect(systemPopCalls, isEmpty);
  });

  testWidgets('shop from home pops to home', (tester) async {
    await pumpRoute(tester, AppRoutes.homePath);
    await tester.tap(homeAction('Shop'));
    await settle(tester);
    expect(find.text('Restore purchases'), findsWidgets);
    await systemBack(tester);
    expect(find.text('PLAY'), findsWidgets);
    expect(systemPopCalls, isEmpty);
  });

  testWidgets('map from home pops to home', (tester) async {
    await pumpRoute(tester, AppRoutes.homePath);
    await tester.tap(homeAction('Map'));
    await settle(tester);
    expect(find.text('Section 1'), findsWidgets);
    await systemBack(tester);
    expect(find.text('PLAY'), findsWidgets);
    expect(systemPopCalls, isEmpty);
  });

  for (final route in const [
    AppRoutes.settingsPath,
    AppRoutes.shopPath,
    AppRoutes.levelsPath,
    AppRoutes.creditsPath,
  ]) {
    testWidgets('direct $route back goes home, never exits', (tester) async {
      await pumpRoute(tester, route, frames: 6);
      await systemBack(tester);
      expect(find.text('PLAY'), findsWidgets);
      expect(systemPopCalls, isEmpty);
    });
  }

  testWidgets('game back opens the leave flow', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(7));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    // Start the attempt so back asks first.
    final game = container.read(gameControllerProvider).game!;
    final target = game.level.solution.keys.first;
    container
        .read(gameControllerProvider.notifier)
        .placeAt(DieValue(game.level.solution[target]!), target);
    await tester.pump(const Duration(milliseconds: 100));
    await systemBack(tester);
    expect(find.text('Leave level?'), findsOneWidget);
    expect(systemPopCalls, isEmpty);
  });

  testWidgets('level completed back goes home', (tester) async {
    await pumpRoute(
      tester,
      AppRoutes.levelCompleteFor(5),
      overrides: [
        initialProfileProvider.overrideWithValue(
          testProfile(currentLevel: 6, highestCompleted: 5),
        ),
      ],
      frames: 10,
    );
    expect(find.text('Completed'), findsOneWidget);
    await systemBack(tester);
    expect(find.text('PLAY'), findsWidgets);
    expect(systemPopCalls, isEmpty);
  });

  testWidgets('back closes a dismissible dialog first', (tester) async {
    await pumpRoute(tester, AppRoutes.settingsPath);
    await tester.tap(find.text('Privacy policy'));
    await pumpDialog(tester);
    expect(find.textContaining('Mock policy'), findsOneWidget);
    await systemBack(tester);
    expect(find.textContaining('Mock policy'), findsNothing);
    expect(find.text('Settings'), findsWidgets);
    expect(systemPopCalls, isEmpty);
  });

  testWidgets('back closes a bottom sheet first', (tester) async {
    await pumpRoute(tester, AppRoutes.settingsPath);
    await tester.tap(find.text('Language'));
    await pumpDialog(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('English'), findsWidgets);
    await systemBack(tester);
    expect(find.text('English'), findsNothing);
    expect(find.text('Settings'), findsWidgets);
    expect(systemPopCalls, isEmpty);
  });

  testWidgets('back is ignored by a non-dismissible dialog', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(13));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    container.read(gameControllerProvider.notifier).debugExpendMoves();
    await pumpDialog(tester);
    expect(find.text('Out of moves'), findsOneWidget);
    await systemBack(tester);
    expect(find.text('Out of moves'), findsOneWidget);
    expect(systemPopCalls, isEmpty);
  });

  testWidgets('back is ignored during the forced tutorial', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(1));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.text('Tap a die, then an empty cell to place it.'),
      findsOneWidget,
    );
    await systemBack(tester);
    expect(
      find.text('Tap a die, then an empty cell to place it.'),
      findsOneWidget,
    );
    expect(systemPopCalls, isEmpty);
  });

  testWidgets('dev route pop works normally', (tester) async {
    await pumpRoute(tester, AppRoutes.homePath);
    final router = GoRouter.of(tester.element(find.text('PLAY').first));
    router.push(AppRoutes.devGalleryPath);
    await settle(tester);
    expect(router.canPop(), isTrue);
    await systemBack(tester);
    expect(find.text('PLAY'), findsWidgets);
    expect(systemPopCalls, isEmpty);
    await tester.pump(const Duration(milliseconds: 400));
  });
}
