import 'dart:math' as math;

import '../../../../core/theme/app_radii.dart';

/// Every size used by the game art is a named ratio of one reference length
/// (the cell or die size). No painter or widget invents a pixel value.
abstract final class BoardMetrics {
  // ---- Grid ---------------------------------------------------------------
  /// Space between two cells, as a share of the cell size.
  static const double gapRatio = 0.16;

  /// Padding between the board panel edge and the first cell.
  static const double boardPaddingRatio = 0.24;

  /// Border width of the inset panel the board sits in. Matches `GamePanel`.
  static const double panelBorder = 3;

  /// Hard limit so a 3x3 board does not become gigantic on a tablet.
  static const double maxCellSize = 92;

  /// Smallest cell the layout will draw; below this a 7x7 board is too dense.
  static const double minCellSize = 26;

  // ---- Cell --------------------------------------------------------------
  static const double cellRadiusRatio = 0.26;
  static const double cellBorderRatio = 0.035;
  static const double cellInnerShadowRatio = 0.09;
  static const double cellGlowWidthRatio = 0.07;
  static const double cellGlowSpreadRatio = 0.09;

  // ---- Die ---------------------------------------------------------------
  static const double dieLipRatio = 0.085;
  static const double dieRadiusRatio = 0.24;
  static const double dieEdgeRatio = 0.02;
  static const double dieMarginRatio = 0.055;
  static const double pipRadiusRatio = 0.078;
  static const double pipEdgeRatio = 0.011;
  static const double pipShadowRatio = 0.012;
  static const double glossInsetRatio = 0.12;
  static const double glossHeightRatio = 0.2;
  static const double lockBadgeRatio = 0.34;
  static const double decoyMarkerRatio = 0.3;

  // ---- Clue tile ---------------------------------------------------------
  static const double clueLipRatio = 0.07;
  static const double clueRadiusRatio = 0.22;
  static const double clueTargetRatio = 0.44;
  static const double clueCurrentRatio = 0.3;
  static const double clueBadgeRatio = 0.36;
  static const double clueGlossInsetRatio = 0.14;
  static const double clueGlossHeightRatio = 0.28;
  static const double sparkleRingRatio = 0.34;
  static const double shimmerRatio = 0.5;

  // ---- Tray and drag -----------------------------------------------------
  static const double traySlotRatio = 1.18;
  static const double trayBadgeRatio = 0.34;
  static const double dragLiftRatio = 1.12;
  static const double dragTiltRadians = 0.07;
  static const double ghostScale = 1.35;

  // ---- Motion ------------------------------------------------------------
  static const double landSquashRatio = 0.2;
  static const double shakeRatio = 0.09;
  static const double poofRadiusRatio = 0.34;

  /// Radius for a board cell, capped by the kit's radius token.
  static double cellRadius(double cellSize) =>
      math.min(AppRadii.cell, cellSize * cellRadiusRatio);

  /// Radius for a die face at [size].
  static double dieRadius(double size) => size * dieRadiusRatio;

  /// Radius for a clue tile at [size].
  static double clueRadius(double size) => size * clueRadiusRatio;
}
