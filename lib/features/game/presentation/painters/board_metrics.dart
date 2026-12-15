import 'dart:math' as math;

import '../../../../core/theme/app_radii.dart';

/// Every size used by the game art is a named ratio of one reference length
/// (the cell or die size). No painter or widget invents a pixel value.
abstract final class BoardMetrics {
  // ---- Grid ---------------------------------------------------------------
  /// Space between two cells, as a share of the cell size.
  static const double gapRatio = 0.12;

  /// Safety margin between the board and the screen edge.
  static const double boardEdgeInset = 4;

  /// Hard limit so a 1x3 board does not become gigantic on a tablet.
  static const double maxCellSize = 64;

  /// Smallest cell the layout will draw; below this a 5x5 board is too dense.
  static const double minCellSize = 36;

  // ---- Cell --------------------------------------------------------------
  static const double cellRadiusRatio = 0.22;

  /// How much of the state colour a cell takes when highlighted.
  static const double cellTintRatio = 0.5;

  // ---- Recessed well ------------------------------------------------------
  /// Thickness of the top and left inner shadow, as a share of the cell.
  static const double wellShadowRatio = 0.07;

  /// Thickness of the bottom and right inner highlight.
  static const double wellHighlightRatio = 0.025;

  /// Even ring of well floor left around a die that rests in a cell.
  static const double dieRimRatio = 0.035;

  /// Die size inside a cell: the cell minus the rim on both sides.
  static double dieInCell(double cellSize) =>
      cellSize * (1 - dieRimRatio * 2);

  // ---- Die ---------------------------------------------------------------
  /// Same share as [cellRadiusRatio]: the die and its cell share one radius.
  static const double dieRadiusRatio = cellRadiusRatio;
  static const double dieMarginRatio = 0.06;
  /// Pip radius: a pip is about 19% of the die across, so it stays bold
  /// enough to read on a 36 dp cell.
  static const double pipRadiusRatio = 0.095;
  static const double lockBadgeRatio = 0.36;
  static const double decoyMarkerRatio = 0.32;
  static const double hintBadgeRatio = 0.34;

  // ---- Clue tile ---------------------------------------------------------
  static const double clueRadiusRatio = 0.24;
  static const double clueTargetRatio = 0.44;
  static const double clueCurrentRatio = 0.3;
  static const double clueBadgeRatio = 0.36;
  static const double sparkleRatio = 0.34;

  // ---- Tray and drag -----------------------------------------------------
  static const double traySlotRatio = 1.18;
  static const double trayBadgeRatio = 0.34;
  static const double dragLiftRatio = 1.12;
  static const double dragTiltRadians = 0.07;

  /// Scale of a die the player picked up on the board or in the tray.
  static const double liftedScale = 1.14;
  static const double ghostScale = 1.35;

  /// Lift the floating die by this share of its size above the finger.
  static const double fingerLiftRatio = 0.5;

  // ---- Motion ------------------------------------------------------------
  static const double landSquashRatio = 0.2;
  static const double shakeRatio = 0.09;
  static const double poofRadiusRatio = 0.34;

  /// Radius for a board cell, capped by the kit's radius token.
  static double cellRadius(double cellSize) =>
      math.min(AppRadii.cell, cellSize * cellRadiusRatio);

  /// Radius for a die face at [size], capped by the same token as a cell.
  static double dieRadius(double size) =>
      math.min(AppRadii.cell, size * dieRadiusRatio);

  /// Radius for a clue tile at [size].
  static double clueRadius(double size) => size * clueRadiusRatio;
}
