import 'package:flutter_riverpod/flutter_riverpod.dart';

// MOCK - replace in the ads phase. The real ad layer will own these values:
// the banner height comes from the loaded AdMob banner, and "Remove ads"
// flips `bannerAdsEnabledProvider` to false.

/// Reserved height of the banner area, in logical pixels.
final Provider<double> bannerSlotHeightProvider = Provider<double>((ref) => 60);

/// True while banner ads are allowed. False after "Remove ads" is bought.
final Provider<bool> bannerAdsEnabledProvider = Provider<bool>((ref) => true);
