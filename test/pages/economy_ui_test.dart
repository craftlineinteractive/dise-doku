import 'package:disedoku/core/ads/ads_providers.dart';
import 'package:disedoku/core/ads/rewarded_ad_service.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/profile/domain/booster_kind.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:flutter/widgets.dart';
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

/// Builds a profile with the given booster counts and coins.
PlayerProfile _profile({
  int coins = 100,
  int undo = 3,
  int clearDecoys = 1,
  int reveal = 1,
  bool clearDecoysFreeUsed = false,
  bool clearDecoysTutorialSeen = true,
}) => testProfile(
  coins: coins,
  clearDecoysFreeUsed: clearDecoysFreeUsed,
  clearDecoysTutorialSeen: clearDecoysTutorialSeen,
  boosters: {
    BoosterKind.undo: undo,
    BoosterKind.clearDecoys: clearDecoys,
    BoosterKind.reveal: reveal,
  },
);

Future<void> _tapLabel(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('Undo consumes inventory once and opens the empty dialog at 0', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.gameFor(7),
      overrides: [
        initialProfileProvider.overrideWithValue(_profile(undo: 1)),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    final controller = container.read(gameControllerProvider.notifier);
    final game = container.read(gameControllerProvider).game!;
    final target = game.level.solution.keys.first;
    controller.placeAt(DieValue(game.level.solution[target]!), target);
    await tester.pump(const Duration(milliseconds: 200));
    expect(container.read(profileProvider).boosterCount(BoosterKind.undo), 1);

    await _tapLabel(tester, 'Undo');
    expect(container.read(profileProvider).boosterCount(BoosterKind.undo), 0);
    expect(container.read(gameControllerProvider).game!.movesUsed, 0);

    // At 0 inventory the empty dialog opens.
    await _tapLabel(tester, 'Undo');
    await pumpDialog(tester);
    expect(find.text('Watch ad · +1'), findsOneWidget);
    expect(find.text('Buy · 50 coins'), findsOneWidget);
    await tester.tap(find.text('Buy · 50 coins').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    // Bought for 50 coins. Nothing to undo in this fresh game, so it stays.
    expect(container.read(profileProvider).coins, 50);
    expect(container.read(profileProvider).boosterCount(BoosterKind.undo), 1);
    await flushToasts(tester);
    await flushToasts(tester);
  });

  testWidgets('buy with not enough coins shows a toast and stays open', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.gameFor(7),
      overrides: [
        initialProfileProvider.overrideWithValue(_profile(coins: 10, undo: 0)),
      ],
    );
    await _tapLabel(tester, 'Undo');
    await pumpDialog(tester);
    await tester.tap(find.text('Buy · 50 coins').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Not enough coins'), findsOneWidget);
    expect(find.text('Buy · 50 coins'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.text('Buy · 50 coins')),
    );
    expect(container.read(profileProvider).coins, 10);
    expect(container.read(profileProvider).boosterCount(BoosterKind.undo), 0);
    await flushToasts(tester);
  });

  testWidgets('watch ad for a booster credits only when the ad returns true', (
    tester,
  ) async {
    final ad = _FakeAd(true);
    await pumpRoute(
      tester,
      AppRoutes.gameFor(7),
      overrides: [
        rewardedAdServiceProvider.overrideWithValue(ad),
        initialProfileProvider.overrideWithValue(_profile(undo: 0)),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    // Make a move so the undo can work after the ad.
    final controller = container.read(gameControllerProvider.notifier);
    final game = container.read(gameControllerProvider).game!;
    final target = game.level.solution.keys.first;
    controller.placeAt(DieValue(game.level.solution[target]!), target);
    await tester.pump(const Duration(milliseconds: 200));
    await _tapLabel(tester, 'Undo');
    await pumpDialog(tester);
    await tester.tap(find.text('Watch ad · +1').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(ad.placements, [RewardPlacement.boosterRefill]);
    // One ad gave one undo and it was used right away.
    expect(container.read(profileProvider).boosterCount(BoosterKind.undo), 0);
    await flushToasts(tester);
  });

  testWidgets('a false rewarded ad gives nothing', (tester) async {
    final ad = _FakeAd(false);
    await pumpRoute(
      tester,
      AppRoutes.gameFor(7),
      overrides: [
        rewardedAdServiceProvider.overrideWithValue(ad),
        initialProfileProvider.overrideWithValue(_profile(undo: 0)),
      ],
    );
    await _tapLabel(tester, 'Undo');
    await pumpDialog(tester);
    await tester.tap(find.text('Watch ad · +1').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Not enough coins'), findsNothing);
    expect(find.text('Ad not available, try again later'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.text('Ad not available, try again later')),
    );
    expect(container.read(profileProvider).boosterCount(BoosterKind.undo), 0);
    await flushToasts(tester);
  });

  testWidgets('first Clear Decoys ever is free, later uses take inventory', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.gameFor(12),
      overrides: [
        initialProfileProvider.overrideWithValue(_profile(clearDecoys: 1)),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    // The clear tutorial is already seen in this profile.
    expect(find.byKey(const ValueKey('clear-decoys-tutorial-target')), findsNothing);

    await _tapLabel(tester, 'Clear Decoys');
    expect(container.read(profileProvider).clearDecoysFreeUsed, isTrue);
    expect(
      container.read(profileProvider).boosterCount(BoosterKind.clearDecoys),
      1,
      reason: 'the first ever use is free',
    );
    await flushToasts(tester);

    // Restart gives a fresh board with decoys; the next use takes inventory.
    await container.read(gameControllerProvider.notifier).restart();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await _tapLabel(tester, 'Clear Decoys');
    expect(
      container.read(profileProvider).boosterCount(BoosterKind.clearDecoys),
      0,
    );
    await flushToasts(tester);
  });

  testWidgets('a hint spends no inventory', (tester) async {
    await pumpRoute(
      tester,
      AppRoutes.gameFor(7),
      overrides: [
        initialProfileProvider.overrideWithValue(_profile(undo: 0)),
      ],
    );
    await _tapLabel(tester, 'Hint');
    expect(find.text('Hint placed'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.text('Hint placed')),
    );
    expect(container.read(profileProvider).boosterCount(BoosterKind.hint), 0);
    final profile = container.read(profileProvider);
    expect(profile.toJson()['boosters'], {
      'undo': 0,
      'clearDecoys': 1,
      'reveal': 1,
    });
    await flushToasts(tester);
  });
}
