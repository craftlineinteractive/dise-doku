import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Tokens for the game art: dice, board cells, clue tiles, tray.
///
/// Only the game-specific components use these. Everything else keeps using
/// [AppColors] and [AppGradients].
abstract final class GameColors {
  // ---- Dice ---------------------------------------------------------------
  static const Color dieFaceTop = Color(0xFFFFFDF6);
  static const Color dieFaceBottom = Color(0xFFF0E6CE);
  static const Color dieEdge = Color(0xFFD6C7A6);
  static const Color dieLip = Color(0xFFD3C09A);
  static const Color dieShadow = Color(0x33241A05);
  static const Color dieLiftShadow = Color(0x55241A05);
  static const Color pip = Color(0xFF1A1A22);
  static const Color pipRed = Color(0xFFD8342A);
  static const Color pipHighlight = Color(0x40FFFFFF);

  static const Color dieLockedTop = Color(0xFFEDEAE1);
  static const Color dieLockedBottom = Color(0xFFD5D0C2);
  static const Color dieLockedLip = Color(0xFFBDB7A6);
  static const Color dieLockedPip = Color(0xFF6C6A62);

  static const Color dieDecoyTop = Color(0xFFFFEED4);
  static const Color dieDecoyBottom = Color(0xFFF2D2A4);
  static const Color dieDecoyLip = Color(0xFFD6AE77);
  static const Color dieDecoyEdge = Color(0xFFC99B62);

  static const Color dieGhostFill = Color(0x33FFFFFF);
  static const Color dieGhostLine = Color(0x70707A90);
  static const Color dieGhostPip = Color(0x4D707A90);

  // ---- Board cells --------------------------------------------------------
  static const Color cellTop = Color(0xFFC6CDD9);
  static const Color cellBottom = Color(0xFFDCE2EB);
  static const Color cellInnerShadow = Color(0x57141B34);
  static const Color cellBottomLight = Color(0x8CFFFFFF);
  static const Color cellHoverTint = Color(0x1FFFFFFF);

  static const Color highlightGreen = Color(0xFF4FD08A);
  static const Color highlightRed = Color(0xFFF2705F);
  static const Color hintGold = Color(0xFFFFCE4D);

  // ---- Clue tiles ---------------------------------------------------------
  static const Color cluePendingTop = Color(0xFF5D6987);
  static const Color cluePendingBottom = Color(0xFF3B4660);
  static const Color cluePendingLip = Color(0xFF283149);

  static const Color clueHiddenTop = Color(0xFF9CA6B9);
  static const Color clueHiddenBottom = Color(0xFF7A859B);
  static const Color clueHiddenLip = Color(0xFF5E687D);

  static const Color badgeFace = Color(0xFFFFFFFF);
  static const Color badgeCheck = Color(0xFF1E9E5A);
  static const Color badgeCross = Color(0xFFB3291E);
  static const Color sparkleRing = Color(0xFFFFF0BF);

  // ---- Board backdrop, tray ----------------------------------------------
  static const Color boardGrey = Color(0xFFE2E7EF);
  static const Color boardGreyEdge = Color(0xFFC6CDD9);
  static const Color traySlot = Color(0xFFC6CDD9);
  static const Color trayGlow = Color(0xFFFFE07A);
  static const Color backdropTint = Color(0x0F141B34);
}

/// Gradients for the game art, built only from [GameColors] / [AppColors].
abstract final class GameGradients {
  static const LinearGradient dieFace = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [GameColors.dieFaceTop, GameColors.dieFaceBottom],
  );

  static const LinearGradient dieLocked = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [GameColors.dieLockedTop, GameColors.dieLockedBottom],
  );

  static const LinearGradient dieDecoy = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [GameColors.dieDecoyTop, GameColors.dieDecoyBottom],
  );

  static const LinearGradient cell = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [GameColors.cellTop, GameColors.cellBottom],
  );

  /// Dark top-left edge that reads as an inner shadow.
  static const LinearGradient cellInner = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      GameColors.cellInnerShadow,
      Color(0x14141B34),
      AppColors.transparent,
    ],
    stops: [0.0, 0.35, 0.75],
  );

  static const LinearGradient cluePending = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [GameColors.cluePendingTop, GameColors.cluePendingBottom],
  );

  static const LinearGradient clueHidden = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [GameColors.clueHiddenTop, GameColors.clueHiddenBottom],
  );

  static const LinearGradient clueMatched = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.greenLight, AppColors.green],
  );

  static const LinearGradient clueMismatch = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.redLight, AppColors.red],
  );

  static const LinearGradient sparkle = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [GameColors.sparkleRing, AppColors.transparent],
  );
}
