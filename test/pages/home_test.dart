import 'package:disedoku/core/ads/ads_providers.dart';
import 'package:disedoku/core/ads/rewarded_ad_service.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/rewards/application/daily_reward_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

class _FakeAd implements RewardedAdService {
  _FakeAd(this.result);
  final bool result;
  final List<RewardPlacement> placements = [];

  @override
  Future<bool> showRewarded(RewardPlacement placement) async {
    placements.add(placement);
    return result;
  }

  @override
  DateTime? get lastEndedUtc => null;

  @override
  Future<void> preload() async {}

  @override
  void handleLifecycle(bool foreground) {}

  @override
  void dispose() {}
}

void main() {
  final t0 = DateTime.utc(2026, 12, 15, 12);

  testWidgets('fresh install shows starter coins, full hearts and level 1', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.homePath);

    expect(find.text('100'), findsOneWidget);
    expect(find.text('5/5'), findsOneWidget);
    expect(find.text('Level 1'), findsWidgets);
    // No countdown under full hearts.
    expect(find.text('30:00'), findsNothing);
  });

  testWidgets('home has a Map button and no version text', (tester) async {
    await pumpRoute(tester, AppRoutes.homePath);

    expect(find.text('Levels'), findsNothing);
    expect(find.textContaining('v1.0.0'), findsNothing);
    expect(find.text('Map'), findsOne);
    expect(find.text('Reward'), findsOne);
    expect(find.text('Shop'), findsOne);
    expect(find.text('No ads'), findsOne);
  });

  testWidgets('hearts below max show a timer that ticks every second', (
    tester,
  ) async {
    final time = TestClockSource(t0);
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [
        clockProvider.overrideWithValue(time.clock),
        initialProfileProvider.overrideWithValue(
          testProfile(hearts: 3, heartState: heartsWithTimer(3, t0)),
        ),
      ],
    );

    expect(find.text('3/5'), findsOneWidget);
    expect(find.text('30:00'), findsOneWidget);

    time.elapse(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('29:59'), findsOneWidget);

    time.elapse(const Duration(seconds: 59));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('29:00'), findsOneWidget);
  });

  testWidgets('PLAY at 0 hearts on level 11 opens NoHeartsDialog', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(t0).clock),
        initialProfileProvider.overrideWithValue(
          testProfile(
            currentLevel: 11,
            hearts: 0,
            heartState: heartsWithTimer(0, t0),
          ),
        ),
      ],
    );

    await tester.tap(find.text('PLAY').first);
    await pumpDialog(tester);

    expect(find.text('Out of hearts'), findsOneWidget);
    expect(find.text('Next heart in 30:00'), findsOneWidget);
    expect(find.text('Watch ad'), findsOneWidget);
    expect(find.text('Refill · 90'), findsOneWidget);
    expect(find.text('MOVES'), findsNothing);
  });

  testWidgets('PLAY at 0 hearts on level 10 still starts the level', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(t0).clock),
        initialProfileProvider.overrideWithValue(
          testProfile(
            currentLevel: 10,
            hearts: 0,
            heartState: heartsWithTimer(0, t0),
          ),
        ),
      ],
    );

    await tester.tap(find.text('PLAY').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.byType(GameHud), findsOneWidget);
    expect(find.text('Level 10'), findsWidgets);
  });

  testWidgets('dialog refill by rewarded ad lets the player start', (
    tester,
  ) async {
    final ad = _FakeAd(true);
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(t0).clock),
        rewardedAdServiceProvider.overrideWithValue(ad),
        initialProfileProvider.overrideWithValue(
          testProfile(
            currentLevel: 11,
            hearts: 0,
            heartState: heartsWithTimer(0, t0),
          ),
        ),
      ],
    );

    await tester.tap(find.text('PLAY').first);
    await pumpDialog(tester);
    await tester.tap(find.text('Watch ad').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(ad.placements, [RewardPlacement.heartRefill]);
    expect(find.text('A heart is back'), findsOneWidget);
    expect(find.text('PLAY'), findsWidgets);

    final container = ProviderScope.containerOf(
      tester.element(find.text('A heart is back')),
    );
    expect(container.read(profileProvider).hearts.count, 1);

    await tester.tap(find.text('PLAY').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('Level 11'), findsWidgets);
  });

  testWidgets('dialog refill by coins takes the price and fills hearts', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(t0).clock),
        initialProfileProvider.overrideWithValue(
          testProfile(
            coins: 200,
            currentLevel: 11,
            hearts: 0,
            heartState: heartsWithTimer(0, t0),
          ),
        ),
      ],
    );

    await tester.tap(find.text('PLAY').first);
    await pumpDialog(tester);
    await tester.tap(find.text('Refill · 90').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final container = ProviderScope.containerOf(
      tester.element(find.text('A heart is back')),
    );
    expect(container.read(profileProvider).coins, 110);
    expect(container.read(profileProvider).hearts.count, 5);
    expect(find.text('A heart is back'), findsOneWidget);
  });

  testWidgets('insufficient coins keeps the dialog open with a toast', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(t0).clock),
        initialProfileProvider.overrideWithValue(
          testProfile(
            coins: 10,
            currentLevel: 11,
            hearts: 0,
            heartState: heartsWithTimer(0, t0),
          ),
        ),
      ],
    );

    await tester.tap(find.text('PLAY').first);
    await pumpDialog(tester);
    await tester.tap(find.text('Refill · 90').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Not enough coins'), findsOneWidget);
    expect(find.text('Out of hearts'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.text('Out of hearts')),
    );
    expect(container.read(profileProvider).coins, 10);
    expect(container.read(profileProvider).hearts.count, 0);
    await flushToasts(tester);
  });

  testWidgets('daily reward action opens the calendar and claims day 1', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.homePath);

    await tester.tap(find.text('Reward'));
    await pumpDialog(tester);

    expect(find.text('Daily reward'), findsOneWidget);
    expect(find.text('Claim 50'), findsWidgets);

    await tester.tap(find.text('Claim 50').first);
    await pumpDialog(tester);

    expect(find.text('Day 1 reward'), findsOneWidget);
    expect(find.text('+50'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.text('Day 1 reward')),
    );
    expect(container.read(profileProvider).coins, 150);
    expect(container.read(dailyRewardProvider).canClaim, isFalse);
    await flushToasts(tester);
  });
}
