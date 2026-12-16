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
    composition = await testComposition(frames: 60);
  });

  Widget gameLottie(
    LottieRole role, {
    Key? key,
    VoidCallback? onCompleted,
  }) =>
      GameLottie(
        key: key,
        role: role,
        onCompleted: onCompleted,
        fallbackBuilder: (_) => fallbackBox(),
      );

  testWidgets('at most 2 play at once; the third shows the final frame', (
    tester,
  ) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition),
    );
    addTearDown(container.dispose);
    var thirdDone = 0;
    Widget tree({required bool first}) => lottieApp(
          container,
          Column(
            children: [
              if (first)
                gameLottie(
                  LottieRole.sparkles,
                  key: const ValueKey('first'),
                ),
              gameLottie(
                LottieRole.tutorialHand,
                key: const ValueKey('second'),
              ),
              gameLottie(
                LottieRole.confettiBurst,
                key: const ValueKey('third'),
                onCompleted: () => thirdDone++,
              ),
            ],
          ),
        );
    await tester.pumpWidget(tree(first: true));
    await tester.pump();
    await tester.pump();
    expect(container.read(lottiePolicyProvider).activeCount, 2);
    expect(thirdDone, 1);
    final third = find.byKey(const ValueKey('third'));
    expect(
      find.descendant(of: third, matching: find.byType(RawLottie)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: third, matching: find.byType(Lottie)),
      findsNothing,
    );
    final thirdRaw = tester.widget<RawLottie>(
      find.descendant(of: third, matching: find.byType(RawLottie)),
    );
    expect(thirdRaw.progress, 1.0);
    // Disposing the first frees a slot.
    await tester.pumpWidget(tree(first: false));
    await tester.pump();
    expect(container.read(lottiePolicyProvider).activeCount, 1);
  });

  testWidgets('dispose releases the slot and leaves no ticker', (tester) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition),
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      lottieApp(container, gameLottie(LottieRole.sparkles)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(container.read(lottiePolicyProvider).activeCount, 1);
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpWidget(lottieApp(container, const SizedBox()));
    await tester.pump();
    expect(container.read(lottiePolicyProvider).activeCount, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('hidden route (TickerMode false) stops the ticker', (
    tester,
  ) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition),
    );
    addTearDown(container.dispose);
    var visible = false;
    Widget tree() => lottieApp(
          container,
          TickerMode(
            enabled: visible,
            child: gameLottie(LottieRole.sparkles),
          ),
        );
    await tester.pumpWidget(tree());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(Lottie), findsOneWidget);
    expect(tester.binding.hasScheduledFrame, isFalse);
    visible = true;
    await tester.pumpWidget(tree());
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);
    visible = false;
    await tester.pumpWidget(tree());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('stops in the background and resumes when active', (
    tester,
  ) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition),
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      lottieApp(container, gameLottie(LottieRole.sparkles)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);

    tester.binding.handleAppLifecycleStateChanged(
      AppLifecycleState.paused,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isFalse);

    tester.binding.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);

    await tester.pumpWidget(lottieApp(container, const SizedBox()));
    await tester.pump();
    expect(container.read(lottiePolicyProvider).activeCount, 0);
  });

  testWidgets('never captures taps and has no semantics', (tester) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition),
    );
    addTearDown(container.dispose);
    var underTaps = 0;
    var fallbackTaps = 0;
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      lottieApp(
        container,
        Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => underTaps++,
              ),
            ),
            Positioned.fill(
              child: GameLottie(
                role: LottieRole.tutorialHand,
                fallbackBuilder: (_) => Semantics(
                  label: 'fallback-label',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => fallbackTaps++,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.tapAt(const Offset(180, 320));
    await tester.pump();
    expect(underTaps, 1);
    expect(fallbackTaps, 0);
    expect(find.bySemanticsLabel('fallback-label'), findsNothing);
    handle.dispose();
  });
}
