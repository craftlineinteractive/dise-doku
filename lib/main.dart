import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/game/application/game_controller.dart';
import 'features/levels/data/asset_level_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Read the first level section before the game opens, so level 1 is real
  // from the first frame. Later sections load while the player thinks.
  final levels = AssetLevelRepository();
  await levels.preload(1);
  runApp(
    ProviderScope(
      overrides: [levelRepositoryProvider.overrideWithValue(levels)],
      child: const DiceDokuApp(),
    ),
  );
}

class DiceDokuApp extends StatelessWidget {
  const DiceDokuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'DiceDoku',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      routerConfig: buildAppRouter(),
      builder: (context, child) {
        // Keep the kit's layouts usable whatever the OS text scale is.
        return MediaQuery.withClampedTextScaling(
          minScaleFactor: 1.0,
          maxScaleFactor: 1.5,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
