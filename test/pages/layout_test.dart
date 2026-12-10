import 'package:disedoku/core/routing/app_routes.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

/// Any RenderFlex overflow throws during these pumps, which fails the test.
void main() {
  const routes = <String>[
    AppRoutes.splashPath,
    AppRoutes.homePath,
    '/game/7',
    '/game/1',
    AppRoutes.settingsPath,
    AppRoutes.shopPath,
    AppRoutes.creditsPath,
  ];

  for (final route in routes) {
    testWidgets('no overflow at 360x640 with 1.3x text: $route', (
      tester,
    ) async {
      await pumpRoute(
        tester,
        route,
        size: const Size(360, 640),
        textScale: 1.3,
        frames: 6,
      );
      // Long enough to clear the splash timer and the page transition.
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('no overflow at 360x640: $route', (tester) async {
      await pumpRoute(tester, route, size: const Size(360, 640), frames: 6);
      await tester.pump(const Duration(seconds: 2));
    });
  }

  testWidgets('no overflow at 430x932', (tester) async {
    await pumpRoute(tester, AppRoutes.homePath, size: const Size(430, 932));
  });

  testWidgets('no overflow at 390x844', (tester) async {
    await pumpRoute(tester, AppRoutes.homePath, size: const Size(390, 844));
  });
}
