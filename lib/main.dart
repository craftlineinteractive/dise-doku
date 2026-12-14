import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/feedback/haptic_ui_feedback.dart';
import 'core/feedback/ui_feedback_provider.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/game/application/game_controller.dart';
import 'features/levels/data/asset_level_repository.dart';
import 'features/settings/data/mock/settings_mock.dart';
import 'l10n/app_localizations.dart';
import 'l10n/locale_override.dart';
import 'l10n/locale_resolution.dart';
import 'shared_widgets/ads/banner_host.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Read the first level section before the game opens, so level 1 is real
  // from the first frame. Later sections load while the player thinks.
  final levels = AssetLevelRepository();
  await levels.preload(1);
  runApp(
    ProviderScope(
      overrides: [
        levelRepositoryProvider.overrideWithValue(levels),
        // Real haptics, on only while the Settings switch is on.
        uiFeedbackProvider.overrideWith((ref) {
          final haptics = ref.watch(
            settingsMockProvider.select((s) => s.haptics),
          );
          return HapticUiFeedback(hapticsEnabled: haptics);
        }),
      ],
      child: const DiceDokuApp(),
    ),
  );
}

class DiceDokuApp extends ConsumerStatefulWidget {
  const DiceDokuApp({super.key});

  @override
  ConsumerState<DiceDokuApp> createState() => _DiceDokuAppState();
}

class _DiceDokuAppState extends ConsumerState<DiceDokuApp> {
  /// One router for the whole app, so the banner host keeps its state when
  /// routes change.
  late final GoRouter _router = buildAppRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'DiceDoku',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      routerConfig: _router,
      locale: ref.watch(localeOverrideProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: resolveAppLocale,
      builder: (context, child) {
        // Keep the kit's layouts usable whatever the OS text scale is.
        return MediaQuery.withClampedTextScaling(
          minScaleFactor: 1.0,
          maxScaleFactor: 1.5,
          child: Column(
            children: [
              Expanded(child: child ?? const SizedBox.shrink()),
              // The one banner of the app: above the navigator, below every
              // route, dialog and sheet.
              BannerHost(router: _router),
            ],
          ),
        );
      },
    );
  }
}
