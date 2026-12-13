import 'package:flutter/painting.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_game_colors.dart';
import '../../../../core/theme/line_color_palette.dart';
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
    this.dot,
  });

  final Color fill;
  final ClueBadge badge;
  final Color textColor;

  /// Line colour, shown as a small dot on a hidden tile.
  final Color? dot;

  bool get isHidden => badge == ClueBadge.question;
}

/// One style per state: the tile always wears the colour of its own line, so
/// the player can follow a line. Status rides on the badge only: a check for
/// a matched line, a cross for a line past its target. Hidden stays grey, with
/// a dot of its line colour.
ClueStyle clueStyleFor(ClueState state, LineColorTone tone) => switch (state) {
  ClueState.pending => ClueStyle(
    fill: tone.strong,
    badge: ClueBadge.none,
    textColor: tone.onStrong,
  ),
  ClueState.matched => ClueStyle(
    fill: tone.strong,
    badge: ClueBadge.check,
    textColor: tone.onStrong,
  ),
  ClueState.mismatch => ClueStyle(
    fill: tone.strong,
    badge: ClueBadge.cross,
    textColor: tone.onStrong,
  ),
  ClueState.hidden => ClueStyle(
    fill: GameColors.clueHidden,
    badge: ClueBadge.question,
    textColor: AppColors.textLight,
    dot: tone.strong,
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
    dot: t < 0.5 ? a.dot : b.dot,
  );
}
