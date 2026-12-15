import 'package:disedoku/app/bootstrap.dart';
import 'package:disedoku/core/storage/memory_json_store.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/hearts/domain/heart_state.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/features/settings/application/settings_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

void main() {
  testWidgets('settings and language persist across a restart', (tester) async {
    final store = MemoryJsonStore();
    final boot1 = await bootstrap(store: store);
    await pumpRoute(
      tester,
      AppRoutes.settingsPath,
      overrides: boot1.overrides(),
    );

    final container = ProviderScope.containerOf(
      tester.element(find.text('Music')),
    );
    final musicSwitch = find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == 'GameSwitch',
    );
    // Tap the first switch (Music) through its row.
    await tester.tap(musicSwitch.first);
    await tester.pump();
    expect(container.read(settingsProvider).music, isFalse);

    await tester.tap(find.text('Language'));
    await pumpDialog(tester);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Español'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Configuración'), findsOneWidget);
    await flushToasts(tester);

    // Restart: a new bootstrap reads the same folder.
    final boot2 = await bootstrap(store: store);
    expect(boot2.settings.music, isFalse);
    expect(boot2.localeTag, 'es');

    await pumpRoute(
      tester,
      AppRoutes.settingsPath,
      overrides: boot2.overrides(),
    );
    final container2 = ProviderScope.containerOf(
      tester.element(find.text('Configuración')),
    );
    expect(container2.read(settingsProvider).music, isFalse);
    expect(container2.read(settingsProvider).sfx, isTrue);
  });

  testWidgets('Reset progress resets the profile but keeps settings', (
    tester,
  ) async {
    final store = MemoryJsonStore();
    await store.write(
      'profile',
      testProfile(
        coins: 999,
        currentLevel: 20,
        highestCompleted: 19,
        hearts: 0,
        heartState: const HeartState(count: 0),
      ).toJson(),
    );
    final boot = await bootstrap(store: store);
    await pumpRoute(tester, AppRoutes.settingsPath, overrides: boot.overrides());
    final container = ProviderScope.containerOf(
      tester.element(find.text('Music')),
    );
    container.read(settingsProvider.notifier).setMusic(false);
    await boot.store.write('game_in_progress', {'level': 20});

    await tester.tap(find.text('Reset progress'));
    await pumpDialog(tester);
    await tester.tap(find.text('Reset').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final profile = container.read(profileProvider);
    expect(profile.coins, 100);
    expect(profile.currentLevel, 1);
    expect(profile.highestCompleted, 0);
    expect(profile.hearts.count, 5);
    expect(profile.hearts.nextRefillAtUtc, isNull);
    expect(container.read(settingsProvider).music, isFalse);
    expect(await boot.store.read('game_in_progress'), isNull);
    expect(find.text('Progress reset'), findsOneWidget);
    await flushToasts(tester);
  });

  testWidgets('Home reads coins and hearts from the saved profile', (
    tester,
  ) async {
    final store = MemoryJsonStore();
    await store.write(
      'profile',
      testProfile(coins: 555, currentLevel: 12, hearts: 4).toJson(),
    );
    final boot = await bootstrap(store: store);
    await pumpRoute(tester, AppRoutes.homePath, overrides: boot.overrides());
    expect(find.text('555'), findsOneWidget);
    expect(find.text('4/5'), findsOneWidget);
    expect(find.text('Level 12'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 500));
  });
}
