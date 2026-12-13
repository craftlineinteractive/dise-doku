import 'dart:math' as math;

import '../../../../core/theme/app_radii.dart';

/// Every size used by the game art is a named ratio of one reference length
/// (the cell or die size). No painter or widget invents a pixel value.
abstract final class BoardMetrics {
  // ---- Grid ---------------------------------------------------------------
  /// Space between two cells, as a share of the cell size.
  static const double gapRatio = 0.16;

  /// Padding between the board panel edge and the first cell.
  static const double boardPaddingRatio = 0.22;

  /// Extra width the board solver keeps for the panel. There is no border any
  /// more, so this is only a safety margin.
  static const double panelBorder = 0;

  /// Hard limit so a 3x3 board does not become gigantic on a tablet.
  static const double maxCellSize = 78;

  /// Shrinks the solved cell so the board does not fill the whole width.
  static const double cellScale = 0.88;

  /// Smallest cell the layout will draw; below this a 7x7 board is too dense.
  static const double minCellSize = 24;

  // ---- Cell --------------------------------------------------------------
  static const double cellRadiusRatio = 0.28;

  /// How much of the state colour a cell takes when highlighted.
  static const double cellTintRatio = 0.5;

  /// Small column-colour bar on the top edge of a cell.
  static const double cellBarWidthRatio = 0.46;
  static const double cellBarHeightRatio = 0.11;
  static const double cellBarTopRatio = 0.14;

  /// Space between a cell edge and the die that sits in it. Two of these make
  /// the die 82% of the cell, so the gap reads on a phone.
  static const double dieInsetRatio = 0.09;

  // ---- Die ---------------------------------------------------------------
  static const double dieRadiusRatio = 0.26;
  static const double dieMarginRatio = 0.06;
  static const double pipRadiusRatio = 0.082;
  static const double lockBadgeRatio = 0.36;
  static const double decoyMarkerRatio = 0.32;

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
