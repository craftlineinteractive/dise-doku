import 'package:disedoku/features/map/application/map_controller.dart';
import 'package:disedoku/features/map/application/map_providers.dart';
import 'package:disedoku/features/map/domain/map_config.dart';
import 'package:disedoku/features/map/domain/section_theme.dart';
import 'package:disedoku/features/map/presentation/widgets/map_avatar.dart';
import 'package:disedoku/features/map/presentation/widgets/section_banner.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/profile/domain/level_stars_codec.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:disedoku/features/settings/application/settings_controller.dart';
import 'package:disedoku/features/settings/domain/settings_state.dart';
import 'package:go_router/go_router.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pages/pages_test_helpers.dart';

PlayerProfile _walkProfile({
  required int current,
  required int seen,
  int? highest,
}) {
  final done = highest ?? (current - 1).clamp(0, MapConfig.totalLevels);
  var stars = '';
  for (var l = (current - 3).clamp(1, MapConfig.totalLevels);
      l <= done && l <= current;
      l++) {
    stars = LevelStarsCodec.withBest(stars, l, 2);
  }
  return testProfile(
    currentLevel: current,
    highestCompleted: done,
    mapSeenLevel: seen,
  ).copyWith(bestStars: stars);
}

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(
      tester.element(find.byType(MapAvatar).first),
    );

Future<void> _pump(
  WidgetTester tester, {
  required int current,
  required int seen,
  bool reduceMotion = false,
}) async {
  await pumpRoute(
    tester,
    AppRoutes.levelsPath,
    frames: 1,
    overrides: [
      initialProfileProvider.overrideWithValue(
        _walkProfile(current: current, seen: seen),
      ),
      initialSettingsProvider.overrideWithValue(
        SettingsState(reduceMotion: reduceMotion),
      ),
    ],
  );
}

void main() {
  testWidgets('avatar walks from mapSeenLevel to currentLevel', (tester) async {
    await _pump(tester, current: 4, seen: 1);
    // Let the first frame start the walk.
    await tester.pump(const Duration(milliseconds: 16));
    final c = _container(tester);
    expect(c.read(mapControllerProvider).walking, isTrue);
    expect(c.read(mapControllerProvider).walkFrom, 1);
    expect(c.read(mapControllerProvider).walkTo, 4);
    expect(find.byKey(const ValueKey<String>('map-avatar')), findsOneWidget);

    // Mid-walk the avatar is above the straight road (hop arc).
    await tester.pump(const Duration(milliseconds: 160));
    expect(c.read(mapControllerProvider).walking, isTrue);
    expect(c.read(profileProvider).mapSeenLevel, 1);

    // Arrival after 3 * 320 ms.
    await tester.pump(const Duration(milliseconds: 900));
    expect(c.read(mapControllerProvider).walking, isFalse);
    expect(c.read(profileProvider).mapSeenLevel, 4);
    // The avatar now stands on the current node.
    final avatar = tester.getCenter(
      find.byKey(const ValueKey<String>('map-avatar')),
    );
    final node = tester.getCenter(find.byKey(const ValueKey<String>('map-node-4')));
    expect((avatar - node).distance, lessThan(12));
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('walk shows at most the last 6 hops', (tester) async {
    await _pump(tester, current: 20, seen: 1);
    await tester.pump(const Duration(milliseconds: 16));
    final c = _container(tester);
    expect(c.read(mapControllerProvider).walkFrom, 14);
    expect(c.read(mapControllerProvider).walkTo, 20);
    expect(c.read(mapControllerProvider).walkHops, 6);
    await tester.pump(const Duration(milliseconds: 2000));
    expect(c.read(profileProvider).mapSeenLevel, 20);
    await tester.pump(const Duration(milliseconds: 200));
  });

  testWidgets('section unlock moment plays after arriving at 101', (
    tester,
  ) async {
    await _pump(tester, current: 101, seen: 100);
    await tester.pump(const Duration(milliseconds: 16));
    final c = _container(tester);
    // One hop of 320 ms.
    await tester.pump(const Duration(milliseconds: 340));
    expect(c.read(mapControllerProvider).walking, isFalse);
    expect(c.read(profileProvider).mapSeenLevel, 101);
    expect(c.read(mapControllerProvider).unlockSection, 2);
    // Gate slides for 450 ms, then the banner drops in.
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const ValueKey<String>('map-section-banner')), findsOne);
    expect(find.text('Section 2'), findsWidgets);
    // Banner holds then slides away; unlock ends after 2600 ms.
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.byKey(const ValueKey<String>('map-section-banner')), findsOne);
    await tester.pump(const Duration(milliseconds: 1200));
    expect(c.read(mapControllerProvider).unlockSection, isNull);
    expect(find.byKey(const ValueKey<String>('map-section-banner')), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('leaving the page mid-walk saves the final mapSeenLevel', (
    tester,
  ) async {
    await _pump(tester, current: 4, seen: 1);
    await tester.pump(const Duration(milliseconds: 100));
    final c = _container(tester);
    expect(c.read(profileProvider).mapSeenLevel, 1);
    final router = GoRouter.of(tester.element(find.byType(MapAvatar).first));
    router.go(AppRoutes.homePath);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final after = ProviderScope.containerOf(
      tester.element(find.byType(Navigator).first),
    );
    expect(after.read(profileProvider).mapSeenLevel, 4);
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('reduce motion places the avatar and saves mapSeenLevel', (
    tester,
  ) async {
    await _pump(tester, current: 4, seen: 1, reduceMotion: true);
    await tester.pump(const Duration(milliseconds: 100));
    final c = _container(tester);
    expect(c.read(mapControllerProvider).walking, isFalse);
    expect(c.read(profileProvider).mapSeenLevel, 4);
    expect(find.byKey(const ValueKey<String>('map-avatar')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('section banner widget renders title and theme name', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        DefaultTextStyle(
          style: const TextStyle(fontFamily: 'Fredoka'),
          child: Center(
            child: SectionBanner(
              section: 2,
              theme: themeFor(2),
              slide: 1,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Section 2'), findsOneWidget);
    expect(find.text('Sandy Shore'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
