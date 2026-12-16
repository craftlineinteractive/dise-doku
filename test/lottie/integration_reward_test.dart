import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/settings/application/settings_controller.dart';
import 'package:disedoku/features/settings/domain/settings_state.dart';
import 'package:disedoku/shared_widgets/dialogs/reward_dialog.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_cache.dart';
import 'package:disedoku/shared_widgets/lottie/lottie_policy.dart';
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
    composition = await testComposition(frames: 60); // 2 s
  });

  Widget dialogApp(
    ProviderContainer container, {
    required bool coinBurst,
  }) =>
      lottieApp(
        container,
        Center(
          child: SizedBox(
            width: 300,
            child: RewardDialog(
              title: 'Reward',
              amount: '+50',
              coinBurst: coinBurst,
              claimLabel: 'Claim',
            ),
          ),
        ),
      );

  testWidgets('coins burst plays once behind the icon when coins are there', (
    tester,
  ) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition),
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(dialogApp(container, coinBurst: true));
    expect(find.byKey(const ValueKey('reward-coins-burst')), findsOneWidget);
    expect(find.text('+50'), findsOneWidget);
    await tester.pump();
    await tester.pump();
    expect(
      find.byKey(const ValueKey('game-lottie-coins_burst-play')),
      findsOneWidget,
    );
    expect(container.read(lottiePolicyProvider).activeCount, 1);
    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pump();
    expect(container.read(lottiePolicyProvider).activeCount, 0);
    expect(find.text('+50'), findsOneWidget, reason: 'amount stays unchanged');
  });

  testWidgets('no coins means no burst, reserved slot stays', (tester) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition),
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(dialogApp(container, coinBurst: false));
    await tester.pump();
    expect(find.byKey(const ValueKey('reward-coins-burst')), findsNothing);
    expect(find.byKey(const ValueKey('lottie-slot')), findsOneWidget);
    expect(find.byType(Lottie), findsNothing);
    expect(container.read(lottiePolicyProvider).activeCount, 0);
  });

  testWidgets('missing file keeps the dialog whole and shows no error', (
    tester,
  ) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => null, log: (_) {}),
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(dialogApp(container, coinBurst: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const ValueKey('reward-coins-burst')), findsOneWidget);
    expect(find.byType(Lottie), findsNothing);
    expect(find.byKey(const ValueKey('lottie-slot')), findsOneWidget);
    expect(find.text('+50'), findsOneWidget);
    expect(find.text('Claim'), findsOneWidget);
  });

  testWidgets('reduce motion shows the final frame with no ticker', (
    tester,
  ) async {
    final container = makeLottieContainer(
      cache: LottieCache(loader: (_) async => composition),
      reduceMotion: true,
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(dialogApp(container, coinBurst: true));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('game-lottie-coins_burst-finalFrame')),
      findsOneWidget,
    );
    expect(container.read(lottiePolicyProvider).activeCount, 0);
  });

  testWidgets('chest reward with coins plays the burst in the real flow', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.levelCompleteFor(20),
      overrides: [
        initialProfileProvider.overrideWithValue(
          testProfile(pendingChests: 1),
        ),
        lottieCacheProvider.overrideWithValue(
          LottieCache(loader: (_) async => composition, log: (_) {}),
        ),
      ],
    );
    // Let the confetti finish so a slot is free for chest then coins.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('chest-tap')));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 2100));
    await pumpDialog(tester);
    expect(find.text('Chest reward'), findsOneWidget);
    expect(find.byKey(const ValueKey('reward-coins-burst')), findsOneWidget);
    await tester.pump();
    await tester.pump();
    expect(
      find.byKey(const ValueKey('game-lottie-coins_burst-play')),
      findsOneWidget,
    );
    await tester.tap(find.text('Got it'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Chest reward'), findsNothing);
  });

  testWidgets('daily coin reward plays the burst and keeps the claim logic', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 12, 15, 12);
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(now).clock),
        initialProfileProvider.overrideWithValue(testProfile()),
        lottieCacheProvider.overrideWithValue(
          LottieCache(loader: (_) async => composition, log: (_) {}),
        ),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.text('Reward')),
    );
    await tester.tap(find.text('Reward'));
    await pumpDialog(tester);
    await tester.tap(find.text('Claim 50').first);
    await pumpDialog(tester);
    expect(find.byKey(const ValueKey('reward-coins-burst')), findsOneWidget);
    await tester.pump();
    await tester.pump();
    expect(
      find.byKey(const ValueKey('game-lottie-coins_burst-play')),
      findsOneWidget,
    );
    expect(container.read(profileProvider).coins, 150);
    await tester.tap(find.text('Claim').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await flushToasts(tester);
  });

  testWidgets('daily reward without coins has no burst', (tester) async {
    final now = DateTime.utc(2026, 12, 15, 12);
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(now).clock),
        initialProfileProvider.overrideWithValue(
          testProfile(
            lastClaimLocalDate: '2026-12-14',
            streakDay: 3,
          ),
        ),
        lottieCacheProvider.overrideWithValue(
          LottieCache(loader: (_) async => composition, log: (_) {}),
        ),
        initialSettingsProvider.overrideWithValue(
          const SettingsState(reduceMotion: false),
        ),
      ],
    );
    await tester.tap(find.text('Reward'));
    await pumpDialog(tester);
    await tester.tap(find.text('Claim reward').first);
    await pumpDialog(tester);
    expect(find.text('Day 4 reward'), findsOneWidget);
    expect(find.byKey(const ValueKey('reward-coins-burst')), findsNothing);
    expect(find.byKey(const ValueKey('lottie-slot')), findsOneWidget);
    await flushToasts(tester);
  });
}
