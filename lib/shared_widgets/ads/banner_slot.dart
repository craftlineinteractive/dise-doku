import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

// MOCK - replace in the ads phase. The real ad layer will own these values:
// the banner height comes from the loaded AdMob banner, and "Remove ads"
// flips `bannerAdsEnabledProvider` to false.

/// Reserved height of the banner area, in logical pixels.
final Provider<double> bannerSlotHeightProvider = Provider<double>((ref) => 60);

/// True while banner ads are allowed. False after "Remove ads" is bought.
final Provider<bool> bannerAdsEnabledProvider = Provider<bool>((ref) => true);

/// Reserves the bottom banner area on every screen.
///
/// The slot keeps a fixed height so the content never jumps when a real banner
/// loads. When ads are disabled the slot collapses to 0 and the content uses
/// the space. Debug builds show a flat placeholder.
class BannerSlot extends ConsumerWidget {
  const BannerSlot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(bannerAdsEnabledProvider);
    final height = ref.watch(bannerSlotHeightProvider);

    if (!enabled) return const SizedBox(width: double.infinity, height: 0);

    return SizedBox(
      width: double.infinity,
      height: height,
      child: kDebugMode
          ? const _BannerPlaceholder()
          // Release: reserved empty space until the AdMob banner ships.
          // AD HOOK: replace this box with the platform banner view.
          : const SizedBox.expand(),
    );
  }
}

/// Debug-only stand-in: a flat light-grey block with a label.
class _BannerPlaceholder extends StatelessWidget {
  const _BannerPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('banner-slot-placeholder'),
      decoration: BoxDecoration(
        color: AppColors.navy.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        'Banner ad',
        style: AppTextStyles.caption.copyWith(
          color: AppColors.navy.withValues(alpha: 0.45),
        ),
      ),
    );
  }
}
