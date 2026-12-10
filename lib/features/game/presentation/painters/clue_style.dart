import 'package:flutter/painting.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_game_colors.dart';
import '../models/clue_visual.dart';

/// Which corner badge a clue tile shows.
enum ClueBadge {
  /// Nothing: a pending number reads as normal.
  none,

  /// White badge with a green check: matched.
  check,

  /// White badge with a red cross: mismatch.
  cross,

  /// No number at all, a "?" instead.
  question,
}

/// The flat fill and badge for one [ClueState].
class ClueStyle {
  const ClueStyle({
    required this.fill,
    required this.badge,
    required this.textColor,
  });

  final Color fill;
  final ClueBadge badge;
  final Color textColor;

  bool get isHidden => badge == ClueBadge.question;
}

/// One style per state: pending is navy-grey (untouched, not wrong), matched
/// is green, mismatch is the only red tile, hidden is grey with a "?".
ClueStyle clueStyleFor(ClueState state) => switch (state) {
  ClueState.pending => const ClueStyle(
    fill: GameColors.cluePending,
    badge: ClueBadge.none,
    textColor: AppColors.textLight,
  ),
  ClueState.matched => const ClueStyle(
    fill: GameColors.clueMatched,
    badge: ClueBadge.check,
    textColor: AppColors.textLight,
  ),
  ClueState.mismatch => const ClueStyle(
    fill: GameColors.clueMismatch,
    badge: ClueBadge.cross,
    textColor: AppColors.textLight,
  ),
  ClueState.hidden => const ClueStyle(
    fill: GameColors.clueHidden,
    badge: ClueBadge.question,
    textColor: AppColors.textLight,
  ),
};

/// Cross-fades two styles for [AnimatedClueTile].
ClueStyle lerpClueStyle(ClueStyle a, ClueStyle b, double t) {
  if (t >= 1) return b;
  if (t <= 0) return a;
  return ClueStyle(
    fill: Color.lerp(a.fill, b.fill, t)!,
    badge: t < 0.5 ? a.badge : b.badge,
    textColor: Color.lerp(a.textColor, b.textColor, t)!,
  );
}
