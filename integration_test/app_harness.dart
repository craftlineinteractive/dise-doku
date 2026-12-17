import 'dart:io';

import 'package:clock/clock.dart';
import 'package:disedoku/app/bootstrap.dart';
import 'package:disedoku/core/ads/ads_mode.dart';
import 'package:disedoku/core/ads/ads_providers.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/levels/data/asset_level_repository.dart';
import 'package:disedoku/features/profile/application/profile_controller.dart';
import 'package:disedoku/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Starts the real app on a file store inside [directory].
///
/// Each call is a fresh process start: new bootstrap, new ProviderScope and a
/// new widget tree, on the same files. An integration test can call it again
/// with the same directory to simulate killing and reopening the app.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  required Directory directory,
  Clock? clock,
  Duration settle = const Duration(seconds: 3),
  List<dynamic> overrides = const [],
}) async {
  final key = UniqueKey();
  final levels = AssetLevelRepository();
  await levels.preload(1);
  final boot = await bootstrap(directory: directory);
  final hasAdsMode = overrides.any((o) => o.origin == adsModeProvider);
  await tester.pumpWidget(
    ProviderScope(
      key: key,
      overrides: [
        ...boot.overrides(),
        // Existing flows stay deterministic: fake ads unless a test asks
        // for a real SDK mode.
        if (!hasAdsMode) adsModeProvider.overrideWithValue(AdsMode.fake),
        ...overrides,
        levelRepositoryProvider.overrideWithValue(levels),
        if (clock != null) clockProvider.overrideWithValue(clock),
      ],
      child: const DiceDokuApp(),
    ),
  );
  const step = Duration(milliseconds: 100);
  var elapsed = Duration.zero;
  while (elapsed < settle) {
    await tester.pump(step);
    elapsed += step;
  }
  return ProviderScope.containerOf(
    tester.element(find.byType(DiceDokuApp)),
  );
}

/// Kills the widget tree and flushes the store, like leaving the app.
Future<void> stopApp(WidgetTester tester, ProviderContainer container) async {
  await container.read(writeQueueProvider).flushNow();
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(milliseconds: 300));
}

/// A fresh temp folder for one test, deleted at the end.
Future<Directory> tempSaveDir() async {
  final dir = await Directory.systemTemp.createTemp('dicedoku_it_');
  addTearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });
  return dir;
}
