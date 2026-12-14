import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/home/data/mock/player_mock.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

class _NoHeartsPlayer extends PlayerMock {
  @override
  PlayerState build() => PlayerState.mock().copyWith(hearts: 0);
}

void main() {
  testWidgets('wallet, hearts and current level show on home', (tester) async {
    await pumpRoute(tester, AppRoutes.homePath);

    expect(find.text('240'), findsOneWidget);
    expect(find.text('3/5'), findsOneWidget);
    expect(find.text('12:34'), findsOneWidget);
    expect(find.text('Level 7'), findsWidgets);
  });

  testWidgets('home has no Levels button and no version text', (tester) async {
    await pumpRoute(tester, AppRoutes.homePath);

    expect(find.text('Levels'), findsNothing);
    expect(find.textContaining('v1.0.0'), findsNothing);
    // Progression is linear: the three actions are Reward, Shop and No ads.
    expect(find.text('Reward'), findsOne);
    expect(find.text('Shop'), findsOne);
    expect(find.text('No ads'), findsOne);
  });

  testWidgets('out of hearts opens the no-hearts layout', (tester) async {
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [playerMockProvider.overrideWith(_NoHeartsPlayer.new)],
    );

    await tester.tap(find.text('PLAY').first);
    await pumpDialog(tester);

    expect(find.text('Out of hearts'), findsOneWidget);
    expect(find.text('Not now'), findsWidgets);
    expect(find.text('Next heart in 12:34'), findsOneWidget);
  });

  testWidgets('daily reward action opens the calendar', (tester) async {
    await pumpRoute(tester, AppRoutes.homePath);

    await tester.tap(find.text('Reward'));
    await pumpDialog(tester);

    expect(find.text('Daily reward'), findsOneWidget);
    expect(find.text('Claim 100'), findsWidgets);

    await tester.tap(find.text('Claim 100').first);
    await pumpDialog(tester);

    expect(find.text('Day 3 reward'), findsOneWidget);
    expect(find.text('+100'), findsOneWidget);
  });
}
