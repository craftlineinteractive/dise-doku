import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ads/ads_providers.dart';
import '../purchases/purchase_providers.dart';
import 'app_routes.dart';
import 'back_policy.dart';

/// Wraps a page in one [PopScope] that follows [BackPolicy].
///
/// `canPop` is false only where the table says so: Home, Splash, Game, Level
/// Completed, non-dismissible overlays, and a page with an empty stack (direct
/// cold start / deep link) so back goes Home instead of exiting the app.
class BackScope extends ConsumerWidget {
  const BackScope({
    super.key,
    required this.routeKey,
    required this.child,
    this.onAction,
    this.blocked = false,
  });

  final String routeKey;
  final Widget child;

  /// Runs for actions that are handled in the page (Home exit, Game leave,
  /// Level Completed Home).
  final VoidCallback? onAction;

  /// Page-level block (for example a forced tutorial or finish animation).
  final bool blocked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (BackPolicy.actionFor(routeKey) == BackAction.pop) {
      // Dev routes keep normal pop; an empty stack still does nothing.
      return child;
    }

    final router = GoRouter.of(context);
    final adLoading = ref.watch(adLoadingProvider);
    ref.watch(purchaseServiceProvider);

    bool isBlocked() {
      final ad = ref.read(adLoadingProvider).visible;
      final service = ref.read(purchaseServiceProvider);
      return blocked || ad || service.buying || service.restoring;
    }

    return ListenableBuilder(
      listenable: Listenable.merge([router.routerDelegate, adLoading]),
      builder: (context, _) {
        final action = BackPolicy.actionFor(routeKey);
        final runtimeBlocked = isBlocked();
        final canPop = !runtimeBlocked && router.canPop();

        void handle(bool didPop, Object? _) {
          if (didPop) return;
          if (isBlocked()) return;
          switch (action) {
            case BackAction.ignore:
              return;
            case BackAction.popOrHome:
              final current = GoRouter.of(context);
              if (current.canPop()) {
                current.pop();
              } else {
                current.go(AppRoutes.homePath);
              }
            case BackAction.pop:
              final current = GoRouter.of(context);
              if (current.canPop()) current.pop();
            case BackAction.exitOnSecondPress:
            case BackAction.leaveGame:
            case BackAction.completeToHome:
              onAction?.call();
          }
        }

        switch (action) {
          case BackAction.popOrHome:
            return PopScope<Object?>(
              canPop: canPop,
              onPopInvokedWithResult: handle,
              child: child,
            );
          case BackAction.ignore:
          case BackAction.exitOnSecondPress:
          case BackAction.leaveGame:
          case BackAction.completeToHome:
          case BackAction.pop:
            return PopScope<Object?>(
              canPop: false,
              onPopInvokedWithResult: handle,
              child: child,
            );
        }
      },
    );
  }
}
