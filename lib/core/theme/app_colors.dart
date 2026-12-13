import 'dart:ui' show Color;

/// DiceDoku palette. Every colour used in the UI kit comes from here.
///
/// The look is flat: one solid colour per surface, a darker shade for the
/// pressed state and a single soft shadow for floating layers.
abstract final class AppColors {
  // ---- Base surfaces -------------------------------------------------------
  static const Color navy = Color(0xFF141B34);
  static const Color navyLight = Color(0xFF26324F);

  // ---- Sky / background ----------------------------------------------------
  static const Color skyTop = Color(0xFFCFF4F0);
  static const Color skyMid = Color(0xFFDCEBFF);
  static const Color skyBottom = Color(0xFFEAE0FF);

  // ---- Accents -------------------------------------------------------------
  static const Color green = Color(0xFF1E9E5A);
  static const Color greenLight = Color(0xFF3FCB84);

  static const Color red = Color(0xFFE04436);
  static const Color redLight = Color(0xFFF2705F);

  static const Color blue = Color(0xFF2F7BFF);
  static const Color blueLight = Color(0xFF5E9DFF);

  static const Color gold = Color(0xFFFFC83D);
  static const Color goldLight = Color(0xFFFFD969);

  // ---- Neutrals ------------------------------------------------------------
  static const Color cream = Color(0xFFFFFCF3);
  static const Color cellGrey = Color(0xFFD5DAE3);
  static const Color panelGrey = Color(0xFFE7EBF2);
  static const Color textDark = Color(0xFF141B34);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color disabled = Color(0xFFB7BFCC);

  // ---- Flat helpers --------------------------------------------------------
  static const Color white = Color(0xFFFFFFFF);
  static const Color transparent = Color(0x00000000);

  /// Drawn over a fill while a control is pressed. No gradients.
  static const Color pressShade = Color(0x2E000000);

  /// The one soft shadow: dialogs, bottom sheets and the dragged die.
  static const Color shadowSoft = Color(0x1F141B34);

  /// A firmer shadow: dice and the sunken board cells.
  static const Color shadowHard = Color(0x40141B34);

  /// Plain dim colour behind dialogs and sheets. No blur.
  static const Color barrier = Color(0x99141B34);
}
