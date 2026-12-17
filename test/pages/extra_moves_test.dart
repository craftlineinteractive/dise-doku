import 'dart:async';

import 'package:disedoku/core/ads/ads_providers.dart';
import 'package:disedoku/core/ads/rewarded_ad_service.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/hearts/application/hearts_controller.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ads/fakes.dart';
import 'pages_test_helpers.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 16, 12);

  Future<(ProviderContainer, FakeRewardedAdService)> loseAt13(
    WidgetTester tester, {
    int hearts = 2,
    FakeRewardedAdService? ad,
  }) async {
    final rewarded = ad ?? FakeRewardedAdService(result: true);
    await pumpRoute(
      tester,
      AppRoutes.gameFor(13),
      size: const Size(360, 640),
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(t0).clock),
        rewardedAdServiceProvider.overrideWithValue(rewarded),
        initialProfileProvider.overrideWithValue(
          testProfile(
            hearts: hearts,
            heartState: heartsWithTimer(hearts, t0),
            currentLevel: 13,
            highestCompleted: 12,
          ),
        ),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    container.read(gameControllerProvider.notifier).debugExpendMoves();
    await pumpDialog(tester);
    return (container, rewarded);
  }

  testWidgets('extra moves restores play and refunds the heart once', (
    tester,
  ) async {
    final (container, rewarded) = await loseAt13(tester);
    expect(find.text('Out of moves'), findsOneWidget);
    expect(find.text('+3 moves · Watch ad'), findsOneWidget);
    expect(container.read(heartsProvider).count, 1);

    await tester.tap(find.text('+3 moves · Watch ad'));
    await tester.pump();
    await pumpDialog(tester);
    await tester.pump(const Duration(milliseconds: 400));

    expect(rewarded.placements, [RewardPlacement.extraMoves]);
    expect(find.text('Out of moves'), findsNothing);
    final session = container.read(gameControllerProvider);
    expect(session.game!.status, GameStatus.playing);
    expect(session.game!.movesLeft, 3);
    expect(session.extraMovesUsed, isTrue);
    expect(container.read(heartsProvider).count, 2);
    final p = container.read(profileProvider);
    expect(
      p.recentGrants.any(
        (id) => id.startsWith('extra-moves-13-'),
      ),
      isTrue,
    );
  });

  testWidgets('a false ad changes nothing and keeps the dialog open', (
    tester,
  ) async {
    final (container, _) = await loseAt13(
      tester,
      ad: FakeRewardedAdService(result: false),
    );
    await tester.tap(find.text('+3 moves · Watch ad'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await flushToasts(tester);

    expect(find.text('Out of moves'), findsOneWidget);
    final session = container.read(gameControllerProvider);
    expect(session.game!.isLost, isTrue);
    expect(session.extraMovesUsed, isFalse);
    expect(container.read(heartsProvider).count, 1);
  });

  testWidgets('the second loss in the same attempt hides the offer', (
    tester,
  ) async {
    final (container, _) = await loseAt13(tester);
    await tester.tap(find.text('+3 moves · Watch ad'));
    await tester.pump();
    await pumpDialog(tester);
    await tester.pump(const Duration(milliseconds: 400));

    container.read(gameControllerProvider.notifier).debugExpendMoves();
    await pumpDialog(tester);

    expect(find.text('Out of moves'), findsOneWidget);
    expect(find.text('+3 moves · Watch ad'), findsNothing);
    expect(container.read(heartsProvider).count, 1);
  });

  testWidgets('a double tap while the ad is pending grants only once', (
    tester,
  ) async {
    final rewarded = FakeRewardedAdService(result: true);
    rewarded.pending = Completer<bool>();
    final (container, _) = await loseAt13(tester, ad: rewarded);
    await tester.tap(find.text('+3 moves · Watch ad'));
    await tester.pump();
    await tester.tap(find.text('+3 moves · Watch ad'), warnIfMissed: false);
    await tester.pump();
    expect(rewarded.placements, hasLength(1));
    rewarded.pending!.complete(true);
    await tester.pump();
    await pumpDialog(tester);
    await tester.pump(const Duration(milliseconds: 400));

    expect(container.read(heartsProvider).count, 2);
    expect(container.read(gameControllerProvider).game!.movesLeft, 3);
    final p = container.read(profileProvider);
    expect(
      p.recentGrants.where((id) => id.startsWith('extra-moves-13-')).length,
      1,
    );
  });

  testWidgets('levels 1 to 10 never show the extra moves button', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.gameFor(10),
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(t0).clock),
        initialProfileProvider.overrideWithValue(
          testProfile(
            hearts: 5,
            heartState: heartsWithTimer(5, t0),
            currentLevel: 10,
          ),
        ),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    final game = container.read(gameControllerProvider).game;
    if (game != null) {
      container.read(gameControllerProvider.notifier).debugExpendMoves();
      await pumpDialog(tester);
      expect(find.text('+3 moves · Watch ad'), findsNothing);
    }
  });
}
