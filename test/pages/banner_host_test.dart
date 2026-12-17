import 'dart:async';

import 'package:disedoku/core/ads/ad_sdk.dart';
import 'package:disedoku/core/ads/ads_gate.dart';
import 'package:disedoku/core/ads/ads_mode.dart';
import 'package:disedoku/core/ads/ads_providers.dart';
import 'package:disedoku/core/ads/consent_service.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/home/presentation/pages/home_page.dart';
import 'package:disedoku/shared_widgets/ads/banner_host.dart';
import 'package:disedoku/shared_widgets/ads/banner_slot.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../ads/fakes.dart';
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

  testWidgets('real banner collapses when the profile has adsRemoved', (
    tester,
  ) async {
    final sdk = FakeAdSdk();
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      size: const Size(360, 640),
      overrides: [
        adsModeProvider.overrideWithValue(AdsMode.test),
        adSdkProvider.overrideWithValue(sdk),
        initialProfileProvider.overrideWithValue(testProfile(adsRemoved: true)),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomePage)),
    );
    container.read(adsRuntimeProvider.notifier)
      ..setConsent(const ConsentState.granted())
      ..setSdkInitialized(true)
      ..setBannerSize(const AdSizeInfo(width: 360, height: 58));
    await tester.pump();
    expect(tester.getSize(find.byType(BannerHost)).height, 0);
    expect(sdk.banners, isEmpty);
  });

  testWidgets('a failed banner load keeps the reserved white box', (
    tester,
  ) async {
    final sdk = FakeAdSdk(bannerFails: true);
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      size: const Size(360, 640),
      overrides: [
        adsModeProvider.overrideWithValue(AdsMode.test),
        adSdkProvider.overrideWithValue(sdk),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomePage)),
    );
    container.read(adsRuntimeProvider.notifier)
      ..setConsent(const ConsentState.granted())
      ..setSdkInitialized(true)
      ..setBannerSize(const AdSizeInfo(width: 360, height: 58));
    await tester.pump();
    await tester.pump();
    expect(tester.getSize(find.byType(BannerHost)).height, 58);
    expect(find.byKey(const ValueKey('fake-banner-ca-app-pub-3940256099942544/9214589741')), findsNothing);
    expect(sdk.banners, hasLength(1));
    // White reserved box is still in place while waiting for the retry.
    expect(
      find.descendant(
        of: find.byType(BannerHost),
        matching: find.byType(ColoredBox),
      ),
      findsWidgets,
    );
    // Let the 2 s retry run and succeed, so no timer is left pending.
    sdk.bannerFails = false;
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(sdk.banners, hasLength(2));
    expect(tester.getSize(find.byType(BannerHost)).height, 58);
  });

  testWidgets('real banner is created once across home, game and complete', (
    tester,
  ) async {
    final gate = Completer<void>();
    final sdk = FakeAdSdk(bannerGate: gate);
    await pumpRoute(
      tester,
      AppRoutes.homePath,
      size: const Size(360, 640),
      overrides: [
        adsModeProvider.overrideWithValue(AdsMode.test),
        adSdkProvider.overrideWithValue(sdk),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomePage)),
    );
    container.read(adsRuntimeProvider.notifier)
      ..setConsent(const ConsentState.granted())
      ..setSdkInitialized(true)
      ..setBannerSize(const AdSizeInfo(width: 360, height: 58));
    await tester.pump();

    // Loading: reserved height stays stable, no jump.
    expect(tester.getSize(find.byType(BannerHost)).height, 58);
    expect(sdk.banners, hasLength(1));
    expect(sdk.banners.single.loadCalls, 1);
    final viewState = tester.state(find.byKey(const ValueKey('adaptive-banner')));
    final hostState = tester.state(find.byType(BannerHost));

    gate.complete();
    await tester.pump();
    expect(tester.getSize(find.byType(BannerHost)).height, 58);
    expect(find.byKey(const ValueKey('fake-banner-ca-app-pub-3940256099942544/9214589741')), findsOne);

    final router = GoRouter.of(tester.element(find.byType(HomePage)));
    router.go('/game/1');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    router.go(AppRoutes.levelCompleteFor(5));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));

    expect(sdk.banners, hasLength(1));
    expect(sdk.banners.single.loadCalls, 1);
    expect(
      identical(tester.state(find.byKey(const ValueKey('adaptive-banner'))), viewState),
      isTrue,
    );
    expect(identical(tester.state(find.byType(BannerHost)), hostState), isTrue);
  });
}
