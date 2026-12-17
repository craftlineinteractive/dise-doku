import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app/bootstrap.dart';
import 'core/ads/ads_providers.dart';
import 'core/audio/app_audio_service.dart';
import 'core/audio/audio_providers.dart';
import 'core/audio/music_director.dart';
import 'core/feedback/audio_ui_feedback.dart';
import 'core/feedback/haptic_ui_feedback.dart';
import 'core/feedback/ui_feedback_provider.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_spacing.dart';
import 'core/theme/app_theme.dart';
import 'core/time/clock_provider.dart';
import 'features/game/application/game_controller.dart';
import 'features/levels/data/asset_level_repository.dart';
import 'features/profile/application/profile_controller.dart';
import 'features/settings/application/settings_controller.dart';
import 'l10n/app_localizations.dart';
import 'l10n/locale_override.dart';
import 'l10n/locale_resolution.dart';
import 'shared_widgets/ads/banner_host.dart';
import 'shared_widgets/buttons/game_button.dart';
import 'shared_widgets/panels/game_panel.dart';
import 'shared_widgets/purchases/purchase_feedback_host.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Read the first level section before the game opens, so level 1 is real
  // from the first frame. Later sections load while the player thinks.
  final levels = AssetLevelRepository();
  await levels.preload(1);
  // Load the store, profile, settings and locale before the first frame.
  final boot = await bootstrap();
  runApp(
    ProviderScope(
      overrides: [
        ...boot.overrides(),
        levelRepositoryProvider.overrideWithValue(levels),
        // Real audio, driven by the saved settings and the app lifecycle.
        audioServiceProvider.overrideWith((ref) {
          final audio = AppAudioService(
            playerFactory: ref.watch(soundPlayerFactoryProvider),
            clock: ref.watch(clockProvider),
            musicEnabled: ref.read(settingsProvider).music,
            sfxEnabled: ref.read(settingsProvider).sfx,
          );
          ref.listen(settingsProvider, (_, next) {
            audio.setSettings(music: next.music, sfx: next.sfx);
          });
          ref.onDispose(audio.dispose);
          return audio;
        }),
        // Audio plus real haptics, each respecting its Settings switch.
        uiFeedbackProvider.overrideWith((ref) {
          final haptics = ref.watch(settingsProvider.select((s) => s.haptics));
          return AudioUiFeedback(
            audio: ref.watch(audioServiceProvider),
            haptics: HapticUiFeedback(hapticsEnabled: haptics),
          );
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

class _DiceDokuAppState extends ConsumerState<DiceDokuApp>
    with WidgetsBindingObserver {
  /// One router for the whole app, so the banner host keeps its state when
  /// routes change.
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _router = buildAppRouter(
      navigatorKey: _navigatorKey,
      observers: [
        MusicNavigatorObserver(audio: ref.read(audioServiceProvider)),
      ],
    );
    // Ads start after the first frame, so they never block the splash.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final view = WidgetsBinding.instance.platformDispatcher.views.first;
      final widthDp = (view.physicalSize.width / view.devicePixelRatio).round();
      ref.read(adsStartupProvider).start(widthDp: widthDp);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    ref.read(audioServiceProvider).handleLifecycle(state);
    final foreground = state == AppLifecycleState.resumed;
    ref.read(rewardedAdServiceProvider).handleLifecycle(foreground);
    ref.read(interstitialServiceProvider).handleLifecycle(state);
    ref.read(adsStartupProvider).handleLifecycle(foreground);
    // Going to the background: put every pending save on disk now.
    if (!foreground) {
      ref.read(writeQueueProvider).flushNow();
    }
  }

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
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(child: child ?? const SizedBox.shrink()),
                  // The one banner of the app: above the navigator, below
                  // every route, dialog and sheet.
                  BannerHost(router: _router),
                ],
              ),
              const _AdLoadingOverlay(),
              PurchaseFeedbackHost(navigatorKey: _navigatorKey),
            ],
          ),
        );
      },
    );
  }
}

/// Non-dismissable "Loading ad..." layer while a rewarded ad is not ready.
class _AdLoadingOverlay extends ConsumerWidget {
  const _AdLoadingOverlay();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(adLoadingProvider);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (!controller.visible) return const SizedBox.shrink();
        final l10n = context.l10n;
        return Positioned.fill(
          child: ColoredBox(
            color: AppColors.barrier,
            child: Center(
              child: GamePanel(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.adLoading),
                    const SizedBox(height: AppSpacing.md),
                    GameButton(
                      label: l10n.commonCancel,
                      variant: GameButtonVariant.ghost,
                      size: GameButtonSize.small,
                      onPressed: controller.cancel,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
