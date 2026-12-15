
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';

import 'app_harness.dart';

/// Device screenshots for the persistent data layer check, driven through
/// `/dev/save-lab`. Run with:
/// flutter drive --driver=test_driver/integration_test.dart
/// --target=integration_test/save_lab_screens_test.dart -d emulator-5554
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

  testWidgets('capture the save lab screens', (tester) async {
    final dir = await tempSaveDir();
    var container = await pumpApp(tester, directory: dir, settle: const Duration(seconds: 3));
    await binding.convertFlutterSurfaceToImage();

    Future<void> go(String location) async {
      // Fresh lookup each time: a restart builds a new router.
      GoRouter.of(tester.element(find.byType(Navigator).first)).go(location);
      await pumpFor(tester, const Duration(seconds: 1));
    }

    Future<void> tapText(String label) async {
      await tester.tap(find.text(label).last);
      await pumpFor(tester, const Duration(milliseconds: 500));
    }

    Future<void> shot(String name) async {
      await pumpFor(tester, const Duration(milliseconds: 400));
      await binding.takeScreenshot(name);
    }

    // 1. Hearts 3 with the countdown on Home.
    await go(AppRoutes.saveLabPath);
    await tapText('Reset profile');
    await tapText('Hearts 3');
    await go(AppRoutes.homePath);
    await shot('save_home_hearts3');

    // 2. Hearts 0, level 11: PLAY opens the dialog and the timer ticks.
    await go(AppRoutes.saveLabPath);
    await tester.enterText(find.byKey(const ValueKey('save-lab-level')), '11');
    await tapText('Jump to level');
    await tapText('Hearts 0');
    await go(AppRoutes.homePath);
    await tester.tap(find.text('PLAY').first);
    await pumpFor(tester, const Duration(seconds: 1));
    await shot('save_no_hearts_dialog');
    await pumpFor(tester, const Duration(seconds: 2));
    await shot('save_no_hearts_tick');
    await tapText('Not now');

    // 3. "Last seen -31 min" grants one heart.
    await go(AppRoutes.saveLabPath);
    await tapText('Hearts 3');
    await tapText('Last seen -31 min (refill 1)');
    await shot('save_lab_rewind');
    await go(AppRoutes.homePath);
    await shot('save_home_after_refill');

    // 4. Daily dot shows while claimable, then disappears after claiming.
    await go(AppRoutes.saveLabPath);
    await tapText('Daily reward claimable');
    await go(AppRoutes.homePath);
    await shot('save_home_daily_dot');
    await tapText('Reward');
    await pumpFor(tester, const Duration(milliseconds: 600));
    await tapText('Claim 50');
    await pumpFor(tester, const Duration(milliseconds: 600));
    await tester.tap(find.text('Claim').first);
    await pumpFor(tester, const Duration(milliseconds: 800));
    // Restart: Home now has no red dot because today is claimed.
    await stopApp(tester, container);
    container = await pumpApp(tester, directory: dir, settle: const Duration(seconds: 3));
    await shot('save_home_daily_claimed');

    // 5. Coins survive a full app restart (new bootstrap on the same files).
    await go(AppRoutes.saveLabPath);
    await tapText('+100 coins');
    final coinsBefore = container.read(profileProvider).coins;
    await stopApp(tester, container);
    container = await pumpApp(tester, directory: dir, settle: const Duration(seconds: 3));
    expect(container.read(profileProvider).coins, coinsBefore);
    expect(find.text('$coinsBefore'), findsOneWidget);
    await shot('save_home_coins_after_restart');
  });
}
