import 'dart:math' as math;
import 'dart:ui' show Color;

import 'map_config.dart';

/// Flat decoration kinds drawn in code.
enum DecorKind {
  tree,
  flower,
  hill,
  cloud,
  wave,
  palm,
  shell,
  boat,
  pine,
  mushroom,
  log,
  snowCap,
  snowman,
  flake,
  cactus,
  dune,
  sun,
  blossomTree,
  petal,
  lantern,
  rainbowArc,
  star,
  crystal,
  rock,
  glowDot,
  leafTree,
  pumpkin,
  leaf,
  moon,
  stalactite,
}

enum GateStyle { wooden, rope, log, ice, stone, torii, white, crystal, autumn, night }

/// One of the 10 base looks of the map.
class BaseTheme {
  const BaseTheme({
    required this.key,
    required this.nameKey,
    required this.bgTop,
    required this.bgMid,
    required this.bgBottom,
    required this.path,
    required this.traveled,
    required this.nodeCompleted,
    required this.nodeCurrent,
    required this.nodeLocked,
    required this.gate,
    required this.gateAccent,
    required this.decor,
    required this.gateStyle,
    required this.decorBaseCount,
  });

  final String key;
  final String nameKey;
  final Color bgTop;
  final Color bgMid;
  final Color bgBottom;
  final Color path;
  final Color traveled;
  final Color nodeCompleted;
  final Color nodeCurrent;
  final Color nodeLocked;
  final Color gate;
  final Color gateAccent;
  final List<DecorKind> decor;
  final GateStyle gateStyle;
  final int decorBaseCount;
}

const List<BaseTheme> kBaseThemes = [
  BaseTheme(
    key: 'sunnyMeadow',
    nameKey: 'mapThemeSunnyMeadow',
    bgTop: Color(0xFFBFE9FF),
    bgMid: Color(0xFFD9F5D0),
    bgBottom: Color(0xFFA8DE8C),
    path: Color(0xFF728457),
    traveled: Color(0xFF3F8F36),
    nodeCompleted: Color(0xFF16804A),
    nodeCurrent: Color(0xFFFFC83D),
    nodeLocked: Color(0xFFC9D0DC),
    gate: Color(0xFFB57A45),
    gateAccent: Color(0xFFE0A45C),
    decor: [DecorKind.tree, DecorKind.flower, DecorKind.hill, DecorKind.cloud],
    gateStyle: GateStyle.wooden,
    decorBaseCount: 12,
  ),
  BaseTheme(
    key: 'sandyShore',
    nameKey: 'mapThemeSandyShore',
    bgTop: Color(0xFF9FE3FF),
    bgMid: Color(0xFFCFF5FF),
    bgBottom: Color(0xFFFFE7B0),
    path: Color(0xFF9C8255),
    traveled: Color(0xFFD99A2B),
    nodeCompleted: Color(0xFF16804A),
    nodeCurrent: Color(0xFFFFC83D),
    nodeLocked: Color(0xFFC9D0DC),
    gate: Color(0xFFB9854A),
    gateAccent: Color(0xFFFFE0A3),
    decor: [DecorKind.wave, DecorKind.palm, DecorKind.shell, DecorKind.boat],
    gateStyle: GateStyle.rope,
    decorBaseCount: 11,
  ),
  BaseTheme(
    key: 'pineForest',
    nameKey: 'mapThemePineForest',
    bgTop: Color(0xFFBFE8DA),
    bgMid: Color(0xFF7FC8A9),
    bgBottom: Color(0xFF2E6B5A),
    path: Color(0xFF66764E),
    traveled: Color(0xFF2F7D4B),
    nodeCompleted: Color(0xFF0F7A43),
    nodeCurrent: Color(0xFFFFC83D),
    nodeLocked: Color(0xFFC4CEDA),
    gate: Color(0xFF8A5A35),
    gateAccent: Color(0xFF5C7A3D),
    decor: [
      DecorKind.pine,
      DecorKind.mushroom,
      DecorKind.log,
      DecorKind.hill,
      DecorKind.flower,
    ],
    gateStyle: GateStyle.log,
    decorBaseCount: 13,
  ),
  BaseTheme(
    key: 'snowyPeaks',
    nameKey: 'mapThemeSnowyPeaks',
    bgTop: Color(0xFFD4EEFF),
    bgMid: Color(0xFFF2FBFF),
    bgBottom: Color(0xFFC4D9EE),
    path: Color(0xFF879EB8),
    traveled: Color(0xFF3E78BB),
    nodeCompleted: Color(0xFF16804A),
    nodeCurrent: Color(0xFFFFC83D),
    nodeLocked: Color(0xFFC9D0DC),
    gate: Color(0xFF8FB4D6),
    gateAccent: Color(0xFFFFFFFF),
    decor: [
      DecorKind.snowCap,
      DecorKind.snowman,
      DecorKind.flake,
      DecorKind.cloud,
    ],
    gateStyle: GateStyle.ice,
    decorBaseCount: 11,
  ),
  BaseTheme(
    key: 'desertDunes',
    nameKey: 'mapThemeDesertDunes',
    bgTop: Color(0xFFFFE0A3),
    bgMid: Color(0xFFFFD08A),
    bgBottom: Color(0xFFF2A65A),
    path: Color(0xFFBC8F4D),
    traveled: Color(0xFFCC7722),
    nodeCompleted: Color(0xFF16804A),
    nodeCurrent: Color(0xFFFFC83D),
    nodeLocked: Color(0xFFC9D0DC),
    gate: Color(0xFFB98A55),
    gateAccent: Color(0xFFFFE2A8),
    decor: [DecorKind.cactus, DecorKind.dune, DecorKind.sun, DecorKind.rock],
    gateStyle: GateStyle.stone,
    decorBaseCount: 10,
  ),
  BaseTheme(
    key: 'cherryGarden',
    nameKey: 'mapThemeCherryGarden',
    bgTop: Color(0xFFFFD9E8),
    bgMid: Color(0xFFFFE9F2),
    bgBottom: Color(0xFFF5AECB),
    path: Color(0xFFAE7688),
    traveled: Color(0xFFD94F84),
    nodeCompleted: Color(0xFF16804A),
    nodeCurrent: Color(0xFFFFC83D),
    nodeLocked: Color(0xFFC9D0DC),
    gate: Color(0xFFD9534F),
    gateAccent: Color(0xFFFFD0DE),
    decor: [
      DecorKind.blossomTree,
      DecorKind.petal,
      DecorKind.lantern,
      DecorKind.hill,
    ],
    gateStyle: GateStyle.torii,
    decorBaseCount: 12,
  ),
  BaseTheme(
    key: 'cloudKingdom',
    nameKey: 'mapThemeCloudKingdom',
    bgTop: Color(0xFFB4D0FF),
    bgMid: Color(0xFFDCE9FF),
    bgBottom: Color(0xFFF0ECFF),
    path: Color(0xFF7F8ABF),
    traveled: Color(0xFF5370D8),
    nodeCompleted: Color(0xFF16804A),
    nodeCurrent: Color(0xFFFFC83D),
    nodeLocked: Color(0xFFC9D0DC),
    gate: Color(0xFFE6ECFF),
    gateAccent: Color(0xFF9BB5F2),
    decor: [
      DecorKind.cloud,
      DecorKind.rainbowArc,
      DecorKind.star,
      DecorKind.hill,
    ],
    gateStyle: GateStyle.white,
    decorBaseCount: 11,
  ),
  BaseTheme(
    key: 'crystalCaves',
    nameKey: 'mapThemeCrystalCaves',
    bgTop: Color(0xFF2B2350),
    bgMid: Color(0xFF3D2E6B),
    bgBottom: Color(0xFF1A1738),
    path: Color(0xFF7566B5),
    traveled: Color(0xFF49D6C8),
    nodeCompleted: Color(0xFF1B8F58),
    nodeCurrent: Color(0xFFFFC83D),
    nodeLocked: Color(0xFF7A83A3),
    gate: Color(0xFF6B58B8),
    gateAccent: Color(0xFF9BE8E0),
    decor: [
      DecorKind.crystal,
      DecorKind.rock,
      DecorKind.glowDot,
      DecorKind.stalactite,
    ],
    gateStyle: GateStyle.crystal,
    decorBaseCount: 12,
  ),
  BaseTheme(
    key: 'autumnHills',
    nameKey: 'mapThemeAutumnHills',
    bgTop: Color(0xFFFFE0B8),
    bgMid: Color(0xFFF7C08A),
    bgBottom: Color(0xFFD98A5A),
    path: Color(0xFF9C6540),
    traveled: Color(0xFFCC5626),
    nodeCompleted: Color(0xFF16804A),
    nodeCurrent: Color(0xFFFFC83D),
    nodeLocked: Color(0xFFC9D0DC),
    gate: Color(0xFFA9603A),
    gateAccent: Color(0xFFF5A15C),
    decor: [
      DecorKind.leafTree,
      DecorKind.pumpkin,
      DecorKind.leaf,
      DecorKind.hill,
    ],
    gateStyle: GateStyle.autumn,
    decorBaseCount: 12,
  ),
  BaseTheme(
    key: 'nightSky',
    nameKey: 'mapThemeNightSky',
    bgTop: Color(0xFF141B3A),
    bgMid: Color(0xFF1E2A5C),
    bgBottom: Color(0xFF2B1F52),
    path: Color(0xFF47518A),
    traveled: Color(0xFF7C8CFF),
    nodeCompleted: Color(0xFF1B8F58),
    nodeCurrent: Color(0xFFFFC83D),
    nodeLocked: Color(0xFF8A93B2),
    gate: Color(0xFF4B5FA8),
    gateAccent: Color(0xFFFFD969),
    decor: [
      DecorKind.moon,
      DecorKind.star,
      DecorKind.hill,
      DecorKind.glowDot,
    ],
    gateStyle: GateStyle.night,
    decorBaseCount: 11,
  ),
];

/// The resolved palette and decoration set of one section.
class SectionTheme {
  const SectionTheme({
    required this.section,
    required this.baseIndex,
    required this.variant,
    required this.base,
    required this.bgTop,
    required this.bgMid,
    required this.bgBottom,
    required this.pathColor,
    required this.traveledColor,
    required this.nodeCompleted,
    required this.nodeCurrent,
    required this.nodeLocked,
    required this.nodeTextCompleted,
    required this.nodeTextCurrent,
    required this.nodeTextLocked,
    required this.titleOnBackground,
    required this.gateColor,
    required this.gateAccent,
    required this.hillColor,
    required this.decorColor,
    required this.decorAltColor,
    required this.decorKinds,
    required this.gateStyle,
    required this.decorCount,
    required this.variantSeed,
  });

  final int section;
  final int baseIndex;
  final int variant;
  final BaseTheme base;
  final Color bgTop;
  final Color bgMid;
  final Color bgBottom;
  final Color pathColor;
  final Color traveledColor;
  final Color nodeCompleted;
  final Color nodeCurrent;
  final Color nodeLocked;
  final Color nodeTextCompleted;
  final Color nodeTextCurrent;
  final Color nodeTextLocked;
  final Color titleOnBackground;
  final Color gateColor;
  final Color gateAccent;
  final Color hillColor;
  final Color decorColor;
  final Color decorAltColor;
  final List<DecorKind> decorKinds;
  final GateStyle gateStyle;
  final int decorCount;
  final int variantSeed;

  String get nameKey => base.nameKey;
}

const Color kMapInk = Color(0xFF141B34);
const Color kMapCream = Color(0xFFFFFCF3);

/// WCAG relative luminance of a colour.
double relativeLuminance(Color c) {
  double channel(double v) => v <= 0.03928
      ? v / 12.92
      : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) +
      0.7152 * channel(c.g) +
      0.0722 * channel(c.b);
}

/// WCAG contrast ratio between two opaque colours.
double contrastRatio(Color a, Color b) {
  final la = relativeLuminance(a);
  final lb = relativeLuminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

/// Picks pure white or pure black for [fill], whichever has more contrast.
/// One of the two is always at least 4.58:1.
Color readableOn(Color fill) {
  final onWhite = contrastRatio(fill, const Color(0xFFFFFFFF));
  final onBlack = contrastRatio(fill, const Color(0xFF000000));
  return onWhite >= onBlack
      ? const Color(0xFFFFFFFF)
      : const Color(0xFF000000);
}

/// Weighted RGB distance used by the distinctness test.
double paletteDistance(Color a, Color b) {
  final dr = (a.r - b.r) * 255;
  final dg = (a.g - b.g) * 255;
  final db = (a.b - b.b) * 255;
  return math.sqrt(2 * dr * dr + 4 * dg * dg + 3 * db * db);
}

Color shiftColor(
  Color c,
  double hueDegrees,
  double lightnessDelta,
) {
  final hsl = _colorToHsl(c);
  final h = (hsl.$1 + hueDegrees) % 360;
  final l = (hsl.$3 + lightnessDelta).clamp(0.06, 0.94);
  final rgb = _hslToRgb(h, hsl.$2, l);
  return Color.fromARGB(255, rgb.$1, rgb.$2, rgb.$3);
}

(double, double, double) _colorToHsl(Color c) {
  final r = c.r, g = c.g, b = c.b;
  final maxV = math.max(r, math.max(g, b));
  final minV = math.min(r, math.min(g, b));
  final l = (maxV + minV) / 2;
  if (maxV == minV) return (0, 0, l);
  final d = maxV - minV;
  final s = l > 0.5 ? d / (2 - maxV - minV) : d / (maxV + minV);
  double h;
  if (maxV == r) {
    h = (g - b) / d + (g < b ? 6 : 0);
  } else if (maxV == g) {
    h = (b - r) / d + 2;
  } else {
    h = (r - g) / d + 4;
  }
  return (h * 60, s, l);
}

(int, int, int) _hslToRgb(double h, double s, double l) {
  double hueToRgb(double p, double q, double t) {
    var tt = t;
    if (tt < 0) tt += 1;
    if (tt > 1) tt -= 1;
    if (tt < 1 / 6) return p + (q - p) * 6 * tt;
    if (tt < 1 / 2) return q;
    if (tt < 2 / 3) return p + (q - p) * (2 / 3 - tt) * 6;
    return p;
  }

  if (s == 0) {
    final v = (l * 255).round().clamp(0, 255);
    return (v, v, v);
  }
  final q = l < 0.5 ? l * (1 + s) : l + s - l * s;
  final p = 2 * l - q;
  final hk = h / 360;
  final r = hueToRgb(p, q, hk + 1 / 3);
  final g = hueToRgb(p, q, hk);
  final b = hueToRgb(p, q, hk - 1 / 3);
  return (
    (r * 255).round().clamp(0, 255),
    (g * 255).round().clamp(0, 255),
    (b * 255).round().clamp(0, 255),
  );
}

/// The theme of section 1..100: base theme, hue variant and decor seed.
SectionTheme themeFor(int section) {
  final s = section.clamp(1, MapConfig.sections);
  final baseIndex = (s - 1) % kBaseThemes.length;
  final variant = (s - 1) ~/ kBaseThemes.length;
  final base = kBaseThemes[baseIndex];
  final hue = 36.0 * variant;
  // Alternate the lightness direction and amount so neighbours stay apart.
  final light = (variant.isEven ? 1 : -1) * (0.015 + 0.010 * (variant % 3));

  Color shiftBg(Color c) =>
      shiftColor(c, hue * 0.65, light * 0.5);

  final bgTop = shiftBg(base.bgTop);
  final bgMid = shiftBg(base.bgMid);
  final bgBottom = shiftBg(base.bgBottom);
  final path = shiftColor(base.path, hue, light);
  final traveled = shiftColor(base.traveled, hue, light);
  final completed = shiftColor(base.nodeCompleted, hue * 0.5, light * 0.4);
  final current = shiftColor(base.nodeCurrent, hue * 0.35, light * 0.5);
  final locked = shiftColor(base.nodeLocked, hue * 0.35, light * 0.5);
  final gate = shiftColor(base.gate, hue, light);
  final gateAccent = shiftColor(base.gateAccent, hue, light);
  final decorColor = shiftColor(base.gateAccent, hue, light);
  final decorAltColor = shiftColor(base.traveled, hue, light);

  // Keep node fills readable: if the shifted fill lost contrast with its
  // chosen text, fall back to the unshifted base fill.
  Color safeFill(Color shifted, Color baseFill) =>
      math.max(
            contrastRatio(shifted, kMapCream),
            contrastRatio(shifted, kMapInk),
          ) >=
          4.5
      ? shifted
      : baseFill;

  final nodeCompleted = safeFill(completed, base.nodeCompleted);
  final nodeCurrent = safeFill(current, base.nodeCurrent);
  final nodeLocked = safeFill(locked, base.nodeLocked);

  final titleOnBackground = readableOn(bgTop);

  return SectionTheme(
    section: s,
    baseIndex: baseIndex,
    variant: variant,
    base: base,
    bgTop: bgTop,
    bgMid: bgMid,
    bgBottom: bgBottom,
    pathColor: path,
    traveledColor: traveled,
    nodeCompleted: nodeCompleted,
    nodeCurrent: nodeCurrent,
    nodeLocked: nodeLocked,
    nodeTextCompleted: readableOn(nodeCompleted),
    nodeTextCurrent: readableOn(nodeCurrent),
    nodeTextLocked: readableOn(nodeLocked),
    titleOnBackground: titleOnBackground,
    gateColor: gate,
    gateAccent: gateAccent,
    hillColor: shiftedHill(base, shiftColor),
    decorColor: decorColor,
    decorAltColor: decorAltColor,
    decorKinds: base.decor,
    gateStyle: base.gateStyle,
    decorCount: (base.decorBaseCount + (variant % 3) - 1)
        .clamp(7, MapConfig.maxDecorShapes),
    variantSeed: variant * 977 + baseIndex * 131,
  );
}

Color shiftedHill(BaseTheme base, Color Function(Color, double, double) shift) {
  // A darker tone of the bottom stop, flat filled.
  final bottom = base.bgBottom;
  final hsl = _colorToHsl(bottom);
  final l = (hsl.$3 - 0.14).clamp(0.08, 0.9);
  final rgb = _hslToRgb(hsl.$1, hsl.$2, l);
  return Color.fromARGB(255, rgb.$1, rgb.$2, rgb.$3);
}
