import 'dart:io';

import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/home/presentation/pages/home_page.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/shared_widgets/feedback/confetti_layer.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';

import 'app_harness.dart';

/// Real taps on the emulator with the Lottie layer in place.
/// Run with: flutter test integration_test/lottie_flow_test.dart
///   -d emulator-5554 --dart-define=INITIAL_ROUTE=/home
/// Add --dart-define=FORCE_LOTTIE_FALLBACK=true for the forced fallback run.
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

  late Directory saveDir;

  setUp(() async {
    saveDir = await Directory.systemTemp.createTemp('dicedoku_lottie_');
  });

  tearDown(() async {
    if (await saveDir.exists()) await saveDir.delete(recursive: true);
  });

  Future<GoRouter> startAtHome(WidgetTester tester) async {
    await pumpApp(tester, directory: saveDir);
    return GoRouter.of(tester.element(find.byType(HomePage)));
  }

  Future<void> dismissTutorial(WidgetTester tester) async {
    if (find.text('Next').evaluate().isNotEmpty) {
      await tester.tap(find.text('Next').first);
      await pumpFor(tester, const Duration(milliseconds: 400));
    }
    if (find.text('Got it').evaluate().isNotEmpty) {
      await tester.tap(find.text('Got it').first);
      await pumpFor(tester, const Duration(milliseconds: 400));
    }
  }

  Future<ProviderContainer> solveByTaps(WidgetTester tester) async {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    final game = container.read(gameControllerProvider).game!;
    final tray = game.tray;
    for (final entry in game.level.solution.entries) {
      final value = entry.value;
      final index = tray.indexWhere(
        (stack) => stack.value.value == value && stack.hasLeft,
      );
      expect(index, isNonNegative, reason: 'a tray die of $value');
      if (container.read(gameControllerProvider).selectedValue?.value !=
          value) {
        await tester.tap(find.byKey(ValueKey<String>('tray-slot-$index')));
        await tester.pump(const Duration(milliseconds: 120));
      }
      await tester.tap(
        find.byKey(ValueKey<String>('cell-${entry.key.row}-${entry.key.col}')),
      );
      await tester.pump(const Duration(milliseconds: 180));
    }
    return container;
  }

  testWidgets('a: level 1 pointer, win by taps, completed screen confetti layer',
      (tester) async {
    final router = await startAtHome(tester);
    router.go(AppRoutes.gameFor(1));
    await pumpFor(tester, const Duration(seconds: 2));

    // The level 1 tutorial shows the pointer at the spotlight target.
    expect(find.text('Tap a die, then an empty cell to place it.'), findsOneWidget);
    expect(find.byKey(const ValueKey('tutorial-hand')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('game-lottie-tutorial_hand-fallback')),
      findsOneWidget,
      reason: 'no Lottie file ships yet, so the pointer is the fallback',
    );
    await dismissTutorial(tester);

    final container = await solveByTaps(tester);
    await pumpFor(tester, const Duration(milliseconds: 2800));
    expect(
      container.read(gameControllerProvider).game!.status,
      GameStatus.won,
    );
    expect(find.text('Completed'), findsOneWidget);

    // Confetti and sparkles layers are mounted; with no shipped file the
    // confetti shows its ConfettiLayer fallback.
    expect(find.byKey(const ValueKey('level-complete-confetti')), findsOneWidget);
    expect(find.byKey(const ValueKey('level-complete-sparkles')), findsOneWidget);
    expect(find.byType(ConfettiLayer), findsOneWidget);
    expect(
      find.byKey(const ValueKey('game-lottie-confetti_burst-fallback')),
      findsOneWidget,
    );
    // Continue is not blocked by the confetti overlay.
    await tester.tap(find.text('Continue').first);
    await pumpFor(tester, const Duration(seconds: 2));
    expect(find.text('Level 2'), findsWidgets);
  });

  testWidgets('b: level 19 profile, win 20 by taps, open chest, coins credited',
      (tester) async {
    final router = await startAtHome(tester);
    final homeContainer = ProviderScope.containerOf(
      tester.element(find.byType(HomePage)),
    );
    final profile = homeContainer.read(profileProvider);
    homeContainer.read(profileProvider.notifier).commit(
          profile.copyWith(
            currentLevel: 19,
            highestCompleted: 19,
            coins: 100,
            level1TutorialSeen: true,
          ),
        );
    await tester.pump();
    router.go(AppRoutes.gameFor(20));
    await pumpFor(tester, const Duration(seconds: 2));

    final container = await solveByTaps(tester);
    await pumpFor(tester, const Duration(milliseconds: 2800));
    expect(
      container.read(gameControllerProvider).game!.status,
      GameStatus.won,
    );
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Tap to open'), findsOneWidget);

    final coinsBefore = container.read(profileProvider).coins;

    await tester.tap(find.byKey(const ValueKey('chest-tap')));
    await pumpFor(tester, const Duration(milliseconds: 1500));
    expect(find.text('Chest reward'), findsOneWidget);
    expect(find.text('+120'), findsOneWidget);

    await tester.tap(find.text('Got it').first);
    await pumpFor(tester, const Duration(milliseconds: 600));
    final player = container.read(profileProvider);
    expect(player.coins, coinsBefore + 120);
    expect(player.pendingChests, 0);
    expect(player.chestsOpened, 1);
  });
}
