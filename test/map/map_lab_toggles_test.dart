import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/map/application/map_providers.dart';
import 'package:disedoku/features/map/presentation/pages/level_map_page.dart';
import 'package:disedoku/features/map/presentation/widgets/map_chunk.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/settings/application/settings_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pages/pages_test_helpers.dart';

Future<void> _openLab(WidgetTester tester) async {
  await pumpRoute(tester, AppRoutes.mapLabPath, frames: 3);
}

void main() {
  testWidgets('reduce motion checkbox updates settings and map lab state', (
    tester,
  ) async {
    await _openLab(tester);
    final c = ProviderScope.containerOf(
      tester.element(find.byType(WidgetsApp)),
    );
    expect(c.read(settingsProvider).reduceMotion, isFalse);
    final tile = find.byKey(const ValueKey<String>('map-lab-reduce-motion'));
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pump();
    expect(c.read(settingsProvider).reduceMotion, isTrue);
    expect(c.read(mapLabProvider).reduceMotion, isTrue);
    await tester.tap(tile);
    await tester.pump();
    expect(c.read(settingsProvider).reduceMotion, isFalse);
  });

  testWidgets('geometry checkbox turns on the map debug overlay', (
    tester,
  ) async {
    await _openLab(tester);
    final tile = find.byKey(const ValueKey<String>('map-lab-geometry'));
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pump();
    final c = ProviderScope.containerOf(
      tester.element(find.byType(WidgetsApp)),
    );
    expect(c.read(mapLabProvider).showGeometry, isTrue);

    await tester.ensureVisible(find.text('Jump'));
    await tester.tap(find.text('Jump'));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.byType(LevelMapPage), findsOneWidget);
    final chunk = tester.widget<MapChunk>(
      find.byKey(const ValueKey<String>('map-chunk-0')),
    );
    expect(chunk.showGeometry, isTrue);
  });

  testWidgets('section step buttons move by 100 levels and clamp', (
    tester,
  ) async {
    await _openLab(tester);
    await tester.ensureVisible(find.text('Next section'));
    await tester.tap(find.text('Next section'));
    await tester.pump();
    expect(find.text('Section 2'), findsOneWidget);
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).first)
          .controller
          .text,
      '101',
    );

    await tester.ensureVisible(find.text('Prev section'));
    await tester.tap(find.text('Prev section'));
    await tester.pump();
    expect(find.text('Section 1'), findsOneWidget);
    await tester.tap(find.text('Prev section'));
    await tester.pump();
    expect(find.text('Section 1'), findsOneWidget);
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).first)
          .controller
          .text,
      '1',
    );
  });

  testWidgets('walk button commits from/to levels and opens the map', (
    tester,
  ) async {
    await _openLab(tester);
    await tester.ensureVisible(find.text('Walk'));
    await tester.tap(find.text('Walk'));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    final c = ProviderScope.containerOf(
      tester.element(find.byType(WidgetsApp)),
    );
    expect(c.read(profileProvider).mapSeenLevel, 1);
    expect(c.read(profileProvider).currentLevel, 7);
    expect(find.byType(LevelMapPage), findsOneWidget);
  });

  testWidgets('unlock button commits the next section start and opens map', (
    tester,
  ) async {
    await _openLab(tester);
    await tester.ensureVisible(find.text('Section unlock moment'));
    await tester.tap(find.text('Section unlock moment'));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    final c = ProviderScope.containerOf(
      tester.element(find.byType(WidgetsApp)),
    );
    // The one 320 ms walk finishes in the pumped frames and saves 101.
    expect(c.read(profileProvider).mapSeenLevel, 101);
    expect(c.read(profileProvider).currentLevel, 101);
    expect(find.byType(LevelMapPage), findsOneWidget);
    expect(find.text('Section 2'), findsWidgets);
  });
}
