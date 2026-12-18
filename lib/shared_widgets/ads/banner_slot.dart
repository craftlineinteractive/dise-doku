import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ads/ads_gate.dart';
import '../../core/ads/ads_mode.dart';
import '../../core/ads/ads_providers.dart';

/// True while the banner host shows something: the fake-mode placeholder, or
/// a real banner when [AdsGate.adsAllowed] is true. Overridable in tests.
final Provider<bool> bannerAdsEnabledProvider = Provider<bool>((ref) {
  final mode = ref.watch(adsModeProvider);
  if (mode == AdsMode.fake) {
    return !ref.watch(adsRemovedProvider);
  }
  return ref.watch(adsGateProvider).adsAllowed;
});

/// Reserved height of the banner area, in logical pixels, computed once at
/// startup from the adaptive AdSize. Zero when the banner is not allowed.
final Provider<double> bannerSlotHeightProvider = Provider<double>((ref) {
  if (!ref.watch(bannerAdsEnabledProvider)) return 0;
  final mode = ref.watch(adsModeProvider);
  if (mode == AdsMode.fake) return 60;
  final size = ref.watch(adsRuntimeProvider.select((state) => state.bannerSize));
  // 60 px is the old reserved height until the one startup calculation ends.
  return (size?.height ?? 60).toDouble();
});
