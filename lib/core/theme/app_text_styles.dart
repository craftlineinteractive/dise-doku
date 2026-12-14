import 'package:flutter/painting.dart';

import '../constants/app_assets.dart';
import 'app_colors.dart';

/// Typography tokens.
///
/// Lilita One carries every "game" voice: titles, big numbers, button labels.
/// Fredoka (bundled 400/500/600/700) carries body copy and small labels.
/// Sizes are chosen so a 1.3x system text scale still fits the kit's layouts.
///
/// Both bundled fonts cover Latin only. [fontFamilyFallback] lists the system
/// families that carry the other scripts, so Arabic, Hindi, Chinese or
/// Japanese text never draws boxes.
abstract final class AppTextStyles {
  static final String _display = AppAssets.fonts.lilitaOne;
  static final String _body = AppAssets.fonts.fredoka;

  /// System fonts used when the bundled family has no glyph for a character.
  static const List<String> _fallback = <String>[
    'Noto Sans',
    'Noto Sans Devanagari',
    'Noto Sans Arabic',
    'Noto Sans CJK SC',
    'Noto Sans CJK JP',
    'Roboto',
    'Droid Sans',
  ];

  static TextStyle _style(
    String family,
    double size, {
    double height = 1.2,
    FontWeight? fontWeight,
    Color? color,
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: family,
    fontFamilyFallback: _fallback,
    fontSize: size,
    height: height,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
  );

  static final TextStyle titleGiant = _style(
    _display,
    40,
    height: 1.1,
    color: AppColors.textLight,
    letterSpacing: 0.5,
  );

  static final TextStyle titleLarge = _style(
    _display,
    28,
    height: 1.15,
    color: AppColors.textLight,
    letterSpacing: 0.4,
  );

  static final TextStyle title = _style(
    _display,
    22,
    color: AppColors.textDark,
    letterSpacing: 0.3,
  );

  static final TextStyle sectionTitle = _style(
    _display,
    18,
    color: AppColors.textDark,
    letterSpacing: 0.6,
  );

  static final TextStyle buttonLarge = _style(
    _display,
    22,
    height: 1.1,
    color: AppColors.textLight,
    letterSpacing: 0.6,
  );

  static final TextStyle buttonMedium = _style(
    _display,
    19,
    height: 1.1,
    color: AppColors.textLight,
    letterSpacing: 0.5,
  );

  static final TextStyle buttonSmall = _style(
    _display,
    16,
    height: 1.1,
    color: AppColors.textLight,
    letterSpacing: 0.4,
  );

  static final TextStyle number = _style(
    _display,
    30,
    height: 1.0,
    color: AppColors.textLight,
    letterSpacing: 0.5,
  );

  static final TextStyle numberSmall = _style(
    _display,
    18,
    height: 1.0,
    color: AppColors.textLight,
    letterSpacing: 0.3,
  );

  static final TextStyle body = _style(
    _body,
    16,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: AppColors.textDark,
  );

  static final TextStyle bodySmall = _style(
    _body,
    14,
    height: 1.35,
    fontWeight: FontWeight.w500,
    color: AppColors.textDark,
  );

  static final TextStyle caption = _style(
    _body,
    12,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
  );

  static final TextStyle pillLabel = _style(
    _body,
    13,
    height: 1.1,
    fontWeight: FontWeight.w700,
    color: AppColors.textLight,
    letterSpacing: 0.2,
  );
}
