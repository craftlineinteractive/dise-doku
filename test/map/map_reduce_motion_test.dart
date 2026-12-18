import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/map/application/map_providers.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/settings/application/settings_controller.dart';
import 'package:disedoku/features/settings/domain/settings_state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pages/pages_test_helpers.dart';

void main() {
  testWidgets('reduce motion arrival at 101 saves seen and skips the unlock', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.levelsPath,
      frames: 1,
      overrides: [
        initialProfileProvider.overrideWithValue(
          testProfile(
            currentLevel: 101,
            highestCompleted: 100,
            mapSeenLevel: 100,
          ),
        ),
        initialSettingsProvider.overrideWithValue(
          const SettingsState(reduceMotion: true),
        ),
      ],
    );
    await tester.pump(const Duration(milliseconds: 60));
    final c = ProviderScope.containerOf(
      tester.element(find.byKey(const ValueKey<String>('map-avatar'))),
    );
    expect(c.read(mapControllerProvider).walking, isFalse);
    expect(c.read(mapControllerProvider).unlockSection, isNull);
    expect(c.read(profileProvider).mapSeenLevel, 101);
    expect(find.byKey(const ValueKey<String>('map-avatar')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    expect(
      find.byKey(const ValueKey<String>('map-section-banner')),
      findsNothing,
    );
    expect(c.read(mapControllerProvider).unlockSection, isNull);
  });

  testWidgets('reduce motion arrival within a section saves seen at once', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.levelsPath,
      frames: 1,
      overrides: [
        initialProfileProvider.overrideWithValue(
          testProfile(currentLevel: 8, highestCompleted: 7, mapSeenLevel: 3),
        ),
        initialSettingsProvider.overrideWithValue(
          const SettingsState(reduceMotion: true),
        ),
      ],
    );
    await tester.pump(const Duration(milliseconds: 60));
    final c = ProviderScope.containerOf(
      tester.element(find.byKey(const ValueKey<String>('map-avatar'))),
    );
    expect(c.read(profileProvider).mapSeenLevel, 8);
    expect(c.read(mapControllerProvider).walking, isFalse);
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('reduce motion open at the same level keeps the profile', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.levelsPath,
      frames: 1,
      overrides: [
        initialProfileProvider.overrideWithValue(
          testProfile(currentLevel: 5, highestCompleted: 4, mapSeenLevel: 5),
        ),
        initialSettingsProvider.overrideWithValue(
          const SettingsState(reduceMotion: true),
        ),
      ],
    );
    await tester.pump(const Duration(milliseconds: 60));
    final c = ProviderScope.containerOf(
      tester.element(find.byKey(const ValueKey<String>('map-avatar'))),
    );
    expect(c.read(profileProvider).mapSeenLevel, 5);
    expect(c.read(mapControllerProvider).walking, isFalse);
    await tester.pump(const Duration(milliseconds: 300));
  });
}
