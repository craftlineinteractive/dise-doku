import 'package:clock/clock.dart';
import 'package:disedoku/core/ads/ads_mode.dart';
import 'package:disedoku/core/ads/ads_providers.dart';
import 'package:disedoku/core/routing/app_router.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/theme/app_text_styles.dart';
import 'package:disedoku/core/theme/app_theme.dart';
import 'package:disedoku/features/hearts/domain/heart_state.dart';
import 'package:disedoku/features/profile/domain/booster_kind.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:disedoku/l10n/app_localizations.dart';
import 'package:disedoku/l10n/locale_override.dart';
import 'package:disedoku/l10n/locale_resolution.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:disedoku/shared_widgets/ads/banner_host.dart';
import 'package:disedoku/shared_widgets/purchases/purchase_feedback_host.dart';
import 'package:disedoku/shared_widgets/buttons/icon_game_button.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';

export '../ui/ui_test_helpers.dart';

/// The real app router inside the real theme, for page-level tests.
Widget routerApp({
  String initialLocation = AppRoutes.homePath,
  double textScale = 1.0,
  List<dynamic> overrides = const [],
}) {
  final hasAdsMode = overrides.any((o) => o.origin == adsModeProvider);
  return ProviderScope(
    // Widget tests never touch the ad SDK unless a test asks for a mode.
    overrides: [
      if (!hasAdsMode) adsModeProvider.overrideWithValue(AdsMode.fake),
      ...overrides.cast(),
    ],
    child: _TestApp(initialLocation: initialLocation, textScale: textScale),
  );
}

/// Mirrors `DiceDokuApp`: the picked language wins over the device one, and
/// the one banner host sits below the navigator.
class _TestApp extends ConsumerStatefulWidget {
  const _TestApp({required this.initialLocation, required this.textScale});

  final String initialLocation;
  final double textScale;

  @override
  ConsumerState<_TestApp> createState() => _TestAppState();
}

class _TestAppState extends ConsumerState<_TestApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final GoRouter _router = buildAppRouter(
    navigatorKey: _navigatorKey,
    initialLocation: widget.initialLocation,
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      locale: ref.watch(localeOverrideProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: resolveAppLocale,
      routerConfig: _router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(widget.textScale),
        ),
        child: DefaultTextStyle(
          style: AppTextStyles.body,
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(child: child ?? const SizedBox.shrink()),
                  BannerHost(router: _router),
                ],
              ),
              PurchaseFeedbackHost(navigatorKey: _navigatorKey),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pumps the router at [location] on a fixed surface and advances a few frames
/// instead of `pumpAndSettle` (the logo sweep and the pulsing nodes never
/// settle).
Future<void> pumpRoute(
  WidgetTester tester,
  String location, {
  Size size = const Size(420, 900),
  double textScale = 1.0,
  int frames = 8,
  List<dynamic> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    // A new key gives every pump a fresh app state, so a second route really
    // starts on its route (a router keeps its first location).
    KeyedSubtree(
      key: ValueKey<String>('test-route-$location-$textScale'),
      child: routerApp(
        initialLocation: location,
        textScale: textScale,
        overrides: overrides,
      ),
    ),
  );
  await tester.pump();
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

/// Pumps long enough for a queued toast to show and dismiss itself, so no
/// timer is left pending when the test ends.
Future<void> flushToasts(WidgetTester tester) async {
  for (var i = 0; i < 45; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Pumps a dialog's entrance animation.
Future<void> pumpDialog(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Finds a round icon button by its tooltip (the icon has no Tooltip widget).
Finder iconButton(String tooltip) => find.byWidgetPredicate(
  (widget) => widget is IconGameButton && widget.tooltip == tooltip,
);

/// Builds a profile for a page test with only the fields it needs.
PlayerProfile testProfile({
  int coins = 100,
  int hearts = 5,
  int currentLevel = 1,
  int highestCompleted = 0,
  int pendingChests = 0,
  int chestsOpened = 0,
  int? streakDay,
  String? lastClaimLocalDate,
  List<String> recentGrants = const [],
  bool level1TutorialSeen = false,
  bool clearDecoysTutorialSeen = false,
  bool clearDecoysFreeUsed = false,
  Map<BoosterKind, int>? boosters,
  HeartState? heartState,
  int firstLaunchUtcMillis = 1,
  int? lastInterstitialUtcMillis,
  int completedSinceInterstitial = 0,
  int interstitialsToday = 0,
  String? interstitialsDate,
  bool adsRemoved = false,
  Set<String> luckySpotsFound = const {},
  int mapSeenLevel = 1,
}) {
  return PlayerProfile(
    coins: coins,
    currentLevel: currentLevel,
    highestCompleted: highestCompleted,
    pendingChests: pendingChests,
    chestsOpened: chestsOpened,
    streakDay: streakDay ?? 0,
    lastClaimLocalDate: lastClaimLocalDate,
    recentGrants: recentGrants,
    level1TutorialSeen: level1TutorialSeen,
    clearDecoysTutorialSeen: clearDecoysTutorialSeen,
    clearDecoysFreeUsed: clearDecoysFreeUsed,
    boosters: boosters ??
        const {
          BoosterKind.undo: 3,
          BoosterKind.clearDecoys: 1,
          BoosterKind.reveal: 1,
        },
    hearts: heartState ?? HeartState(count: hearts),
    firstLaunchUtcMillis: firstLaunchUtcMillis,
    lastInterstitialUtcMillis: lastInterstitialUtcMillis,
    completedSinceInterstitial: completedSinceInterstitial,
    interstitialsToday: interstitialsToday,
    interstitialsDate: interstitialsDate,
    adsRemoved: adsRemoved,
    luckySpotsFound: luckySpotsFound,
    mapSeenLevel: mapSeenLevel,
  );
}

/// A hearts state with a running 30 minute timer from [nowUtc].
HeartState heartsWithTimer(int count, DateTime nowUtc) => HeartState(
  count: count,
  nextRefillAtUtc: nowUtc
          .add(const Duration(minutes: 30))
          .millisecondsSinceEpoch,
  lastSeenUtc: nowUtc.millisecondsSinceEpoch,
);

/// A mutable time source for page tests. [clock] reads [now].
class TestClockSource {
  TestClockSource(this.now);

  DateTime now;

  void elapse(Duration duration) => now = now.add(duration);

  Clock get clock => Clock(() => now);
}
