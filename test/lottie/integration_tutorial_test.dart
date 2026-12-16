import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/theme/app_spacing.dart';
import 'package:disedoku/features/game/presentation/widgets/clear_decoys_tutorial.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_cache.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_policy.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_role.dart';
import 'package:disedoku/shared_widgets/overlays/tutorial_overlay.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart' hide LottieCache;

import '../pages/pages_test_helpers.dart';
import 'lottie_fixtures.dart';
import 'lottie_test_app.dart';

void main() {
  late LottieComposition composition;

  setUpAll(() async {
    composition = await testComposition(frames: 60);
  });

  Widget overlayApp(
    ProviderContainer container, {
    required GlobalKey targetKey,
    required VoidCallback onDone,
    required VoidCallback onBackgroundTap,
  }) =>
      lottieApp(
        container,
        SizedBox(
          width: 360,
          height: 640,
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onBackgroundTap,
                  child: const SizedBox.expand(),
                ),
              ),
              Positioned(
                left: 100,
                top: 300,
                width: 80,
                height: 80,
                child: SizedBox(key: targetKey, width: 80, height: 80),
              ),
              Positioned.fill(
                child: TutorialOverlay(
                  steps: [
                    TutorialStep(targetKey: targetKey, text: 'Tap the die'),
                  ],
                  onDone: onDone,
                ),
              ),
            ],
          ),
        ),
      );

  Offset expectedPointerTopLeft() {
    final spotlight = (const Offset(100, 300) & const Size(80, 80))
        .inflate(AppSpacing.sm);
    return Offset(spotlight.center.dx - 22, spotlight.bottom - 6);
  }

  testWidgets('tutorial_hand loops at the spotlight and blocks other input', (
    tester,
  ) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition),
    );
    addTearDown(container.dispose);
    final targetKey = GlobalKey();
    var done = 0;
    var backgroundTaps = 0;
    await tester.pumpWidget(
      overlayApp(
        container,
        targetKey: targetKey,
        onDone: () => done++,
        onBackgroundTap: () => backgroundTaps++,
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('tutorial-hand')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('game-lottie-tutorial_hand-play')),
      findsOneWidget,
    );
    expect(find.text('Tap the die'), findsOneWidget);
    expect(container.read(lottiePolicyProvider).activeCount, 1);
    final topLeft = tester.getTopLeft(
      find.byKey(const ValueKey('tutorial-hand')),
    );
    expect(topLeft.dx, closeTo(expectedPointerTopLeft().dx, 0.01));
    expect(topLeft.dy, closeTo(expectedPointerTopLeft().dy, 0.01));

    // A tap on the spotlight does not reach the widget below the overlay.
    await tester.tapAt(const Offset(140, 340));
    await tester.pump();
    expect(backgroundTaps, 0);
    expect(done, 0);

    await tester.tap(find.text('Got it'));
    await tester.pump();
    expect(done, 1);

    await tester.pumpWidget(lottieApp(container, const SizedBox()));
    await tester.pump();
    expect(container.read(lottiePolicyProvider).activeCount, 0);
  });

  testWidgets('missing file shows the code-drawn bobbing hand fallback', (
    tester,
  ) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => null, log: (_) {}),
    );
    addTearDown(container.dispose);
    final targetKey = GlobalKey();
    await tester.pumpWidget(
      overlayApp(
        container,
        targetKey: targetKey,
        onDone: () {},
        onBackgroundTap: () {},
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.byKey(const ValueKey('game-lottie-tutorial_hand-fallback')),
      findsOneWidget,
    );
    expect(find.byType(Lottie), findsNothing);
    final topLeft = tester.getTopLeft(
      find.byKey(const ValueKey('tutorial-hand')),
    );
    expect(topLeft.dx, closeTo(expectedPointerTopLeft().dx, 0.01));
    expect(topLeft.dy, closeTo(expectedPointerTopLeft().dy, 0.01));
    expect(container.read(lottiePolicyProvider).activeCount, 0);
  });

  testWidgets('reduce motion shows a still pointer and no ticker', (
    tester,
  ) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition),
      reduceMotion: true,
    );
    addTearDown(container.dispose);
    final targetKey = GlobalKey();
    await tester.pumpWidget(
      overlayApp(
        container,
        targetKey: targetKey,
        onDone: () {},
        onBackgroundTap: () {},
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(
      find.byKey(const ValueKey('game-lottie-tutorial_hand-stillFrame')),
      findsOneWidget,
    );
    expect(container.read(lottiePolicyProvider).activeCount, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('level 1 tutorial preloads and shows the pointer', (
    tester,
  ) async {
    final cache = LottieCache(loader: (_) async => composition, log: (_) {});
    await pumpRoute(
      tester,
      AppRoutes.gameFor(1),
      overrides: [lottieCacheProvider.overrideWithValue(cache)],
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    await tester.pump();
    expect(find.text('Tap a die, then an empty cell to place it.'), findsOne);
    expect(find.byKey(const ValueKey('tutorial-hand')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('game-lottie-tutorial_hand-play')),
      findsOneWidget,
    );
    expect(cache.loadCount(LottieRole.tutorialHand), 1);
    // Finishing the tutorial removes the pointer and frees its slot.
    await tester.tap(find.text('Next').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Got it').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const ValueKey('tutorial-hand')), findsNothing);
  });

  testWidgets('Clear Decoys tutorial uses the same pointer and still blocks', (
    tester,
  ) async {
    final cache = LottieCache(loader: (_) async => composition, log: (_) {});
    await pumpRoute(
      tester,
      AppRoutes.gameFor(12),
      size: const Size(390, 844),
      overrides: [lottieCacheProvider.overrideWithValue(cache)],
    );
    expect(find.byType(ClearDecoysTutorial), findsOne);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('tutorial-hand')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('game-lottie-tutorial_hand-play')),
      findsOneWidget,
    );
    expect(cache.loadCount(LottieRole.tutorialHand), 1);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    await tester.tap(find.text('Hint').last, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));
    expect(container.read(lottiePolicyProvider).activeCount, 1);
    // The spotlight over Clear Decoys still ends the tutorial.
    await tester.tap(
      find.byKey(const ValueKey('clear-decoys-tutorial-target')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ClearDecoysTutorial), findsNothing);
    expect(container.read(lottiePolicyProvider).activeCount, 0);
    await flushToasts(tester);
  });
}
