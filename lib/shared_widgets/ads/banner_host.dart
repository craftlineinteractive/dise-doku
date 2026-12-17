import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ads/ads_mode.dart';
import '../../core/ads/ads_providers.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'adaptive_banner_view.dart';
import 'banner_slot.dart';

/// The one banner area of the app.
///
/// It lives above the navigator, in the `MaterialApp.router` builder, so it is
/// created once and keeps its state while routes change. A dialog, a sheet or
/// a toast draws inside the navigator and never covers it.
///
/// [router] is only used to hide the host on the splash screen.
class BannerHost extends ConsumerWidget {
  const BannerHost({super.key, this.router});

  final GoRouter? router;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = this.router;
    if (router == null) return _content(context, ref, hidden: false);
    return ListenableBuilder(
      listenable: router.routerDelegate,
      builder: (context, _) {
        final path = router.routerDelegate.currentConfiguration.uri.path;
        return _content(context, ref, hidden: path == AppRoutes.splashPath);
      },
    );
  }

  Widget _content(
    BuildContext context,
    WidgetRef ref, {
    required bool hidden,
  }) {
    final enabled = ref.watch(bannerAdsEnabledProvider);
    final height = ref.watch(bannerSlotHeightProvider);
    final mode = ref.watch(adsModeProvider);

    if (!enabled || hidden || height <= 0) {
      return const SizedBox(width: double.infinity, height: 0);
    }

    // Edge to edge and flush with the bottom; only the system bottom inset
    // stays clear, so the ad never sits under a gesture bar.
    return SafeArea(
      top: false,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: ColoredBox(
          color: AppColors.white,
          // Fake mode keeps the old debug placeholder. Test and live modes
          // create the one real banner here, inside this persistent host.
          child: mode == AdsMode.fake
              ? const _BannerPlaceholder()
              : const AdaptiveBannerView(),
        ),
      ),
    );
  }
}

/// Debug-only stand-in: a plain light box with a label.
class _BannerPlaceholder extends StatelessWidget {
  const _BannerPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const ValueKey('banner-slot-placeholder'),
      child: Text(
        'Banner ad',
        style: AppTextStyles.caption.copyWith(
          color: AppColors.navy.withValues(alpha: 0.45),
        ),
      ),
    );
  }
}
