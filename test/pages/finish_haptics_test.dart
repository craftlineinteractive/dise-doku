import 'package:disedoku/core/feedback/ui_feedback_provider.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/settings/application/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

void main() {
  testWidgets('the finish hop ticks for the dice then one success bump', (
    tester,
  ) async {
    final feedback = FakeUiFeedback();
    await pumpRoute(
      tester,
      AppRoutes.gameFor(7),
      overrides: [uiFeedbackProvider.overrideWithValue(feedback)],
    );

    ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    ).read(gameControllerProvider.notifier).debugSolve();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 600));

    expect(feedback.heavyImpacts, 1);
    expect(feedback.lightImpacts, greaterThan(0));
  });

  testWidgets('reduce motion skips the stagger and plays one bump', (
    tester,
  ) async {
    final feedback = FakeUiFeedback();
    await pumpRoute(
      tester,
      AppRoutes.gameFor(7),
      overrides: [uiFeedbackProvider.overrideWithValue(feedback)],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameHud)),
    );
    container.read(settingsProvider.notifier).setReduceMotion(true);

    container.read(gameControllerProvider.notifier).debugSolve();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 600));

    expect(feedback.heavyImpacts, 1);
    expect(feedback.lightImpacts, 0);
  });
}
