import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

/// Any RenderFlex overflow throws during these pumps, which fails the test.
void main() {
  const routes = <String>[
    AppRoutes.splashPath,
    AppRoutes.homePath,
    '/game/7',
    '/game/1',
    // The widest generated board: 3x4 with 10 dice, a hidden clue and decoys.
    '/game/24',
    AppRoutes.settingsPath,
    AppRoutes.shopPath,
    AppRoutes.creditsPath,
    '/level-complete/5',
    '/level-complete/20',
  ];

  const sizes = <Size>[
    Size(360, 640),
    Size(390, 844),
    Size(430, 932),
  ];

  for (final size in sizes) {
    for (final scale in const [1.0, 1.3]) {
      for (final route in routes) {
        testWidgets(
          'no overflow at ${size.width.toInt()}x${size.height.toInt()} '
          '${scale}x text: $route',
          (tester) async {
            await pumpRoute(
              tester,
              route,
              size: size,
              textScale: scale,
              frames: 6,
            );
            // Long enough to clear the splash timer and the page transition.
            await tester.pump(const Duration(seconds: 2));
          },
        );
      }
    }
  }

  for (final size in sizes) {
    testWidgets(
      'the completed screen fits at ${size.width.toInt()}x'
      '${size.height.toInt()}',
      (tester) async {
        await pumpRoute(tester, AppRoutes.gameFor(7), size: size);

        ProviderScope.containerOf(
          tester.element(find.byType(GameHud)),
        ).read(gameControllerProvider.notifier).debugSolve();
        await pumpDialog(tester);
        await tester.pump(const Duration(milliseconds: 900));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Completed'), findsOne);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
