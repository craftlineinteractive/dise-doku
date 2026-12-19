import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';

/// Typed navigation. Pages call `context.openLevel(7)`, never a raw path.
extension AppNavigation on BuildContext {
  void goHome() => go(AppRoutes.homePath);

  /// Settings, Shop, Map and Credits are pushed from Home, so back returns to
  /// the previous screen and the stack is Home + page.
  void goLevels() => push(AppRoutes.levelsPath);

  void goShop({String? tab, String? product}) =>
      push(AppRoutes.shopFor(tab: tab, product: product));

  void goSettings() => push(AppRoutes.settingsPath);

  void goCredits() => push(AppRoutes.creditsPath);

  /// Level screens are pushed so they can pop back to where they came from.
  void openLevel(int level) => push(AppRoutes.gameFor(level));

  /// Goes back when there is something to pop, otherwise returns home.
  void backOrHome() {
    final router = GoRouter.of(this);
    if (router.canPop()) {
      router.pop();
    } else {
      goHome();
    }
  }
}
