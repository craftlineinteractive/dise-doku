import 'dart:math' as math;

import 'package:disedoku/core/theme/line_color_palette.dart';
import 'package:disedoku/features/game/presentation/models/clue_visual.dart';
import 'package:disedoku/features/game/presentation/painters/line_colors.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrast(Color a, Color b) {
  final high = math.max(a.computeLuminance(), b.computeLuminance());
  final low = math.min(a.computeLuminance(), b.computeLuminance());
  return (high + 0.05) / (low + 0.05);
}

void main() {
  test('every line colour is readable on its own text colour', () {
    for (final tone in [...LineColorPalette.rows, ...LineColorPalette.columns]) {
      expect(
        _contrast(tone.strong, tone.onStrong),
        greaterThanOrEqualTo(4.5),
        reason: 'clue numbers must pass AA',
      );
    }
  });

  test('row and column colours never share a tone', () {
    for (var i = 0; i < 8; i++) {
      for (var j = 0; j < 8; j++) {
        expect(LineColors.row(i), isNot(LineColors.column(j)));
      }
    }
  });

  test('neighbouring rows and neighbouring columns differ', () {
    for (var i = 0; i < 8; i++) {
      expect(LineColors.row(i), isNot(LineColors.row(i + 1)));
      expect(LineColors.column(i), isNot(LineColors.column(i + 1)));
    }
  });

  test('a clue takes the colour of the line it describes', () {
    expect(LineColors.forClue(ClueSide.left, 3), LineColors.row(3));
    expect(LineColors.forClue(ClueSide.right, 3), LineColors.row(3));
    expect(LineColors.forClue(ClueSide.top, 2), LineColors.column(2));
    expect(LineColors.forClue(ClueSide.bottom, 2), LineColors.column(2));
  });

  test('soft tints are pale and strong tones are not', () {
    for (final tone in [...LineColorPalette.rows, ...LineColorPalette.columns]) {
      expect(tone.soft.computeLuminance(), greaterThan(0.6));
      expect(tone.soft.computeLuminance(), greaterThan(tone.strong.computeLuminance()));
    }
  });
}
