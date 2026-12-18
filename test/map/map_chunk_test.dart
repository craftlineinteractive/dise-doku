import 'package:disedoku/features/map/domain/lucky_spots.dart';
import 'package:disedoku/features/map/domain/map_node_state.dart';
import 'package:disedoku/features/map/domain/path_geometry.dart';
import 'package:disedoku/features/map/domain/section_theme.dart';
import 'package:disedoku/features/map/presentation/widgets/lucky_spot_widget.dart';
import 'package:disedoku/features/map/presentation/widgets/map_chunk.dart';
import 'package:disedoku/features/map/presentation/widgets/map_glyphs.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pages/pages_test_helpers.dart';

Future<void> _pumpChunk(
  WidgetTester tester, {
  required int chunk,
  required PlayerProfile profile,
  bool showGeometry = false,
  void Function(int level, MapNodeState state)? onNodeTap,
  void Function(LuckySpot spot)? onLuckyTap,
}) async {
  tester.view.physicalSize = const Size(420, 920);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    testApp(
      MapChunk(
        chunkIndex: chunk,
        width: 420,
        theme: themeFor(chunk ~/ 10 + 1),
        profile: profile,
        pulse: 0.5,
        onNodeTap: onNodeTap ?? (_, _) {},
        onLuckyTap: onLuckyTap,
        showGeometry: showGeometry,
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('chunk 0 builds its 10 nodes and passes state on tap', (
    tester,
  ) async {
    final taps = <(int, MapNodeState)>[];
    await _pumpChunk(
      tester,
      chunk: 0,
      profile: testProfile(currentLevel: 3, highestCompleted: 2),
      onNodeTap: (level, state) => taps.add((level, state)),
    );
    for (var level = 1; level <= 10; level++) {
      expect(
        find.byKey(ValueKey<String>('map-node-$level')),
        findsOneWidget,
        reason: 'node $level',
      );
    }
    expect(find.byKey(const ValueKey<String>('map-node-11')), findsNothing);
    await tester.tap(find.byKey(const ValueKey<String>('map-node-1')));
    await tester.tap(find.byKey(const ValueKey<String>('map-node-3')));
    await tester.tap(find.byKey(const ValueKey<String>('map-node-4')));
    expect(taps.map((t) => t.$1), [1, 3, 4]);
    expect(taps[0].$2.status, MapNodeStatus.completed);
    expect(taps[1].$2.status, MapNodeStatus.current);
    expect(taps[2].$2.status, MapNodeStatus.locked);
  });

  testWidgets('chest badge appears on level 20 in chunk 1 only', (
    tester,
  ) async {
    await _pumpChunk(
      tester,
      chunk: 1,
      profile: testProfile(currentLevel: 21, highestCompleted: 20),
    );
    expect(find.byType(ChestGlyph), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('map-node-20')), findsOneWidget);

    await _pumpChunk(tester, chunk: 0, profile: testProfile(currentLevel: 1));
    expect(find.byType(ChestGlyph), findsNothing);
  });

  testWidgets('section gates split between the two chunks', (tester) async {
    await _pumpChunk(tester, chunk: 0, profile: testProfile(currentLevel: 1));
    expect(find.byKey(const ValueKey<String>('map-gate-2')), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('map-gate-start-2')),
      findsNothing,
    );

    // Chunk 9 ends section 1: top gate to section 2.
    await _pumpChunk(tester, chunk: 9, profile: testProfile(currentLevel: 1));
    expect(find.byKey(const ValueKey<String>('map-gate-2')), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('map-gate-start-2')),
      findsNothing,
    );

    // Chunk 10 starts section 2: bottom gate half of the same gate.
    await _pumpChunk(tester, chunk: 10, profile: testProfile(currentLevel: 1));
    expect(find.byKey(const ValueKey<String>('map-gate-2')), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('map-gate-start-2')),
      findsOneWidget,
    );
  });

  testWidgets('geometry debug overlay is added only when asked', (
    tester,
  ) async {
    bool hasGeometry() => find
        .byWidgetPredicate(
          (w) =>
              w is CustomPaint &&
              w.painter.runtimeType.toString().contains('Geometry'),
        )
        .evaluate()
        .isNotEmpty;

    await _pumpChunk(tester, chunk: 0, profile: testProfile(currentLevel: 1));
    expect(hasGeometry(), isFalse);
    await _pumpChunk(
      tester,
      chunk: 0,
      profile: testProfile(currentLevel: 1),
      showGeometry: true,
    );
    expect(hasGeometry(), isTrue);
  });

  testWidgets('lucky spots render only when unlocked, found is dim', (
    tester,
  ) async {
    final spot = LuckySpots.spotsForSection(1).first;
    final chunk = PathGeometry.chunkOf(spot.levelBefore);
    final key = ValueKey<String>('map-lucky-${spot.id}');

    await _pumpChunk(
      tester,
      chunk: chunk,
      profile: testProfile(currentLevel: spot.levelBefore),
      onLuckyTap: (_) {},
    );
    expect(find.byKey(key), findsNothing);

    await _pumpChunk(
      tester,
      chunk: chunk,
      profile: testProfile(currentLevel: spot.levelAfter),
      onLuckyTap: (_) {},
    );
    expect(find.byKey(key), findsOneWidget);

    // Without a tap handler (chunk used in goldens) no lucky widgets.
    await _pumpChunk(
      tester,
      chunk: chunk,
      profile: testProfile(currentLevel: spot.levelAfter),
    );
    expect(find.byKey(key), findsNothing);

    final tapped = <LuckySpot>[];
    await _pumpChunk(
      tester,
      chunk: chunk,
      profile: testProfile(currentLevel: spot.levelAfter),
      onLuckyTap: tapped.add,
    );
    await tester.tap(find.byKey(key));
    expect(tapped.map((s) => s.id), [spot.id]);

    // A found spot is drawn as the dim marker and ignores taps.
    await _pumpChunk(
      tester,
      chunk: chunk,
      profile: testProfile(
        currentLevel: spot.levelAfter,
        luckySpotsFound: {spot.id},
      ),
      onLuckyTap: tapped.add,
    );
    final widget = tester.widget<LuckySpotWidget>(find.byKey(key));
    expect(widget.found, isTrue);
    await tester.tap(find.byKey(key));
    expect(tapped.length, 1);
  });
}
