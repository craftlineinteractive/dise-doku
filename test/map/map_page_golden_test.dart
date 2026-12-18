import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/profile/domain/level_stars_codec.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pages/pages_test_helpers.dart';

const ValueKey<String> _sceneKey = ValueKey<String>('map-golden-scene');

PlayerProfile _profile({
  required int current,
  required int highest,
  required int seen,
  Map<int, int> stars = const {},
}) {
  var code = '';
  stars.forEach((level, value) {
    code = LevelStarsCodec.withBest(code, level, value);
  });
  return testProfile(
    currentLevel: current,
    highestCompleted: highest,
    mapSeenLevel: seen,
  ).copyWith(bestStars: code);
}

Future<void> _pump(WidgetTester tester, PlayerProfile profile) async {
  tester.view.physicalSize = const Size(420, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    KeyedSubtree(
      key: _sceneKey,
      child: routerApp(
        initialLocation: AppRoutes.levelsPath,
        overrides: [initialProfileProvider.overrideWithValue(profile)],
      ),
    ),
  );
  await tester.pump();
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 120)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

Future<void> _expectGolden(WidgetTester tester, String name) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 150)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
  await expectLater(
    find.byKey(_sceneKey),
    matchesGoldenFile('goldens/$name.png'),
  );
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('map start at level 1 golden', (tester) async {
    await _pump(tester, _profile(current: 1, highest: 0, seen: 1));
    await _expectGolden(tester, 'map_start_level1');
  });

  testWidgets('section boundary 100 to 101 golden', (tester) async {
    await _pump(
      tester,
      _profile(
        current: 101,
        highest: 100,
        seen: 101,
        stars: {for (var l = 95; l <= 100; l++) l: (l % 3) + 1},
      ),
    );
    await _expectGolden(tester, 'map_boundary_100');
  });

  testWidgets('current node with stars on the left golden', (tester) async {
    await _pump(
      tester,
      _profile(
        current: 7,
        highest: 6,
        seen: 7,
        stars: {1: 3, 2: 2, 3: 1, 4: 3, 5: 2, 6: 1},
      ),
    );
    await _expectGolden(tester, 'map_current_stars');
  });

  testWidgets('level start sheet golden', (tester) async {
    await _pump(
      tester,
      _profile(
        current: 5,
        highest: 4,
        seen: 5,
        stars: {1: 3, 2: 2, 3: 1, 4: 3},
      ),
    );
    await tester.tap(find.byKey(const ValueKey<String>('map-node-5')));
    await pumpDialog(tester);
    await tester.pump(const Duration(milliseconds: 500));
    await _expectGolden(tester, 'map_start_sheet');
  });

  testWidgets('section unlock banner golden', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final profile = _profile(
      current: 101,
      highest: 100,
      seen: 100,
      stars: {for (var l = 96; l <= 100; l++) l: (l % 3) + 1},
    );
    await tester.pumpWidget(
      KeyedSubtree(
        key: _sceneKey,
        child: routerApp(
          initialLocation: AppRoutes.levelsPath,
          overrides: [initialProfileProvider.overrideWithValue(profile)],
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    // One 320 ms hop, then gate slide (450) and banner in (300).
    await tester.pump(const Duration(milliseconds: 340));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      find.byKey(const ValueKey<String>('map-section-banner')),
      findsOneWidget,
    );
    await _expectGolden(tester, 'map_section_banner');
  });
}
