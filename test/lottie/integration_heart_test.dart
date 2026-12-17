import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/hearts/application/hearts_controller.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/shared_widgets/indicators/heart_indicator.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_cache.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart' hide LottieCache;

import '../pages/pages_test_helpers.dart';
import 'lottie_fixtures.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 15, 12);
  late LottieComposition composition;

  setUpAll(() async {
    composition = await testComposition(frames: 60);
  });

  Future<void> loseAt13(
    WidgetTester tester, {
    required bool withFile,
    int hearts = 5,
  }) async {
    await pumpRoute(
      tester,
      AppRoutes.gameFor(13),
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(t0).clock),
        initialProfileProvider.overrideWithValue(
          testProfile(
            hearts: hearts,
            heartState: heartsWithTimer(hearts, t0),
          ),
        ),
        lottieCacheProvider.overrideWithValue(
          LottieCache(
            loader: (_) async => withFile ? composition : null,
            log: (_) {},
          ),
        ),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    container.read(gameControllerProvider.notifier).debugExpendMoves();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await pumpDialog(tester);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('losing a heart at level 13 plays heart_break once', (
    tester,
  ) async {
    await loseAt13(tester, withFile: true);
    expect(find.text('Out of moves'), findsOneWidget);
    expect(find.byKey(const ValueKey('lose-heart-break')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('game-lottie-heart_break-play')),
      findsOneWidget,
    );
    expect(find.byType(HeartIndicator), findsOneWidget);
    // 2 s file capped to 1500 ms: the burst ends and frees its slot.
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));
    expect(
      find.byKey(const ValueKey('game-lottie-heart_break-play')),
      findsOneWidget,
      reason: 'stays at the last frame',
    );
  });

  testWidgets('missing heart_break file falls back with the dialog intact', (
    tester,
  ) async {
    await loseAt13(tester, withFile: false);
    expect(find.byKey(const ValueKey('lose-heart-break')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('game-lottie-heart_break-fallback')),
      findsOneWidget,
    );
    expect(find.byType(Lottie), findsNothing);
    expect(find.text('Out of moves'), findsOneWidget);
    expect(find.textContaining('Retry'), findsWidgets);
  });

  testWidgets('no heart_break when no heart was lost (0 hearts already)', (
    tester,
  ) async {
    await loseAt13(tester, withFile: true, hearts: 0);
    expect(find.text('Out of moves'), findsOneWidget);
    expect(find.byKey(const ValueKey('lose-heart-break')), findsNothing);
    expect(find.byType(Lottie), findsNothing);
  });

  Future<TestClockSource> openNoHearts(
    WidgetTester tester, {
    required bool withFile,
  }) async {
    final time = TestClockSource(t0);
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [
        clockProvider.overrideWithValue(time.clock),
        initialProfileProvider.overrideWithValue(
          testProfile(
            currentLevel: 11,
            hearts: 0,
            heartState: heartsWithTimer(0, t0),
          ),
        ),
        lottieCacheProvider.overrideWithValue(
          LottieCache(
            loader: (_) async => withFile ? composition : null,
            log: (_) {},
          ),
        ),
      ],
    );
    await tester.tap(find.text('PLAY').first);
    await pumpDialog(tester);
    expect(find.text('Out of hearts'), findsOneWidget);
    return time;
  }

  testWidgets('NoHeartsDialog plays heart_refill when a rewarded-ad heart arrives', (
    tester,
  ) async {
    await openNoHearts(tester, withFile: true);
    expect(find.byKey(const ValueKey('no-hearts-refill-1')), findsNothing);
    await tester.tap(find.text('Watch ad').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('no-hearts-refill-1')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('game-lottie-heart_refill-play')),
      findsOneWidget,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.text('Out of hearts')),
    );
    expect(container.read(heartsProvider).count, 1);
  });

  testWidgets('NoHeartsDialog plays heart_refill when the timer brings one', (
    tester,
  ) async {
    final time = await openNoHearts(tester, withFile: true);
    final container = ProviderScope.containerOf(
      tester.element(find.text('Out of hearts')),
    );
    // One tick before the refill time brings nothing.
    time.elapse(const Duration(minutes: 29));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byKey(const ValueKey('no-hearts-refill-1')), findsNothing);
    expect(container.read(heartsProvider).count, 0);
    // Past the 30 minute mark the ticker adds a heart and the file plays.
    time.elapse(const Duration(minutes: 2));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(container.read(heartsProvider).count, 1);
    expect(find.byKey(const ValueKey('no-hearts-refill-1')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('game-lottie-heart_refill-play')),
      findsOneWidget,
    );
  });

  testWidgets('missing heart_refill file still shows the new heart state', (
    tester,
  ) async {
    await openNoHearts(tester, withFile: false);
    await tester.tap(find.text('Watch ad').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('no-hearts-refill-1')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('game-lottie-heart_refill-fallback')),
      findsOneWidget,
    );
    expect(find.byType(Lottie), findsNothing);
  });
}
