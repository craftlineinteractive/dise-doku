import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: DiceDokuApp()));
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
