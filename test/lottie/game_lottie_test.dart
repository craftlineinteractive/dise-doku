import 'dart:async';

import 'package:disedoku/shared_widgets/lottie/game_lottie.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_cache.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_policy.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_role.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart' hide LottieCache;

import 'lottie_fixtures.dart';
import 'lottie_test_app.dart';

void main() {
  late LottieComposition composition;

  setUpAll(() async {
    composition = await testComposition(frames: 60); // 2 s at 30 fps
  });

  Widget gameLottie(
    LottieRole role, {
    VoidCallback? onCompleted,
    bool play = true,
  }) =>
      GameLottie(
        role: role,
        play: play,
        onCompleted: onCompleted,
        fallbackBuilder: (_) => fallbackBox(),
      );

  testWidgets('missing file shows the fallback and completes once', (
    tester,
  ) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => null),
    );
    addTearDown(container.dispose);
    var done = 0;
    await tester.pumpWidget(
      lottieApp(
        container,
        gameLottie(LottieRole.heartBreak, onCompleted: () => done++),
      ),
    );
    expect(find.byKey(const ValueKey('fallback')), findsOneWidget);
    await tester.pump();
    expect(find.byKey(const ValueKey('fallback')), findsOneWidget);
    expect(find.byType(Lottie), findsNothing);
    expect(find.byType(RawLottie), findsNothing);
    expect(done, 1);
    await tester.pump(const Duration(seconds: 2));
    expect(done, 1);
  });

  testWidgets('slow load (>150 ms) keeps the fallback and completes once', (
    tester,
  ) async {
    final completer = Completer<LottieComposition?>();
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) => completer.future),
    );
    addTearDown(container.dispose);
    var done = 0;
    await tester.pumpWidget(
      lottieApp(
        container,
        gameLottie(LottieRole.coinsBurst, onCompleted: () => done++),
      ),
    );
    expect(find.byKey(const ValueKey('fallback')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    expect(done, 0);
    expect(find.byKey(const ValueKey('fallback')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('fallback')), findsOneWidget);
    expect(done, 1);
    // A late answer does not swap in after the fallback settled.
    completer.complete(composition);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const ValueKey('fallback')), findsOneWidget);
    expect(find.byType(Lottie), findsNothing);
    expect(done, 1);
  });

  testWidgets('file loading within 150 ms plays and falls back before it', (
    tester,
  ) async {
    final completer = Completer<LottieComposition?>();
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) => completer.future),
    );
    addTearDown(container.dispose);
    var done = 0;
    await tester.pumpWidget(
      lottieApp(
        container,
        gameLottie(LottieRole.confettiBurst, onCompleted: () => done++),
      ),
    );
    expect(find.byKey(const ValueKey('fallback')), findsOneWidget);
    completer.complete(composition);
    await tester.pump();
    await tester.pump();
    expect(find.byType(Lottie), findsOneWidget);
    expect(find.byKey(const ValueKey('fallback')), findsNothing);
    expect(done, 0);
    expect(container.read(lottiePolicyProvider).activeCount, 1);
    await tester.pump(const Duration(milliseconds: 2050));
    await tester.pump();
    expect(done, 1);
    expect(container.read(lottiePolicyProvider).activeCount, 0);
  });

  testWidgets('forced fallback skips the file and completes once', (
    tester,
  ) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition),
      forceFallback: true,
    );
    addTearDown(container.dispose);
    var done = 0;
    await tester.pumpWidget(
      lottieApp(
        container,
        gameLottie(LottieRole.chestOpen, onCompleted: () => done++),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('fallback')), findsOneWidget);
    expect(find.byType(Lottie), findsNothing);
    expect(done, 1);
    expect(container.read(lottiePolicyProvider).activeCount, 0);
  });

  testWidgets('reduce motion shows the final frame and completes at once', (
    tester,
  ) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition),
      reduceMotion: true,
    );
    addTearDown(container.dispose);
    var done = 0;
    await tester.pumpWidget(
      lottieApp(
        container,
        gameLottie(LottieRole.coinsBurst, onCompleted: () => done++),
      ),
    );
    await tester.pump();
    expect(find.byType(RawLottie), findsOneWidget);
    expect(find.byType(Lottie), findsNothing);
    final raw = tester.widget<RawLottie>(find.byType(RawLottie));
    expect(raw.progress, 1.0);
    expect(done, 1);
    expect(container.read(lottiePolicyProvider).activeCount, 0);
  });

  testWidgets('reduce motion on a loop role shows a still first frame', (
    tester,
  ) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition),
      reduceMotion: true,
    );
    addTearDown(container.dispose);
    var done = 0;
    await tester.pumpWidget(
      lottieApp(
        container,
        gameLottie(LottieRole.sparkles, onCompleted: () => done++),
      ),
    );
    await tester.pump();
    final raw = tester.widget<RawLottie>(find.byType(RawLottie));
    expect(raw.progress, 0.0);
    expect(done, 0, reason: 'loops never complete');
    expect(container.read(lottiePolicyProvider).activeCount, 0);
  });

  testWidgets('a loop keeps playing and never completes', (tester) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition),
    );
    addTearDown(container.dispose);
    var done = 0;
    await tester.pumpWidget(
      lottieApp(
        container,
        gameLottie(LottieRole.tutorialHand, onCompleted: () => done++),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(Lottie), findsOneWidget);
    expect(done, 0);
    expect(container.read(lottiePolicyProvider).activeCount, 1);
    await tester.pump(const Duration(seconds: 5));
    expect(done, 0);
    expect(container.read(lottiePolicyProvider).activeCount, 1);
  });

  testWidgets('once role completes at the file duration', (tester) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition), // 2000 ms
    );
    addTearDown(container.dispose);
    var done = 0;
    await tester.pumpWidget(
      lottieApp(
        container,
        gameLottie(LottieRole.heartBreak, onCompleted: () => done++),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));
    expect(done, 0);
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();
    expect(done, 1);
    expect(container.read(lottiePolicyProvider).activeCount, 0);
    await tester.pump(const Duration(seconds: 3));
    expect(done, 1);
  });

  testWidgets('duration is capped by the role maxDurationMs', (tester) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition), // 2000 ms
    );
    addTearDown(container.dispose);
    var done = 0;
    await tester.pumpWidget(
      lottieApp(
        container,
        gameLottie(LottieRole.heartRefill, onCompleted: () => done++),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));
    expect(done, 0, reason: 'cap is 1200 ms');
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump();
    expect(done, 1);
  });

  testWidgets('safety timer completes when the ticker is muted', (
    tester,
  ) async {
    final short = await testComposition(frames: 30); // 1000 ms
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => short),
    );
    addTearDown(container.dispose);
    var done = 0;
    await tester.pumpWidget(
      lottieApp(
        container,
        TickerMode(
          enabled: false,
          child: gameLottie(LottieRole.heartBreak, onCompleted: () => done++),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
    expect(done, 0);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(done, 1);
    expect(container.read(lottiePolicyProvider).activeCount, 0);
  });

  testWidgets('play false shows a still frame without completing', (
    tester,
  ) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition),
    );
    addTearDown(container.dispose);
    var done = 0;
    await tester.pumpWidget(
      lottieApp(
        container,
        gameLottie(
          LottieRole.confettiBurst,
          play: false,
          onCompleted: () => done++,
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(RawLottie), findsOneWidget);
    expect(done, 0);
    expect(container.read(lottiePolicyProvider).activeCount, 0);
  });
}
