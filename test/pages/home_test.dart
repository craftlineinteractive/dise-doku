import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/home/data/mock/player_mock.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

class _NoHeartsPlayer extends PlayerMock {
  @override
  PlayerState build() => PlayerState.mock().copyWith(hearts: 0);
}

void main() {
  testWidgets('wallet, hearts and version show on home', (tester) async {
    await pumpRoute(tester, AppRoutes.homePath);

    expect(find.text('240'), findsOneWidget);
    expect(find.text('3/5'), findsOneWidget);
    expect(find.text('12:34'), findsOneWidget);
    expect(find.text('Level 7'), findsWidgets);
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
    expect(find.text('Claim 40'), findsWidgets);

    await tester.tap(find.text('Claim 40').first);
    await pumpDialog(tester);

    expect(find.text('Day 3 reward'), findsOneWidget);
    expect(find.text('+40'), findsOneWidget);
  });
}
