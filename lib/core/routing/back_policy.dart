import 'app_routes.dart';

/// What a system back press does on a route or overlay.
enum BackAction {
  /// Back does nothing (Splash, forced tutorials, loading overlays, purchase
  /// in progress).
  ignore,

  /// Home: first press shows the exit toast, a second press within 2 s exits.
  exitOnSecondPress,

  /// Pop to the previous screen; go Home when there is nothing to pop.
  popOrHome,

  /// Normal pop only.
  pop,

  /// Run the level leave flow (dialog only for a started attempt).
  leaveGame,

  /// Same as the Level Completed Home button (go Home).
  completeToHome,
}

/// Pure route key -> back action table.
///
/// [routeKey] is a route location (`/home`, `/game/7`), a route pattern, or
/// one of the overlay keys below.
abstract final class BackPolicy {
  static const String dialogKey = 'overlay:dialog';
  static const String sheetKey = 'overlay:sheet';
  static const String tutorialKey = 'overlay:tutorial';
  static const String adLoadingKey = 'overlay:adLoading';
  static const String purchaseKey = 'overlay:purchase';

  static BackAction actionFor(String routeKey) {
    final path = Uri.tryParse(routeKey)?.path ?? routeKey;

    if (routeKey == tutorialKey ||
        routeKey == adLoadingKey ||
        routeKey == purchaseKey) {
      return BackAction.ignore;
    }
    if (routeKey == dialogKey || routeKey == sheetKey) {
      return BackAction.pop;
    }

    if (path == AppRoutes.splashPath) return BackAction.ignore;
    if (path == AppRoutes.homePath) return BackAction.exitOnSecondPress;
    if (path == AppRoutes.gamePath || path.startsWith('/game/')) {
      return BackAction.leaveGame;
    }
    if (path == AppRoutes.levelCompletePath ||
        path.startsWith('/level-complete/')) {
      return BackAction.completeToHome;
    }
    if (path == AppRoutes.settingsPath ||
        path == AppRoutes.shopPath ||
        path == AppRoutes.levelsPath ||
        path == AppRoutes.creditsPath) {
      return BackAction.popOrHome;
    }
    if (path.startsWith('/dev/')) return BackAction.pop;

    // Unknown or not-found pages: never exit the app from a page.
    return BackAction.popOrHome;
  }
}
