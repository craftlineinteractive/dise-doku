/// Every route path and name in the app. Never write a raw path elsewhere.
abstract final class AppRoutes {
  static const String splashPath = '/splash';
  static const String homePath = '/home';
  static const String levelsPath = '/levels';
  static const String gamePath = '/game/:level';
  static const String levelCompletePath = '/level-complete/:level';
  static const String settingsPath = '/settings';
  static const String shopPath = '/shop';
  static const String creditsPath = '/credits';
  static const String devGalleryPath = '/dev/ui-gallery';
  static const String gamePreviewPath = '/dev/game-preview';
  static const String levelLabPath = '/dev/level-lab';
  static const String saveLabPath = '/dev/save-lab';
  static const String soundLabPath = '/dev/sound-lab';
  static const String lottieLabPath = '/dev/lottie-lab';
  static const String purchaseLabPath = '/dev/purchase-lab';
  static const String mapLabPath = '/dev/map-lab';

  static const String splash = 'splash';
  static const String home = 'home';
  static const String levels = 'levels';
  static const String game = 'game';
  static const String levelComplete = 'levelComplete';
  static const String settings = 'settings';
  static const String shop = 'shop';
  static const String credits = 'credits';
  static const String devGallery = 'devGallery';
  static const String gamePreview = 'gamePreview';
  static const String levelLab = 'levelLab';
  static const String saveLab = 'saveLab';
  static const String soundLab = 'soundLab';
  static const String lottieLab = 'lottieLab';
  static const String purchaseLab = 'purchaseLab';
  static const String mapLab = 'mapLab';

  /// `/game/7` for level 7.
  static String gameFor(int level) => '/game/$level';

  /// `/shop` with an optional tab and focused product.
  static String shopFor({String? tab, String? product}) {
    final query = <String, String>{};
    if (tab != null) query['tab'] = tab;
    if (product != null) query['product'] = product;
    return query.isEmpty
        ? shopPath
        : Uri(path: shopPath, queryParameters: query).toString();
  }

  /// `/level-complete/7` for the screen after level 7.
  static String levelCompleteFor(int level) => '/level-complete/$level';
}
