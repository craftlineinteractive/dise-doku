import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/settings/application/settings_controller.dart';
import 'package:disedoku/features/settings/domain/settings_state.dart';
import 'package:disedoku/shared_widgets/feedback/confetti_layer.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_cache.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_policy.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart' hide LottieCache;

import '../pages/pages_test_helpers.dart';
import 'lottie_fixtures.dart';

void main() {
  late LottieComposition composition;

  setUpAll(() async {
    composition = await testComposition(frames: 60);
  });

  testWidgets('completed screen uses ConfettiLayer fallback when file missing', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.levelCompleteFor(5),
      overrides: [
        lottieCacheProvider.overrideWithValue(
          LottieCache(loader: (_) async => null, log: (_) {}),
        ),
      ],
    );
    expect(find.byType(ConfettiLayer), findsOneWidget);
    expect(
      find.byKey(const ValueKey('game-lottie-sparkles-fallback')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('level-complete-confetti')), findsOneWidget);
    expect(find.byKey(const ValueKey('level-complete-sparkles')), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('confetti plays once and sparkles loops with a file', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.levelCompleteFor(5),
      overrides: [
        lottieCacheProvider.overrideWithValue(
          LottieCache(loader: (_) async => composition),
        ),
      ],
    );
    expect(
      find.byKey(const ValueKey('game-lottie-confetti_burst-play')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('game-lottie-sparkles-play')),
      findsOneWidget,
    );
    expect(find.byType(ConfettiLayer), findsNothing);
    final container = ProviderScope.containerOf(
      tester.element(find.byKey(const ValueKey('level-complete-confetti'))),
    );
    // Both play at first.
    await tester.pump(const Duration(milliseconds: 300));
    expect(container.read(lottiePolicyProvider).activeCount, 2);
    // After the 2 s confetti ends only the sparkles loop holds a slot.
    await tester.pump(const Duration(milliseconds: 2500));
    expect(container.read(lottiePolicyProvider).activeCount, 1);
  });

  testWidgets('Continue and Home stay tappable with the Lottie layer', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.levelCompleteFor(5),
      overrides: [
        lottieCacheProvider.overrideWithValue(
          LottieCache(loader: (_) async => composition),
        ),
      ],
    );
    await tester.tap(find.text('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('PLAY'), findsOneWidget);
  });

  testWidgets('Continue moves to the next level with the fallback forced', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.levelCompleteFor(5),
      overrides: [
        lottieCacheProvider.overrideWithValue(
          LottieCache(loader: (_) async => composition),
        ),
        forceLottieFallbackProvider.overrideWithValue(true),
      ],
    );
    expect(find.byType(ConfettiLayer), findsOneWidget);
    await tester.tap(find.text('Continue').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('Level 6'), findsWidgets);
  });

  testWidgets('reduce motion keeps both static', (tester) async {
    await pumpRoute(
      tester,
      AppRoutes.levelCompleteFor(5),
      overrides: [
        lottieCacheProvider.overrideWithValue(
          LottieCache(loader: (_) async => composition),
        ),
        initialSettingsProvider.overrideWithValue(
          const SettingsState(reduceMotion: true),
        ),
      ],
    );
    expect(
      find.byKey(const ValueKey('game-lottie-confetti_burst-finalFrame')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('game-lottie-sparkles-stillFrame')),
      findsOneWidget,
    );
  });
}
