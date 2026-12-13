import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Flat tokens for the game art: dice, board cells, clue tiles, tray.
///
/// Only the game-specific components use these; everything else keeps using
/// [AppColors].
abstract final class GameColors {
  // ---- Dice ---------------------------------------------------------------
  static const Color dieFace = Color(0xFFFFFBF0);
  static const Color diePip = Color(0xFF1A1A22);
  static const Color diePipRed = Color(0xFFD8342A);

  static const Color dieLockedFace = Color(0xFFDCD8CC);
  static const Color dieLockedPip = Color(0xFF6C6A62);

  static const Color dieDecoyFace = Color(0xFFFFE3B8);
  static const Color dieDecoyPip = Color(0xFF7A4A12);

  static const Color dieGhostFill = Color(0x4DFFFFFF);
  static const Color dieGhostPip = Color(0x99707A90);

  // ---- Screen -------------------------------------------------------------
  /// The game screen background: one flat colour, no gradient, no shapes.
  static const Color screenFlat = Color(0xFFE9EDF3);

  // ---- Board cells --------------------------------------------------------
  /// Light grey-blue cell, like the target: one flat fill for every cell.
  static const Color cellFlat = Color(0xFFC9D2DE);

  static const Color cellHighlightGreen = Color(0xFF3FCB84);
  static const Color cellHighlightRed = Color(0xFFF2705F);
  static const Color cellHintGold = Color(0xFFFFD969);


  // ---- Clue tiles ---------------------------------------------------------
  /// Navy used by the lock badge.
  static const Color cluePending = Color(0xFF5D6987);

  /// An unmatched number tile: red until the line is correct.
  static const Color clueUnmatched = AppColors.red;
  static const Color clueHidden = Color(0xFF9CA6B9);
  static const Color clueMatched = AppColors.green;
  static const Color clueMismatch = AppColors.red;

  static const Color badgeFace = Color(0xFFFFFFFF);
  static const Color badgeCheck = Color(0xFF1E9E5A);
  static const Color badgeCross = Color(0xFFB3291E);
  static const Color sparkle = Color(0xFFFFD969);

  // ---- Board backdrop, tray ----------------------------------------------
  static const Color boardPanel = Color(0xFFDCE3EC);
  static const Color trayPanel = Color(0xFFCBD3E1);
  static const Color traySlot = Color(0xFFDCE2EC);
}
