import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/home/presentation/pages/home_page.dart';
import 'package:disedoku/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';

/// Device screenshots for the Part B report. Run with:
/// flutter drive --driver=test_driver/integration_test.dart
/// --target=integration_test/screenshots_test.dart -d emulator-5554
/// --dart-define=INITIAL_ROUTE=/home
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpFor(WidgetTester tester, Duration total) async {
    const step = Duration(milliseconds: 100);
    var elapsed = Duration.zero;
    while (elapsed < total) {
      await tester.pump(step);
      elapsed += step;
    }
  }

  testWidgets('capture the Part B screens', (tester) async {
    app.main();
    await pumpFor(tester, const Duration(seconds: 3));
    final router = GoRouter.of(tester.element(find.byType(HomePage)));

    await binding.convertFlutterSurfaceToImage();

    Future<void> shot(String location, String name, Duration wait) async {
      router.go(location);
      await pumpFor(tester, wait);
      await binding.takeScreenshot(name);
    }

    await shot(AppRoutes.levelCompleteFor(5), 'complete_5', const Duration(seconds: 1));
    await shot(
      AppRoutes.levelCompleteFor(19),
      'complete_19',
      const Duration(seconds: 1),
    );
    await shot(
      AppRoutes.levelCompleteFor(20),
      'complete_20',
      const Duration(seconds: 1),
    );
    await shot(AppRoutes.gameFor(11), 'game_11_chips', const Duration(seconds: 2));
    await shot(
      AppRoutes.gameFor(12),
      'game_12_tutorial',
      const Duration(seconds: 2),
    );
    await shot(AppRoutes.gameFor(16), 'game_16_chip', const Duration(seconds: 2));
  });
}
