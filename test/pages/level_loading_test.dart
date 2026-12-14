import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/levels/data/asset_level_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

/// A cold start on a level above section 1 must show that level, not a sample.
void main() {
  for (final level in const [250, 5000, 10000]) {
    testWidgets('opening level $level directly loads its own section', (
      tester,
    ) async {
      final repository = AssetLevelRepository();
      // Read the real section from the bundle before the first frame.
      await tester.runAsync(() => repository.preload(level));
      expect(repository.isLoaded(repository.sectionOf(level)), isTrue);

      await pumpRoute(
        tester,
        AppRoutes.gameFor(level),
        overrides: [levelRepositoryProvider.overrideWithValue(repository)],
      );

      expect(find.text('Level $level'), findsWidgets);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(GameHud)),
      );
      final session = container.read(gameControllerProvider);
      expect(session.levelNumber, level);
      expect(session.game, isNotNull);
      expect(session.game!.level.id, '$level');
      expect(session.game!.movesUsed, 0);
    });
  }
}
