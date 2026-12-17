import 'dart:async';

import 'package:disedoku/core/ads/ads_gate.dart';
import 'package:disedoku/core/ads/ads_mode.dart';
import 'package:disedoku/core/ads/ads_providers.dart';
import 'package:disedoku/core/ads/consent_service.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ads/fakes.dart';
import 'pages_test_helpers.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 16, 12);
  final install = t0.subtract(const Duration(days: 1));

  PlayerProfile readyProfile({int level = 5, int hearts = 5}) => testProfile(
    currentLevel: level,
    highestCompleted: level,
    hearts: hearts,
    heartState: heartsWithTimer(hearts, t0),
    firstLaunchUtcMillis: install.millisecondsSinceEpoch,
    completedSinceInterstitial: 3,
  );

  Future<FakeInterstitialService> pumpComplete(
    WidgetTester tester, {
    required PlayerProfile profile,
    bool ready = true,
    Completer<void>? showGate,
    int level = 5,
    bool adsRemoved = false,
  }) async {
    final interstitial = FakeInterstitialService(ready: ready, showGate: showGate);
    await pumpRoute(
      tester,
      AppRoutes.levelCompleteFor(level),
      size: const Size(360, 640),
      overrides: [
        clockProvider.overrideWithValue(TestClockSource(t0).clock),
        adsModeProvider.overrideWithValue(AdsMode.test),
        initialProfileProvider.overrideWithValue(profile),
        interstitialServiceProvider.overrideWithValue(interstitial),
        adsRemovedProvider.overrideWithValue(adsRemoved),
      ],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.text('Completed')),
    );
    container.read(adsRuntimeProvider.notifier)
      ..setConsent(const ConsentState.granted())
      ..setSdkInitialized(true);
    await tester.pump();
    return interstitial;
  }

  testWidgets('Continue shows one interstitial and records counters', (
    tester,
  ) async {
    final interstitial = await pumpComplete(tester, profile: readyProfile());
    await tester.tap(find.text('Continue').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(interstitial.showCalls, 1);
    expect(find.text('Level 6'), findsWidgets);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    final p = container.read(profileProvider);
    expect(p.completedSinceInterstitial, 0);
    expect(p.interstitialsToday, 1);
    expect(p.interstitialsDate, isNotNull);
    expect(p.lastInterstitialUtcMillis, t0.millisecondsSinceEpoch);
  });

  testWidgets('Home shows one interstitial then goes home', (tester) async {
    final interstitial = await pumpComplete(tester, profile: readyProfile());
    await tester.tap(find.text('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(interstitial.showCalls, 1);
    expect(find.text('PLAY'), findsOne);
  });

  testWidgets('not ready navigates at once and preloads for next time', (
    tester,
  ) async {
    final interstitial = await pumpComplete(
      tester,
      profile: readyProfile(),
      ready: false,
    );
    await tester.tap(find.text('Continue').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(interstitial.showCalls, 0);
    expect(interstitial.preloadCalls, 1);
    expect(find.text('Level 6'), findsWidgets);
  });

  testWidgets('not shown when ads are removed', (tester) async {
    final interstitial = await pumpComplete(
      tester,
      profile: readyProfile(),
      adsRemoved: true,
    );
    await tester.tap(find.text('Continue').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    expect(interstitial.showCalls, 0);
    expect(find.text('Level 6'), findsWidgets);
  });

  testWidgets('NoHeartsDialog path never shows an interstitial', (
    tester,
  ) async {
    final interstitial = await pumpComplete(
      tester,
      profile: readyProfile(level: 10, hearts: 0),
      level: 10,
    );
    await tester.tap(find.text('Continue').first);
    await pumpDialog(tester);
    expect(find.text('Out of hearts'), findsOne);
    expect(interstitial.showCalls, 0);
  });

  testWidgets('double tap during a showing ad navigates only once', (
    tester,
  ) async {
    final gate = Completer<void>();
    final interstitial = await pumpComplete(
      tester,
      profile: readyProfile(),
      showGate: gate,
    );
    await tester.tap(find.text('Continue').first);
    await tester.pump();
    await tester.tap(find.text('Continue').first);
    await tester.pump();
    expect(interstitial.showCalls, 1);
    gate.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('Level 6'), findsWidgets);
    expect(interstitial.showCalls, 1);
  });
}
