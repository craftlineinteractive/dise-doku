import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/map/domain/map_config.dart';
import 'package:disedoku/features/map/domain/path_geometry.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pages/pages_test_helpers.dart';

void main() {
  testWidgets('map opens with the current node near 62 percent', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.levelsPath,
      overrides: [initialProfileProvider.overrideWithValue(testProfile())],
    );

    expect(find.text('Section 1'), findsOneWidget);
    final node = find.byKey(const ValueKey<String>('map-node-1'));
    expect(node, findsOneWidget);
    final screen = tester.getSize(find.byType(WidgetsApp));
    final center = tester.getCenter(node);
    expect(center.dy, closeTo(screen.height * 0.62, 80));
    expect(find.text('0/100'), findsOneWidget);
  });

  testWidgets('only visible chunks build on a long map', (tester) async {
    await pumpRoute(
      tester,
      AppRoutes.levelsPath,
      overrides: [
        initialProfileProvider.overrideWithValue(
          testProfile(currentLevel: 5000),
        ),
      ],
    );
    final chunks = find.byKey(const ValueKey<String>('map-list'));
    expect(chunks, findsOneWidget);
    var alive = 0;
    for (var c = 0; c < MapConfig.chunkCount; c++) {
      if (find.byKey(ValueKey<String>('map-chunk-$c')).evaluate().isNotEmpty) {
        alive++;
      }
    }
    expect(alive, greaterThan(0));
    expect(alive, lessThanOrEqualTo(8));
    expect(
      PathGeometry.chunkOf(5000),
      inInclusiveRange(0, MapConfig.chunkCount - 1),
    );
  });
}
