import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_cache.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart' hide LottieCache;

import '../pages/pages_test_helpers.dart';
import 'lottie_fixtures.dart';

void main() {
  late LottieComposition composition;

  setUpAll(() async {
    composition = await testComposition(frames: 60); // 2 s
  });

  Future<void> pumpChestScreen(
    WidgetTester tester, {
    required bool withFile,
    bool forceFallback = false,
  }) async {
    await pumpRoute(
      tester,
      AppRoutes.levelCompleteFor(20),
      overrides: [
        initialProfileProvider.overrideWithValue(
          testProfile(pendingChests: 1),
        ),
        lottieCacheProvider.overrideWithValue(
          LottieCache(
            loader: (_) async => withFile ? composition : null,
            log: (_) {},
          ),
        ),
        if (forceFallback) forceLottieFallbackProvider.overrideWithValue(true),
      ],
    );
    // Let the completed-screen confetti finish so one slot is free for the
    // chest (the screen may play at most 2 files at once).
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
  }

  testWidgets('chest shows the static first frame as the idle chest', (
    tester,
  ) async {
    await pumpChestScreen(tester, withFile: true);
    expect(
      find.byKey(const ValueKey('game-lottie-chest_open-stillFrame')),
      findsOneWidget,
    );
    final raw = tester.widget<RawLottie>(
      find.descendant(
        of: find.byKey(const ValueKey('chest-open-lottie')),
        matching: find.byType(RawLottie),
      ),
    );
    expect(raw.progress, 0.0);
    expect(find.text('Tap to open'), findsOneWidget);
    expect(find.text('Chest reward'), findsNothing);
  });

  testWidgets('tap plays the file once and opens the reward on completion', (
    tester,
  ) async {
    await pumpChestScreen(tester, withFile: true);
    final container = ProviderScope.containerOf(
      tester.element(find.byKey(const ValueKey('chest-tap'))),
    );
    final coinsBefore = container.read(profileProvider).coins;

    await tester.tap(find.byKey(const ValueKey('chest-tap')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.byKey(const ValueKey('game-lottie-chest_open-play')),
      findsOneWidget,
    );
    expect(find.text('Chest reward'), findsNothing);
    expect(container.read(profileProvider).pendingChests, 1);

    await tester.pump(const Duration(milliseconds: 2100));
    await pumpDialog(tester);
    expect(find.text('Chest reward'), findsOneWidget);
    expect(find.text('+120'), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final player = container.read(profileProvider);
    expect(player.coins, coinsBefore + 120);
    expect(player.pendingChests, 0);
    expect(player.chestsOpened, 1);
  });

  testWidgets('a double tap during the file animation opens the reward once', (
    tester,
  ) async {
    await pumpChestScreen(tester, withFile: true);
    final container = ProviderScope.containerOf(
      tester.element(find.byKey(const ValueKey('chest-tap'))),
    );
    final coinsBefore = container.read(profileProvider).coins;

    await tester.tap(find.byKey(const ValueKey('chest-tap')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('chest-tap')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Chest reward'), findsNothing);

    await tester.pump(const Duration(milliseconds: 2100));
    await pumpDialog(tester);
    expect(find.text('Chest reward'), findsOneWidget);
    expect(find.text('+120'), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(container.read(profileProvider).coins, coinsBefore + 120);
    expect(container.read(profileProvider).chestsOpened, 1);
  });

  testWidgets('without a file the code-drawn open animation runs as before', (
    tester,
  ) async {
    await pumpChestScreen(tester, withFile: false);
    final container = ProviderScope.containerOf(
      tester.element(find.byKey(const ValueKey('chest-tap'))),
    );
    final coinsBefore = container.read(profileProvider).coins;

    await tester.tap(find.byKey(const ValueKey('chest-tap')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Chest reward'), findsNothing);
    expect(container.read(profileProvider).pendingChests, 1);

    await tester.pump(const Duration(milliseconds: 400));
    await pumpDialog(tester);
    expect(find.text('Chest reward'), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(container.read(profileProvider).coins, coinsBefore + 120);
    expect(container.read(profileProvider).chestsOpened, 1);
  });

  testWidgets('forced fallback ignores a present file and opens once', (
    tester,
  ) async {
    await pumpChestScreen(tester, withFile: true, forceFallback: true);
    final container = ProviderScope.containerOf(
      tester.element(find.byKey(const ValueKey('chest-tap'))),
    );
    await tester.tap(find.byKey(const ValueKey('chest-tap')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('chest-tap')));
    await tester.pump(const Duration(milliseconds: 500));
    await pumpDialog(tester);
    expect(find.text('Chest reward'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(container.read(profileProvider).chestsOpened, 1);
  });
}
