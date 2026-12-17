import 'dart:io';

import 'package:clock/clock.dart';
import 'package:disedoku/core/ads/ads_gate.dart';
import 'package:disedoku/core/ads/ads_mode.dart';
import 'package:disedoku/core/ads/ads_providers.dart';
import 'package:disedoku/core/ads/consent_service.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/hearts/application/hearts_controller.dart';
import 'package:disedoku/features/home/presentation/pages/home_page.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/shared_widgets/ads/adaptive_banner_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';

import 'app_harness.dart';

class _GrantedConsent implements ConsentService {
  @override
  bool get canRequestAds => true;

  @override
  bool get privacyOptionsRequired => false;

  @override
  Future<ConsentState> gather() async => const ConsentState.granted();

  @override
  Future<void> showPrivacyOptions() async {}
}

/// Emulator flows for ads: deterministic fake mode flows plus one real-SDK
/// test-mode smoke check with Google's sample IDs.
/// Run fake flows: flutter test integration_test/ads_flow_test.dart
///   -d emulator-5554 --dart-define=INITIAL_ROUTE=/home --plain-name "fake"
/// Run smoke: same without --plain-name.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpFor(WidgetTester tester, Duration total) async {
    const step = Duration(milliseconds: 100);
    var elapsed = Duration.zero;
    while (elapsed < total) {
      await tester.pump(step);
      elapsed += step;
    }
  }

  Future<void> go(WidgetTester tester, String location) async {
    final router = GoRouter.of(tester.element(find.byType(HomePage)));
    router.go(location);
    await pumpFor(tester, const Duration(seconds: 2));
  }

  testWidgets('fake: extra moves restores the board and survives a restart', (
    tester,
  ) async {
    final dir = await tempSaveDir();
    final t0 = DateTime.utc(2026, 12, 16, 12);
    final clock = Clock(() => t0);
    var container = await pumpApp(
      tester,
      directory: dir,
      clock: clock,
      overrides: [adsModeProvider.overrideWithValue(AdsMode.fake)],
    );
    await go(tester, AppRoutes.gameFor(13));
    container.read(gameControllerProvider.notifier).debugExpendMoves();
    await pumpFor(tester, const Duration(seconds: 1));
    expect(find.text('Out of moves'), findsOneWidget);
    expect(container.read(heartsProvider).count, 4);

    await tester.tap(find.text('+3 moves · Watch ad'));
    await pumpFor(tester, const Duration(seconds: 1));
    expect(find.text('Out of moves'), findsNothing);
    expect(container.read(gameControllerProvider).game!.status, GameStatus.playing);
    expect(container.read(gameControllerProvider).game!.movesLeft, 3);
    expect(container.read(heartsProvider).count, 5);
    final grant = container
        .read(profileProvider)
        .recentGrants
        .where((id) => id.startsWith('extra-moves-13-'));
    expect(grant, hasLength(1));

    await stopApp(tester, container);
    container = await pumpApp(
      tester,
      directory: dir,
      clock: clock,
      overrides: [adsModeProvider.overrideWithValue(AdsMode.fake)],
    );
    await go(tester, AppRoutes.gameFor(13));
    final resumed = container.read(gameControllerProvider).game!;
    expect(resumed.status, GameStatus.playing);
    expect(resumed.movesLeft, 3);
    expect(resumed.bonusMoves, 3);
    expect(container.read(gameControllerProvider).extraMovesUsed, isTrue);
    expect(container.read(heartsProvider).count, 5);
    expect(Directory(dir.path).existsSync(), isTrue);
  });

  testWidgets('smoke: real SDK test mode loads sample ads and one banner', (
    tester,
  ) async {
    final dir = await tempSaveDir();
    final container = await pumpApp(
      tester,
      directory: dir,
      settle: const Duration(seconds: 4),
      overrides: [
        adsModeProvider.overrideWithValue(AdsMode.test),
        consentServiceProvider.overrideWithValue(_GrantedConsent()),
      ],
    );
    var runtime = container.read(adsRuntimeProvider);
    if (!runtime.sdkInitialized) {
      // The cold-start init can pass the 2 s startup budget on an emulator.
      // The documented behavior is one retry on the next resume.
      container.read(adsStartupProvider).handleLifecycle(true);
      await pumpFor(tester, const Duration(seconds: 4));
      runtime = container.read(adsRuntimeProvider);
    }
    final gate = container.read(adsGateProvider);
    final ids = container.read(adUnitIdsProvider);
    final sdk = container.read(adSdkProvider);
    // Report every fact clearly so a failed run names the exact cause.
    // ignore: avoid_print
    print(
      'REAL_SDK_SMOKE initialized=${runtime.sdkInitialized} '
      'adsAllowed=${gate.adsAllowed} rewardedId=${ids.rewarded} '
      'interstitialId=${ids.interstitial}',
    );
    expect(runtime.sdkInitialized, isTrue, reason: 'MobileAds.initialize failed');
    if (find.byType(HomePage).evaluate().isNotEmpty) {
      final bannerBefore = find.byType(AdaptiveBannerView).evaluate().length;
      expect(bannerBefore, 1, reason: 'one banner host view on home');
      final router = GoRouter.of(tester.element(find.byType(HomePage)));
      router.go(AppRoutes.gameFor(1));
      await pumpFor(tester, const Duration(seconds: 2));
      final bannerGame = find.byType(AdaptiveBannerView).evaluate().length;
      expect(bannerGame, 1, reason: 'same single banner view on game route');
    }

    final interstitial = await sdk.loadInterstitial(ids.interstitial!);
    final rewarded = await sdk.loadRewarded(ids.rewarded!);
    // ignore: avoid_print
    print(
      'REAL_SDK_SMOKE interstitial=${interstitial != null ? "loaded" : "failed"} '
      'rewarded=${rewarded != null ? "loaded" : "failed"}',
    );
    if (interstitial == null) {
      fail(
        'Sample interstitial failed to load: GoogleAdSdk.onAdFailedToLoad '
        'returned null (check logcat for the AdMob error code; emulator '
        'needs Google Play services and network).',
      );
    }
    if (rewarded == null) {
      fail(
        'Sample rewarded ad failed to load: GoogleAdSdk.onAdFailedToLoad '
        'returned null (check logcat for the AdMob error code; emulator '
        'needs Google Play services and network).',
      );
    }
    await interstitial.dispose();
    await rewarded.dispose();
    expect(ids.banner, isNotNull);
    expect(container.read(adsRuntimeProvider).bannerSize, isNotNull);
  });
}
