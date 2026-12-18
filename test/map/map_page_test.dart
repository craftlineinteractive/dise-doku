import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/map/domain/map_config.dart';
import 'package:disedoku/features/map/domain/path_geometry.dart';
import 'package:disedoku/features/map/domain/section_theme.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pages/pages_test_helpers.dart';

const ValueKey<String> _listKey = ValueKey<String>('map-list');

Future<void> _pumpMap(
  WidgetTester tester, {
  required int level,
  int? highestCompleted,
  int? mapSeenLevel,
  int? currentOverride,
  Size size = const Size(420, 900),
  double textScale = 1.0,
  String? location,
}) async {
  final profile = testProfile(
    currentLevel: currentOverride ?? level,
    highestCompleted: highestCompleted ?? (level - 1).clamp(0, 10000),
    mapSeenLevel: mapSeenLevel ?? level,
  );
  await pumpRoute(
    tester,
    location ?? AppRoutes.levelsPath,
    size: size,
    textScale: textScale,
    overrides: [initialProfileProvider.overrideWithValue(profile)],
  );
}

ScrollableState _scrollable(WidgetTester tester) =>
    tester.state<ScrollableState>(
      find.descendant(
        of: find.byKey(_listKey),
        matching: find.byType(Scrollable),
      ),
    );

double _maxScroll(WidgetTester tester) {
  final body = tester.getSize(find.byKey(_listKey));
  final total =
      MapConfig.startCapHeight + MapConfig.totalHeight + MapConfig.topCapHeight;
  return (total - body.height).clamp(0.0, double.infinity);
}

void _expectNearTarget(WidgetTester tester, int level, {double margin = 3}) {
  final body = tester.getSize(find.byKey(_listKey));
  final top = tester.getTopLeft(find.byKey(_listKey)).dy;
  final node = find.byKey(ValueKey<String>('map-node-$level'));
  expect(node, findsOneWidget);
  final center = tester.getCenter(node);
  final expected = top + body.height * MapConfig.viewportTargetRatio;
  expect(center.dy, closeTo(expected, margin));
  expect(center.dx, inInclusiveRange(body.width * 0.1, body.width * 0.9));
}

int _aliveChunks() {
  var alive = 0;
  for (var c = 0; c < MapConfig.chunkCount; c++) {
    if (find.byKey(ValueKey<String>('map-chunk-$c')).evaluate().isNotEmpty) {
      alive++;
    }
  }
  return alive;
}

void main() {
  for (final level in [1, 7, 100, 101, 250, 5000, 10000]) {
    testWidgets('current level $level is visible on open', (tester) async {
      await _pumpMap(tester, level: level);
      // The header names the section at the viewport centre, one level above
      // the current node at 62 percent.
      final section = PathGeometry.sectionOf(level + 1);
      expect(find.text('Section $section'), findsOneWidget);

      final body = tester.getSize(find.byKey(_listKey));
      final top = tester.getTopLeft(find.byKey(_listKey)).dy;
      final node = find.byKey(ValueKey<String>('map-node-$level'));
      expect(node, findsOneWidget);
      final center = tester.getCenter(node);
      expect(center.dy, greaterThan(top));
      expect(
        center.dy,
        lessThanOrEqualTo(
          top + body.height * MapConfig.viewportTargetRatio + 2,
        ),
      );
      if (level != 10000) {
        _expectNearTarget(tester, level);
      }
    });
  }

  testWidgets('level 10001 clamps to 10000 and shows the all-done cap', (
    tester,
  ) async {
    await _pumpMap(
      tester,
      level: 10000,
      currentOverride: 10001,
      highestCompleted: 10000,
    );
    expect(
      find.byKey(const ValueKey<String>('map-node-10000')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('map-top-cap')), findsOneWidget);
    expect(find.text('All levels completed'), findsOneWidget);
    expect(find.text('Section 100'), findsOneWidget);
  });

  testWidgets('a level before 10000 does not show the all-done cap text', (
    tester,
  ) async {
    await _pumpMap(tester, level: 10000, highestCompleted: 9999);
    expect(
      find.byKey(const ValueKey<String>('map-node-10000')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('map-top-cap')), findsOneWidget);
    expect(find.text('All levels completed'), findsNothing);
  });

  testWidgets('header section title follows a programmatic scroll', (
    tester,
  ) async {
    await _pumpMap(tester, level: 1);
    expect(find.text('Section 1'), findsOneWidget);
    final position = _scrollable(tester).position;
    final bodyHeight = tester.getSize(find.byKey(_listKey)).height;
    position.jumpTo(
      PathGeometry.scrollOffsetForLevel(
        150,
        viewportHeight: bodyHeight,
        maxScrollExtent: _maxScroll(tester),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Section 2'), findsOneWidget);
    expect(find.text('Section 1'), findsNothing);

    position.jumpTo(0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Section 1'), findsOneWidget);
  });

  testWidgets('go-to-current appears off screen and returns to the node', (
    tester,
  ) async {
    await _pumpMap(tester, level: 250);
    expect(find.byKey(const ValueKey<String>('map-go-current')), findsNothing);

    final position = _scrollable(tester).position;
    position.jumpTo(
      (position.pixels + 3 * MapConfig.chunkHeight).clamp(
        0.0,
        _maxScroll(tester),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      find.byKey(const ValueKey<String>('map-go-current')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey<String>('map-go-current')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey<String>('map-go-current')), findsNothing);
    _expectNearTarget(tester, 250);
  });

  testWidgets('the ?level= query opens the map at that level', (tester) async {
    await _pumpMap(
      tester,
      level: 1,
      location: '${AppRoutes.levelsPath}?level=5000',
    );
    expect(find.text('Section 51'), findsOneWidget);
    _expectNearTarget(tester, 5000);
    expect(find.byKey(const ValueKey<String>('map-node-1')), findsNothing);
  });

  testWidgets('map fits text scale 1.3 on a small phone without overflow', (
    tester,
  ) async {
    await _pumpMap(
      tester,
      level: 6,
      size: const Size(360, 640),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Section 1'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('map-progress-pill')),
      findsOneWidget,
    );
  });

  testWidgets('chunk count stays small after long jumps across the map', (
    tester,
  ) async {
    await _pumpMap(tester, level: 5000);
    expect(_aliveChunks(), inInclusiveRange(1, 8));
    final position = _scrollable(tester).position;
    final bodyHeight = tester.getSize(find.byKey(_listKey)).height;
    final max = _maxScroll(tester);
    for (final level in [1, 9800, 1200, 7600, 300, 10000, 2500, 5000]) {
      position.jumpTo(
        PathGeometry.scrollOffsetForLevel(
          level,
          viewportHeight: bodyHeight,
          maxScrollExtent: max,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(_aliveChunks(), inInclusiveRange(1, 8), reason: 'at $level');
    }
  });

  testWidgets('dark section header title uses the readable theme colour', (
    tester,
  ) async {
    await _pumpMap(tester, level: 5000);
    // The header sits on the background of the current level's section.
    final theme = themeFor(PathGeometry.sectionOf(5000));
    final title = tester.widget<Text>(find.text('Section 51'));
    final color = title.style?.color;
    expect(color, theme.titleOnBackground);
    expect(contrastRatio(color!, theme.bgTop), greaterThanOrEqualTo(4.5));
  });

  testWidgets('all levels completed profile shows completed node 10000', (
    tester,
  ) async {
    final profile = PlayerProfile.fromJson({
      'schemaVersion': 4,
      'currentLevel': 10001,
      'highestCompleted': 10000,
      'mapSeenLevel': 10000,
    });
    expect(profile.currentLevel, 10001);
    await pumpRoute(
      tester,
      AppRoutes.levelsPath,
      overrides: [initialProfileProvider.overrideWithValue(profile)],
    );
    expect(
      find.byKey(const ValueKey<String>('map-node-10000')),
      findsOneWidget,
    );
    expect(find.text('All levels completed'), findsOneWidget);
  });
}
