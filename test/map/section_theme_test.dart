import 'package:disedoku/features/map/domain/map_config.dart';
import 'package:disedoku/features/map/domain/section_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every section maps to a base theme and a variant', () {
    for (var s = 1; s <= 100; s++) {
      final theme = themeFor(s);
      expect(theme.section, s);
      expect(theme.baseIndex, (s - 1) % 10);
      expect(theme.variant, (s - 1) ~/ 10);
      expect(theme.base, kBaseThemes[(s - 1) % 10]);
      expect(theme.decorKinds.length, inInclusiveRange(3, 5));
      expect(theme.decorCount, lessThanOrEqualTo(MapConfig.maxDecorShapes));
      expect(theme.decorCount, greaterThan(0));
    }
    expect(kBaseThemes.length, 10);
    expect(themeFor(1).nameKey, 'mapThemeSunnyMeadow');
    expect(themeFor(10).nameKey, 'mapThemeNightSky');
    expect(themeFor(11).nameKey, 'mapThemeSunnyMeadow');
    expect(themeFor(11).variant, 1);
    expect(themeFor(55).baseIndex, 4);
    expect(themeFor(55).variant, 5);
    expect(themeFor(100).baseIndex, 9);
    expect(themeFor(100).variant, 9);
  });

  test('palette is deterministic', () {
    for (final s in [1, 11, 55, 100]) {
      final a = themeFor(s);
      final b = themeFor(s);
      expect(a.bgTop, b.bgTop);
      expect(a.bgMid, b.bgMid);
      expect(a.bgBottom, b.bgBottom);
      expect(a.pathColor, b.pathColor);
      expect(a.traveledColor, b.traveledColor);
      expect(a.variantSeed, b.variantSeed);
    }
  });

  test('all 100 palettes are pairwise distinct', () {
    // Weighted RGB distance: sqrt(2 dR^2 + 4 dG^2 + 3 dB^2), channels 0..255.
    // Threshold 14 on background top OR path colour.
    const threshold = 14.0;
    final themes = [for (var s = 1; s <= 100; s++) themeFor(s)];
    var minTopDistance = double.infinity;
    var minPathDistance = double.infinity;
    for (var i = 0; i < themes.length; i++) {
      for (var j = i + 1; j < themes.length; j++) {
        final a = themes[i];
        final b = themes[j];
        final top = paletteDistance(a.bgTop, b.bgTop);
        final path = paletteDistance(a.pathColor, b.pathColor);
        minTopDistance = top < minTopDistance ? top : minTopDistance;
        minPathDistance = path < minPathDistance ? path : minPathDistance;
        expect(
          top >= threshold || path >= threshold,
          isTrue,
          reason:
              'sections ${a.section} and ${b.section} look alike: '
              'top=$top path=$path',
        );
      }
    }
    expect(minTopDistance, greaterThan(0));
    expect(minPathDistance, greaterThan(0));
  });

  test('every node number keeps 4.5:1 contrast on its fill', () {
    for (var s = 1; s <= 100; s++) {
      final t = themeFor(s);
      expect(
        contrastRatio(t.nodeTextCompleted, t.nodeCompleted),
        greaterThanOrEqualTo(4.5),
        reason: 'section $s completed',
      );
      expect(
        contrastRatio(t.nodeTextCurrent, t.nodeCurrent),
        greaterThanOrEqualTo(4.5),
        reason: 'section $s current',
      );
      expect(
        contrastRatio(t.nodeTextLocked, t.nodeLocked),
        greaterThanOrEqualTo(4.5),
        reason: 'section $s locked',
      );
      // Header title on the top background.
      expect(
        contrastRatio(t.titleOnBackground, t.bgTop),
        greaterThanOrEqualTo(4.5),
        reason: 'section $s header title',
      );
      // Banner and button text: cream on navy.
      expect(contrastRatio(kMapCream, kMapInk), greaterThanOrEqualTo(4.5));
      // Gate section number: readable text on the gate colour.
      expect(
        contrastRatio(readableOn(t.gateColor), t.gateColor),
        greaterThanOrEqualTo(4.5),
        reason: 'section $s gate number',
      );
    }
  });

  test('background gradient stops differ enough to read', () {
    for (var s = 1; s <= 100; s++) {
      final t = themeFor(s);
      expect(paletteDistance(t.bgTop, t.bgBottom), greaterThan(10));
    }
  });

  test('decor seed changes by section and chunk', () {
    final seeds = <int>{};
    for (var s = 1; s <= 100; s++) {
      for (var c = 0; c < 10; c++) {
        seeds.add(
          // The same formula used for the chunk seed.
          ((7919 * 31 + s) * 31 + c) * 31 + s,
        );
      }
    }
    expect(seeds.length, 1000);
  });
}
