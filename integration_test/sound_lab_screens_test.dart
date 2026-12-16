import 'package:disedoku/core/routing/app_routes.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';

import 'app_harness.dart';

/// Device screenshots of the debug Sound lab. Run with:
/// flutter drive --driver=test_driver/integration_test.dart
/// --target=integration_test/sound_lab_screens_test.dart -d emulator-5554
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

  testWidgets('capture the Sound lab screens', (tester) async {
    final dir = await tempSaveDir();
    final container = await pumpApp(tester, directory: dir);
    await binding.convertFlutterSurfaceToImage();

    final router = GoRouter.of(tester.element(find.byType(Navigator).first));
    router.go(AppRoutes.soundLabPath);
    await pumpFor(tester, const Duration(seconds: 1));

    Future<void> shot(String name) async {
      await pumpFor(tester, const Duration(milliseconds: 400));
      await binding.takeScreenshot(name);
    }

    await shot('audio_sound_lab_top');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -520));
    await pumpFor(tester, const Duration(milliseconds: 400));
    await shot('audio_sound_lab_sfx');
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('sound-lab-choices')),
      600,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFor(tester, const Duration(milliseconds: 400));
    await shot('audio_sound_lab_choices');
    await stopApp(tester, container);
  });
}
