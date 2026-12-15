import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/presentation/widgets/clear_decoys_tutorial.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/game/presentation/widgets/new_feature_chip.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

List<String> _chipNames(WidgetTester tester) => [
  for (final element in tester.widgetList<NewFeatureChip>(
    find.byType(NewFeatureChip),
  ))
    element.name,
];

void main() {
  testWidgets('no NEW chip before level 11', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(10));
    expect(find.byType(NewFeatureChip), findsNothing);
  });

  testWidgets('level 11 shows up to two NEW chips', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(11));
    expect(_chipNames(tester), ['Limited moves', 'Decoys']);
  });

  testWidgets('level 13 shows the newest chip first', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(13));
    expect(_chipNames(tester), ['Clear Decoys', 'Limited moves']);
  });

  testWidgets('level 14 shows the Clear Decoys chip', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(14));
    expect(_chipNames(tester), ['Clear Decoys']);
  });

  testWidgets('no chip on level 15', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(15));
    expect(find.byType(NewFeatureChip), findsNothing);
  });

  testWidgets('level 16 shows the Reveal chip', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(16));
    expect(_chipNames(tester), ['Reveal']);
  });

  testWidgets('level 18 still shows the Reveal chip', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(18));
    expect(_chipNames(tester), ['Reveal']);
  });

  testWidgets('level 19 shows no chip', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(19));
    expect(find.byType(NewFeatureChip), findsNothing);
  });

  testWidgets('the Clear Decoys tutorial blocks input and ends on a use', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.gameFor(12), size: const Size(390, 844));

    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    expect(find.byType(ClearDecoysTutorial), findsOne);
    expect(find.textContaining('Clear Decoys removes'), findsOne);

    // Another button is under the dim layer: the tap does nothing.
    await tester.tap(find.text('Hint').last, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));
    expect(container.read(gameControllerProvider).hintsUsed, 0);
    expect(find.byType(ClearDecoysTutorial), findsOne);

    // The spotlight over the Clear Decoys button ends the tutorial and uses
    // the booster for free.
    await tester.tap(
      find.byKey(const ValueKey('clear-decoys-tutorial-target')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(ClearDecoysTutorial), findsNothing);
    expect(container.read(gameControllerProvider).clearUsedFree, isTrue);
    expect(
      container.read(profileProvider).clearDecoysTutorialSeen,
      isTrue,
    );
    await flushToasts(tester);
  });

  testWidgets('the tutorial runs once and not on a later level 12 visit', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.gameFor(12), size: const Size(390, 844));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );

    await tester.tap(
      find.byKey(const ValueKey('clear-decoys-tutorial-target')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ClearDecoysTutorial), findsNothing);

    container.read(gameControllerProvider.notifier).restart();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(ClearDecoysTutorial), findsNothing);
    await flushToasts(tester);
  });
}
