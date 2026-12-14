import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Flat tokens for the game art: dice, board cells, clue tiles, tray.
///
/// Only the game-specific components use these; everything else keeps using
/// [AppColors].
abstract final class GameColors {
  // ---- Dice ---------------------------------------------------------------
  /// Warm white face, the same for a normal die and a locked one.
  static const Color dieFace = Color(0xFFFFFDF4);
  static const Color diePip = Color(0xFF161D33);
  static const Color diePipRed = Color(0xFFD8342A);

  static const Color dieDecoyFace = Color(0xFFFFE3B8);
  static const Color dieDecoyPip = Color(0xFF7A4A12);

  static const Color dieGhostFill = Color(0x4DFFFFFF);
  static const Color dieGhostPip = Color(0x99707A90);

  /// The beige side of a die, seen below the face. Thicker when lifted.
  static const Color dieLip = Color(0xFFE7DCC3);
  static const Color dieDecoyLip = Color(0xFFE5C48A);
  static const Color dieGhostLip = Color(0x33FFFFFF);

  // ---- HUD ----------------------------------------------------------------
  /// Dark navy of the moves chip.
  static const Color hudChip = Color(0xFF161D33);

  // ---- Screen -------------------------------------------------------------
  /// The game screen background: one flat colour, no gradient, no shapes.
  static const Color screenFlat = Color(0xFFE9EDF3);

  // ---- Board cells --------------------------------------------------------
  /// Light grey-blue cell, like the target: one flat fill for every cell.
  static const Color cellFlat = Color(0xFFC9D2DE);

  static const Color cellHighlightGreen = Color(0xFF3FCB84);
  static const Color cellHighlightRed = Color(0xFFF2705F);
  static const Color cellHintGold = Color(0xFFFFD969);

  /// The recessed well: a navy-grey inner shadow at the top-left and a white
  /// inner highlight at the bottom-right. Both fade away from the rim.
  static const Color wellShadow = Color(0xFF5A6579);
  static const Color wellHighlight = Color(0xFFFFFFFF);

  /// The soft ground shadow under a lifted die.
  static const Color dieGroundShadow = Color(0xFF2C3548);


  // ---- Clue tiles ---------------------------------------------------------
  /// Every clue that is not matched is red: untouched, under or over target.
  static const Color cluePending = Color(0xFFE0463A);

  static const Color clueUnmatched = cluePending;
  static const Color clueHidden = Color(0xFF9CA6B9);
  static const Color clueMatched = Color(0xFF1F9D5B);
  static const Color clueMismatch = cluePending;

  static const Color badgeFace = Color(0xFFFFFFFF);
  static const Color badgeCheck = Color(0xFF1E9E5A);
  static const Color badgeCross = Color(0xFFB3291E);
  static const Color sparkle = Color(0xFFFFD969);

  // ---- Board backdrop, tray ----------------------------------------------
  static const Color boardPanel = Color(0xFFDCE3EC);

  /// A valid drop target: a light tint of the well floor.
  static const Color wellDropTint = Color(0xFFEDF2F8);

  /// An invalid drop target: a red tint of the well floor.
  static const Color wellInvalidTint = Color(0xFFF3D6D2);
  static const Color trayPanel = Color(0xFFCBD3E1);
  static const Color traySlot = Color(0xFFDCE2EC);
}
