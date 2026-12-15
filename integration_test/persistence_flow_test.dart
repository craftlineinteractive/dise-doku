
import 'package:clock/clock.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/hearts/application/hearts_controller.dart';
import 'package:disedoku/features/home/presentation/pages/home_page.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/settings/application/settings_controller.dart';
import 'package:disedoku/l10n/locale_override.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';

import 'app_harness.dart';

/// Real file store in a temp folder, real widget tree, real restarts.
/// Run with:
/// flutter test integration_test/persistence_flow_test.dart
/// -d emulator-5554 --dart-define=INITIAL_ROUTE=/home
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

  Future<void> go(WidgetTester tester, String location) async {
    final router = GoRouter.of(tester.element(find.byType(HomePage)));
    router.go(location);
    await pumpFor(tester, const Duration(seconds: 2));
  }

  Future<void> finishTutorials(WidgetTester tester) async {
    for (final label in ['Next', 'Got it']) {
      if (find.text(label).evaluate().isNotEmpty) {
        await tester.tap(find.text(label).first);
        await pumpFor(tester, const Duration(milliseconds: 400));
      }
    }
    final clearTarget = find.byKey(
      const ValueKey<String>('clear-decoys-tutorial-target'),
    );
    if (clearTarget.evaluate().isNotEmpty) {
      await tester.tap(clearTarget);
      await pumpFor(tester, const Duration(milliseconds: 500));
    }
  }

  testWidgets('a: a won level and its coins survive a restart', (tester) async {
    final dir = await tempSaveDir();
    var container = await pumpApp(tester, directory: dir);
    await go(tester, AppRoutes.gameFor(1));
    await finishTutorials(tester);

    container.read(gameControllerProvider.notifier).debugSolve();
    await pumpFor(tester, const Duration(seconds: 3));
    final profile = container.read(profileProvider);
    expect(profile.currentLevel, 2);
    expect(profile.highestCompleted, 1);
    final earned = profile.coins;
    expect(earned, greaterThan(100));

    await stopApp(tester, container);
    container = await pumpApp(tester, directory: dir);
    expect(container.read(profileProvider).currentLevel, 2);
    expect(container.read(profileProvider).coins, earned);
    expect(find.text('Level 2'), findsWidgets);
  });

  testWidgets('b: a level in progress resumes after a restart', (
    tester,
  ) async {
    final dir = await tempSaveDir();
    var container = await pumpApp(tester, directory: dir);
    // The player is on level 12.
    final profile = container.read(profileProvider);
    container.read(profileProvider.notifier).commit(profile.copyWith(currentLevel: 12));
    await container.read(writeQueueProvider).flushNow();
    await go(tester, AppRoutes.gameFor(12));
    await finishTutorials(tester);

    final controller = container.read(gameControllerProvider.notifier);
    final game = container.read(gameControllerProvider).game!;
    final target = game.level.solution.keys.first;
    final value = game.level.solution[target]!;
    final index = game.tray.indexWhere(
      (stack) => stack.value.value == value && stack.hasLeft,
    );
    await tester.tap(find.byKey(ValueKey<String>('tray-slot-$index')));
    await pumpFor(tester, const Duration(milliseconds: 200));
    await tester.tap(
      find.byKey(ValueKey<String>('cell-${target.row}-${target.col}')),
    );
    await pumpFor(tester, const Duration(milliseconds: 800));
    expect(controller.state.game!.dieAt(target), isNotNull);

    await stopApp(tester, container);
    container = await pumpApp(tester, directory: dir);
    expect(find.text('Level 12'), findsWidgets);
    await tester.tap(find.text('PLAY').first);
    await pumpFor(tester, const Duration(seconds: 3));
    final resumed = container.read(gameControllerProvider).game;
    expect(resumed, isNotNull);
    expect(resumed!.dieAt(target), isNotNull);
  });

  testWidgets('c: losing a heart stays lost after a restart', (tester) async {
    final dir = await tempSaveDir();
    final t0 = DateTime.utc(2026, 12, 15, 12);
    final clock = Clock(() => t0);
    var container = await pumpApp(tester, directory: dir, clock: clock);
    await go(tester, AppRoutes.gameFor(13));
    container.read(gameControllerProvider.notifier).debugExpendMoves();
    await pumpFor(tester, const Duration(seconds: 1));
    expect(container.read(profileProvider).hearts.count, 4);
    expect(container.read(heartsProvider).count, 4);

    await stopApp(tester, container);
    container = await pumpApp(tester, directory: dir, clock: clock);
    expect(container.read(profileProvider).hearts.count, 4);
    expect(
      container.read(profileProvider).hearts.nextRefillAtUtc,
      t0.add(const Duration(minutes: 30)).millisecondsSinceEpoch,
    );
  });

  testWidgets('d: language and a setting survive a restart', (tester) async {
    final dir = await tempSaveDir();
    var container = await pumpApp(tester, directory: dir);
    container.read(settingsProvider.notifier).setMusic(false);
    container.read(localeOverrideProvider.notifier).set(const Locale('es'));
    await pumpFor(tester, const Duration(milliseconds: 600));

    await stopApp(tester, container);
    container = await pumpApp(tester, directory: dir);
    expect(container.read(settingsProvider).music, isFalse);
    expect(container.read(localeOverrideProvider), const Locale('es'));
    await go(tester, AppRoutes.settingsPath);
    expect(find.text('Configuración'), findsOneWidget);
  });
}
