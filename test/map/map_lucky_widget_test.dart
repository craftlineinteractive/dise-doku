import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/storage/memory_json_store.dart';
import 'package:disedoku/features/map/domain/lucky_spots.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pages/pages_test_helpers.dart';

void main() {
  testWidgets('a lucky spot appears when unlocked and pays only once', (
    tester,
  ) async {
    final spot = LuckySpots.spotsForSection(1).first;
    final current = spot.levelAfter;
    final store = MemoryJsonStore();
    await pumpRoute(
      tester,
      AppRoutes.levelsPath,
      frames: 1,
      overrides: [
        storeProvider.overrideWithValue(store),
        initialProfileProvider.overrideWithValue(
          testProfile(
            currentLevel: current,
            highestCompleted: current - 1,
            mapSeenLevel: current,
            coins: 100,
          ),
        ),
      ],
    );
    await tester.pump(const Duration(milliseconds: 60));
    final key = ValueKey<String>('map-lucky-${spot.id}');
    expect(find.byKey(key), findsOneWidget);
    expect(find.text('0/3'), findsOneWidget);

    await tester.tap(find.byKey(key));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final container = ProviderScope.containerOf(tester.element(find.byKey(key)));
    expect(container.read(profileProvider).coins, 100 + spot.reward);
    expect(
      container.read(profileProvider).luckySpotsFound,
      contains(spot.id),
    );
    expect(find.text('1/3'), findsOneWidget);
    // The spot is now the dim marker and a second tap changes nothing.
    await tester.tap(find.byKey(key));
    await tester.pump(const Duration(milliseconds: 100));
    expect(container.read(profileProvider).coins, 100 + spot.reward);
    await tester.pump(const Duration(milliseconds: 600));
  });

  testWidgets('a locked lucky spot is not drawn', (tester) async {
    final spot = LuckySpots.spotsForSection(1).first;
    await pumpRoute(
      tester,
      AppRoutes.levelsPath,
      frames: 1,
      overrides: [
        initialProfileProvider.overrideWithValue(
          testProfile(
            currentLevel: spot.levelAfter - 1,
            highestCompleted: spot.levelAfter - 2,
            mapSeenLevel: spot.levelAfter - 1,
          ),
        ),
      ],
    );
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byKey(ValueKey<String>('map-lucky-${spot.id}')), findsNothing);
  });

  testWidgets('collecting all 3 shows the one-time all-found toast', (
    tester,
  ) async {
    final spots = LuckySpots.spotsForSection(1);
    final current = spots.last.levelAfter;
    final already = {spots[0].id, spots[1].id};
    await pumpRoute(
      tester,
      AppRoutes.levelsPath,
      frames: 1,
      overrides: [
        initialProfileProvider.overrideWithValue(
          testProfile(
            currentLevel: current,
            highestCompleted: current - 1,
            mapSeenLevel: current,
            luckySpotsFound: already,
            coins: 100,
          ),
        ),
      ],
    );
    await tester.pump(const Duration(milliseconds: 60));
    final last = spots.last;
    final key = ValueKey<String>('map-lucky-${last.id}');
    // Scroll the chunk of the spot into view if it is just off screen.
    await tester.ensureVisible(find.byKey(key));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(key));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('All lucky spots found!'), findsOneWidget);
    expect(find.text('3/3'), findsOneWidget);
    await flushToasts(tester);
  });
}
