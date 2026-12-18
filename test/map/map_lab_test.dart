import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/dev_gallery/map_lab_page.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pages/pages_test_helpers.dart';

void main() {
  testWidgets('map lab builds with controls and 100 theme thumbnails', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.mapLabPath, frames: 3);
    expect(find.byType(MapLabPage), findsOneWidget);
    expect(find.text('Map lab'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('map-lab-level')), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('map-lab-frames')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('map-lab-reduce-motion')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('map-lab-geometry')),
      findsOneWidget,
    );
    expect(find.text('Prev section'), findsOneWidget);
    expect(find.text('Next section'), findsOneWidget);
    expect(find.text('Complete level n'), findsOneWidget);
    expect(find.text('Section unlock moment'), findsOneWidget);
    expect(find.text('Reset lucky spots'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('map-lab-theme-1')),
      findsOneWidget,
    );
  });

  testWidgets('complete level and reset lucky spots change the profile', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      AppRoutes.mapLabPath,
      frames: 2,
      overrides: [
        initialProfileProvider.overrideWithValue(
          testProfile(
            currentLevel: 1,
            luckySpotsFound: const {'s1-0'},
            recentGrants: const ['lucky-1-0', 'win-1'],
            mapSeenLevel: 1,
          ),
        ),
      ],
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('map-lab-level')),
      '20',
    );
    await tester.tap(find.text('Complete level n'));
    await tester.pump(const Duration(milliseconds: 200));
    final c = ProviderScope.containerOf(
      tester.element(find.byType(MapLabPage)),
    );
    expect(c.read(profileProvider).highestCompleted, 20);
    expect(c.read(profileProvider).currentLevel, 21);
    expect(c.read(profileProvider).starsFor(20), 3);

    await tester.tap(find.text('Reset lucky spots'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(c.read(profileProvider).luckySpotsFound, isEmpty);
    expect(c.read(profileProvider).recentGrants, isNot(contains('lucky-1-0')));

    await tester.ensureVisible(find.text('Next section'));
    await tester.tap(find.text('Next section'));
    await tester.pump();
    expect(find.text('Section 2'), findsOneWidget);
  });
}
