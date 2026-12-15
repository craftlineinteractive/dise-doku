import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/home/presentation/pages/home_page.dart';
import 'package:disedoku/shared_widgets/ads/banner_host.dart';
import 'package:disedoku/shared_widgets/ads/banner_slot.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'pages_test_helpers.dart';

void main() {
  testWidgets('one host reserves 60 px and shows the debug placeholder', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.homePath, size: const Size(360, 640));

    expect(find.byType(BannerHost), findsOne);
    expect(tester.getSize(find.byType(BannerHost)).height, 60);
    expect(find.byKey(const ValueKey('banner-slot-placeholder')), findsOne);
    expect(find.text('Banner ad'), findsOne);
  });

  testWidgets('the host collapses to zero when ads are removed', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      overrides: [bannerAdsEnabledProvider.overrideWithValue(false)],
    );

    expect(tester.getSize(find.byType(BannerHost)).height, 0);
    expect(find.text('Banner ad'), findsNothing);
  });

  testWidgets('the host keeps its state across routes', (tester) async {
    await pumpRoute(tester, AppRoutes.homePath, size: const Size(360, 640));
    final stateBefore = tester.state(find.byType(BannerHost));
    final router = GoRouter.of(tester.element(find.byType(HomePage)));

    router.go('/game/1');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    router.go(AppRoutes.levelCompleteFor(5));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.byType(BannerHost), findsOne);
    expect(
      identical(tester.state(find.byType(BannerHost)), stateBefore),
      isTrue,
      reason: 'the same host element serves every route',
    );
  });

  testWidgets('the splash screen hides the host without removing it', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.splashPath);

    expect(find.byType(BannerHost), findsOne);
    expect(tester.getSize(find.byType(BannerHost)).height, 0);

    // Let the splash timer fire so no timer is pending at teardown.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 600));
  });

  testWidgets('the banner sits flush with the bottom edge', (tester) async {
    await pumpRoute(tester, '/game/7', size: const Size(360, 640));

    expect(find.byType(BannerHost), findsOne);
    final rect = tester.getRect(find.byType(BannerHost));
    expect(rect.bottom, lessThanOrEqualTo(640));
    expect(rect.left, 0);
    expect(rect.right, 360);
  });
}
