import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/shared_widgets/ads/banner_slot.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

void main() {
  testWidgets('reserves 60 logical px and shows the debug placeholder', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        const Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: 360, child: BannerSlot()),
        ),
      ),
    );
    await tester.pump();

    expect(tester.getSize(find.byType(BannerSlot)).height, 60);
    expect(find.byKey(const ValueKey('banner-slot-placeholder')), findsOne);
    expect(find.text('Banner ad'), findsOne);
  });

  testWidgets('collapses to zero when ads are disabled', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [bannerAdsEnabledProvider.overrideWithValue(false)],
        child: testApp(
          const Align(
            alignment: Alignment.topCenter,
            child: SizedBox(width: 360, child: BannerSlot()),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.getSize(find.byType(BannerSlot)).height, 0);
    expect(find.text('Banner ad'), findsNothing);
  });

  testWidgets('every page except splash reserves the slot', (tester) async {
    for (final route in const [
      AppRoutes.homePath,
      AppRoutes.shopPath,
      AppRoutes.settingsPath,
      AppRoutes.creditsPath,
      '/game/7',
    ]) {
      await pumpRoute(tester, route, size: const Size(360, 640));
      expect(
        find.byType(BannerSlot),
        findsOne,
        reason: 'banner slot on $route',
      );
      expect(
        tester.getSize(find.byType(BannerSlot)).height,
        60,
        reason: 'reserved height on $route',
      );
    }
  });

  testWidgets('splash has no banner slot', (tester) async {
    await pumpRoute(tester, AppRoutes.splashPath);
    expect(find.byType(BannerSlot), findsNothing);

    // Let the splash timer fire so no timer is pending at teardown.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 600));
  });

  testWidgets('game screen fits at 360x640 with the slot', (tester) async {
    await pumpRoute(tester, '/game/7', size: const Size(360, 640));

    expect(find.byType(BannerSlot), findsOne);
    expect(find.text('MOVES'), findsOne);

    final rect = tester.getRect(find.byType(BannerSlot));
    expect(rect.bottom, lessThanOrEqualTo(640));
  });
}
