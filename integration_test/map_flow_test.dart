import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/hearts/domain/heart_state.dart';
import 'package:disedoku/features/home/presentation/pages/home_page.dart';
import 'package:disedoku/features/map/domain/lucky_spots.dart';
import 'package:disedoku/features/map/presentation/pages/level_map_page.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';

import 'app_harness.dart';

/// Level map flows on the emulator with a real file store:
/// flutter test integration_test/map_flow_test.dart -d emulator-5554
///   --dart-define=INITIAL_ROUTE=/home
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
  }

  testWidgets('a: fresh level 1 plays from the map and reaches level 2', (
    tester,
  ) async {
    final dir = await tempSaveDir();
    final container = await pumpApp(tester, directory: dir);
    // Home Map button opens the map.
    await tester.tap(find.text('Map'));
    await pumpFor(tester, const Duration(seconds: 2));
    expect(find.byType(LevelMapPage), findsOneWidget);
    expect(find.text('Section 1'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('map-node-1')));
    await pumpFor(tester, const Duration(milliseconds: 600));
    expect(
      find.byKey(const ValueKey<String>('map-sheet-play')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey<String>('map-sheet-play')));
    await pumpFor(tester, const Duration(seconds: 2));
    await finishTutorials(tester);
    expect(find.byType(GameHud), findsOneWidget);

    final gameContainer = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    gameContainer.read(gameControllerProvider.notifier).debugSolve();
    await pumpFor(tester, const Duration(seconds: 3));
    expect(find.text('Completed'), findsOne);
    expect(container.read(profileProvider).currentLevel, 2);
    expect(container.read(profileProvider).highestCompleted, 1);

    await tester.tap(find.text('Continue').first);
    await pumpFor(tester, const Duration(seconds: 2));
    expect(find.text('Level 2'), findsWidgets);
  });

  testWidgets('b: section 99 to 101 plays the unlock moment once', (
    tester,
  ) async {
    final dir = await tempSaveDir();
    var container = await pumpApp(tester, directory: dir);
    final p = container.read(profileProvider);
    container
        .read(profileProvider.notifier)
        .commit(
          p.copyWith(
            currentLevel: 101,
            highestCompleted: 100,
            mapSeenLevel: 100,
          ),
        );
    await container.read(writeQueueProvider).flushNow();

    await go(tester, AppRoutes.levelsPath);
    expect(find.text('Section 2'), findsWidgets);
    // The banner is in its hold window for about 1.6 s; poll for it.
    for (var i = 0; i < 20; i++) {
      if (find
          .byKey(const ValueKey<String>('map-section-banner'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
      await pumpFor(tester, const Duration(milliseconds: 100));
    }
    expect(
      find.byKey(const ValueKey<String>('map-section-banner')),
      findsOneWidget,
    );

    await pumpFor(tester, const Duration(seconds: 3));
    expect(
      find.byKey(const ValueKey<String>('map-section-banner')),
      findsNothing,
    );
    expect(container.read(profileProvider).mapSeenLevel, 101);

    // After a restart the walk and unlock do not replay.
    await stopApp(tester, container);
    container = await pumpApp(tester, directory: dir);
    await go(tester, AppRoutes.levelsPath);
    expect(find.text('Section 2'), findsWidgets);
    expect(
      find.byKey(const ValueKey<String>('map-section-banner')),
      findsNothing,
    );
    expect(container.read(profileProvider).mapSeenLevel, 101);
  });

  testWidgets('c: a lucky spot pays once and survives a restart', (
    tester,
  ) async {
    final dir = await tempSaveDir();
    final spot = LuckySpots.spotsForSection(1).last;
    var container = await pumpApp(tester, directory: dir);
    final p = container.read(profileProvider);
    container
        .read(profileProvider.notifier)
        .commit(
          p.copyWith(
            currentLevel: spot.levelAfter,
            highestCompleted: spot.levelAfter - 1,
            mapSeenLevel: spot.levelAfter,
            coins: 100,
          ),
        );
    await container.read(writeQueueProvider).flushNow();

    await go(tester, AppRoutes.levelsPath);
    final key = ValueKey<String>('map-lucky-${spot.id}');
    expect(find.byKey(key), findsOneWidget);
    await tester.tap(find.byKey(key));
    await pumpFor(tester, const Duration(milliseconds: 800));
    expect(container.read(profileProvider).coins, 100 + spot.reward);
    expect(container.read(profileProvider).luckySpotsFound, contains(spot.id));
    // A second tap pays nothing.
    await tester.tap(find.byKey(key));
    await pumpFor(tester, const Duration(milliseconds: 400));
    expect(container.read(profileProvider).coins, 100 + spot.reward);

    await stopApp(tester, container);
    container = await pumpApp(tester, directory: dir);
    await go(tester, AppRoutes.levelsPath);
    expect(container.read(profileProvider).coins, 100 + spot.reward);
    expect(container.read(profileProvider).luckySpotsFound, contains(spot.id));
    expect(find.text('1/3'), findsOneWidget);
  });

  testWidgets('d: a locked node shows the toast and no start sheet', (
    tester,
  ) async {
    final dir = await tempSaveDir();
    await pumpApp(tester, directory: dir);
    await go(tester, AppRoutes.levelsPath);
    await tester.tap(find.byKey(const ValueKey<String>('map-node-2')));
    await pumpFor(tester, const Duration(milliseconds: 400));
    expect(find.text('Complete level 1 first'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('map-sheet-play')), findsNothing);
    await pumpFor(tester, const Duration(seconds: 3));
  });

  testWidgets('e: level 11 with 0 hearts opens the out of hearts dialog', (
    tester,
  ) async {
    final dir = await tempSaveDir();
    final container = await pumpApp(tester, directory: dir);
    final p = container.read(profileProvider);
    container
        .read(profileProvider.notifier)
        .commit(
          p.copyWith(
            currentLevel: 11,
            highestCompleted: 10,
            mapSeenLevel: 11,
            hearts: const HeartState(count: 0),
          ),
        );
    await container.read(writeQueueProvider).flushNow();

    await go(tester, AppRoutes.levelsPath);
    await tester.tap(find.byKey(const ValueKey<String>('map-node-11')));
    await pumpFor(tester, const Duration(milliseconds: 600));
    await tester.tap(find.byKey(const ValueKey<String>('map-sheet-play')));
    await pumpFor(tester, const Duration(milliseconds: 800));
    expect(find.text('Out of hearts'), findsOneWidget);
    expect(find.byType(GameHud), findsNothing);
  });
}
