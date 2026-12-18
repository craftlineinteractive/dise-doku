import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show GlobalKey, NavigatorObserver, NavigatorState;
import 'package:go_router/go_router.dart';

import '../purchases/product_catalog.dart' show ShopTab;
import '../../features/dev_gallery/dev_gallery_screen.dart';
import '../../features/dev_gallery/level_lab_page.dart';
import '../../features/dev_gallery/lottie_lab_page.dart';
import '../../features/dev_gallery/map_lab_page.dart';
import '../../features/dev_gallery/preview/game_preview_screen.dart';
import '../../features/dev_gallery/purchase_lab_page.dart';
import '../../features/dev_gallery/save_lab_page.dart';
import '../../features/dev_gallery/sound_lab_page.dart';
import '../../features/game/presentation/pages/game_page.dart';
import '../../features/game/presentation/pages/level_complete_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/map/presentation/pages/level_map_page.dart';
import '../../features/settings/presentation/pages/credits_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/shop/presentation/pages/shop_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import 'app_routes.dart';
import 'game_page_transition.dart';
import 'not_found_page.dart';

/// Start the app on another route without a code change, for a device pass:
/// `flutter run --dart-define=INITIAL_ROUTE=/dev/level-lab`.
const String _initialRouteOverride = String.fromEnvironment('INITIAL_ROUTE');

/// Whole app router. Every route uses the game page transition.
GoRouter buildAppRouter({
  String? initialLocation,
  List<NavigatorObserver>? observers,
  GlobalKey<NavigatorState>? navigatorKey,
}) {
  final start = initialLocation ??
      (_initialRouteOverride.isEmpty ? AppRoutes.splashPath : _initialRouteOverride);
  return GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: start,
    observers: observers ?? const [],
    errorBuilder: (context, state) =>
        NotFoundPage(location: state.uri.toString()),
    routes: [
      gameRoute(
        path: AppRoutes.splashPath,
        name: AppRoutes.splash,
        builder: (context) => const SplashPage(),
      ),
      gameRoute(
        path: AppRoutes.homePath,
        name: AppRoutes.home,
        builder: (context) => const HomePage(),
      ),
      gameRoute(
        path: AppRoutes.levelsPath,
        name: AppRoutes.levels,
        stateBuilder: (context, state) {
          final level = int.tryParse(state.uri.queryParameters['level'] ?? '');
          return LevelMapPage(initialLevel: level);
        },
      ),
      gameRoute(
        path: AppRoutes.gamePath,
        name: AppRoutes.game,
        stateBuilder: (context, state) {
          final raw = state.pathParameters['level'];
          return GamePage(level: int.tryParse(raw ?? '') ?? 1);
        },
      ),
      gameRoute(
        path: AppRoutes.levelCompletePath,
        name: AppRoutes.levelComplete,
        stateBuilder: (context, state) {
          final raw = state.pathParameters['level'];
          final level = int.tryParse(raw ?? '') ?? 1;
          final extra = state.extra;
          return LevelCompletePage(
            level: level,
            dice: extra is List<int> ? extra : const <int>[],
          );
        },
      ),
      gameRoute(
        path: AppRoutes.settingsPath,
        name: AppRoutes.settings,
        builder: (context) => const SettingsPage(),
      ),
      gameRoute(
        path: AppRoutes.shopPath,
        name: AppRoutes.shop,
        stateBuilder: (context, state) {
          final tabRaw = state.uri.queryParameters['tab'];
          final tab = switch (tabRaw) {
            'boosters' => ShopTab.boosters,
            'special' => ShopTab.special,
            'coins' => ShopTab.coins,
            _ => null,
          };
          return ShopPage(
            initialTab: tab,
            focusProductId: state.uri.queryParameters['product'],
          );
        },
      ),
      gameRoute(
        path: AppRoutes.creditsPath,
        name: AppRoutes.credits,
        builder: (context) => const CreditsPage(),
      ),
      if (kDebugMode) ...[
        gameRoute(
          path: AppRoutes.devGalleryPath,
          name: AppRoutes.devGallery,
          builder: (context) => const DevGalleryScreen(),
        ),
        gameRoute(
          path: AppRoutes.gamePreviewPath,
          name: AppRoutes.gamePreview,
          builder: (context) => const GamePreviewScreen(),
        ),
        gameRoute(
          path: AppRoutes.levelLabPath,
          name: AppRoutes.levelLab,
          builder: (context) => const LevelLabPage(),
        ),
        gameRoute(
          path: AppRoutes.saveLabPath,
          name: AppRoutes.saveLab,
          builder: (context) => const SaveLabPage(),
        ),
        gameRoute(
          path: AppRoutes.soundLabPath,
          name: AppRoutes.soundLab,
          builder: (context) => const SoundLabPage(),
        ),
        gameRoute(
          path: AppRoutes.lottieLabPath,
          name: AppRoutes.lottieLab,
          builder: (context) => const LottieLabPage(),
        ),
        gameRoute(
          path: AppRoutes.purchaseLabPath,
          name: AppRoutes.purchaseLab,
          builder: (context) => const PurchaseLabPage(),
        ),
        gameRoute(
          path: AppRoutes.mapLabPath,
          name: AppRoutes.mapLab,
          builder: (context) => const MapLabPage(),
        ),
      ],
    ],
  );
}
