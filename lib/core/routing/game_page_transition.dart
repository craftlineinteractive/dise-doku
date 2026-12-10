import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_curves.dart';
import '../theme/app_durations.dart';

/// Standard game page transition: fade + slight scale + upward slide.
/// No Material page transition is ever used.
CustomTransitionPage<T> gamePage<T>({
  required Widget child,
  LocalKey? key,
  String? name,
}) {
  return CustomTransitionPage<T>(
    key: key ?? ValueKey<String>(name ?? child.runtimeType.toString()),
    name: name,
    child: child,
    transitionDuration: AppDurations.page,
    reverseTransitionDuration: AppDurations.base,
    transitionsBuilder: (context, animation, secondaryAnimation, page) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppCurves.settle,
        reverseCurve: AppCurves.smooth,
      );
      final scale = Tween<double>(begin: 0.96, end: 1).animate(
        CurvedAnimation(parent: animation, curve: AppCurves.pop),
      );
      final slide = Tween<Offset>(
        begin: const Offset(0, 0.06),
        end: Offset.zero,
      ).animate(curved);

      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: slide,
          child: ScaleTransition(scale: scale, child: page),
        ),
      );
    },
  );
}

/// Pop-style page transition for dialog-like full-screen pages.
CustomTransitionPage<T> gamePopPage<T>({
  required Widget child,
  LocalKey? key,
  String? name,
}) {
  return CustomTransitionPage<T>(
    key: key ?? ValueKey<String>('pop-${name ?? child.runtimeType}'),
    name: name,
    child: child,
    transitionDuration: AppDurations.dialog,
    reverseTransitionDuration: AppDurations.fast,
    transitionsBuilder: (context, animation, secondaryAnimation, page) {
      final curved = CurvedAnimation(parent: animation, curve: AppCurves.pop);
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1).animate(curved),
          child: page,
        ),
      );
    },
  );
}

/// Helper so every route in the app is built with [gamePage] by default.
///
/// Use [stateBuilder] for routes with path parameters: the child is built
/// inside the page, so `GoRouterState` is available.
GoRoute gameRoute({
  required String path,
  WidgetBuilder? builder,
  Widget Function(BuildContext context, GoRouterState state)? stateBuilder,
  String? name,
  List<RouteBase> routes = const [],
}) {
  assert(builder != null || stateBuilder != null);
  return GoRoute(
    path: path,
    name: name,
    routes: routes,
    pageBuilder: (context, state) => gamePage<void>(
      child: stateBuilder != null
          ? stateBuilder(context, state)
          : builder!(context),
      name: name ?? path,
    ),
  );
}
