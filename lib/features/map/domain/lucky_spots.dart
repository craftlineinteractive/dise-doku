import '../../levels/domain/generator/xorshift32.dart';
import 'map_config.dart';

/// One hidden lucky spot between two neighbouring levels of a section.
class LuckySpot {
  const LuckySpot({
    required this.section,
    required this.spotIndex,
    required this.segment,
    required this.levelBefore,
    required this.levelAfter,
  });

  final int section;

  /// 0..2 inside the section.
  final int spotIndex;

  /// Local segment 0..98: it connects levelBefore and levelAfter.
  final int segment;
  final int levelBefore;
  final int levelAfter;

  /// Stable id stored in the profile, for example `s12-1`.
  String get id => 's$section-$spotIndex';

  /// Idempotent economy grant id, for example `lucky-12-1`.
  String get grantId => 'lucky-$section-$spotIndex';

  int get reward => MapConfig.luckySpotReward(section);

  /// True once both neighbouring levels are playable.
  bool isUnlockedAt(int currentLevel) => levelAfter <= currentLevel;
}

/// Pure lucky spot placement. Deterministic for every section 1..100.
abstract final class LuckySpots {
  static const int _salt = 0x51C0FFEE;

  static List<LuckySpot> spotsForSection(int section) {
    final s = section.clamp(1, MapConfig.sections);
    final start = (s - 1) * MapConfig.levelsPerSection + 1;
    // A section has 99 segments (0..98). Pick 3 non-adjacent segments from the
    // middle range [5..93].
    final rng = XorShift32((_salt ^ (s * 0x9E3779B1)) & 0xFFFFFFFF);
    final candidates = <int>[];
    final tested = <int>{};
    var attempts = 0;
    while (candidates.length < MapConfig.luckySpotsPerSection &&
        attempts < 400) {
      attempts++;
      final range = MapConfig.luckySpotLastSegment -
          MapConfig.luckySpotFirstSegment +
          1;
      final seg = MapConfig.luckySpotFirstSegment + rng.nextBelow(range);
      // A spot never straddles a chunk edge: the last local segment of a
      // chunk starts at segment 9, 19, ... (local levelBefore % 10 == 0).
      if ((seg + 1) % MapConfig.levelsPerChunk == 0) continue;
      if (!tested.add(seg)) continue;
      final ok = candidates.every(
        (other) => (other - seg).abs() >= MapConfig.luckySpotMinGap,
      );
      if (ok) candidates.add(seg);
    }
    // Fallback for a pathological generator: fixed equally spaced segments.
    if (candidates.length < MapConfig.luckySpotsPerSection) {
      candidates
        ..clear()
        ..addAll(const [24, 49, 74]);
    }
    candidates.sort();
    return [
      for (var i = 0; i < candidates.length; i++)
        LuckySpot(
          section: s,
          spotIndex: i,
          segment: candidates[i],
          levelBefore: start + candidates[i],
          levelAfter: start + candidates[i] + 1,
        ),
    ];
  }

  /// True when [id] has the stored shape `s<section>-<index>`.
  static bool isValidId(String id) =>
      RegExp(r'^s\d{1,3}-[0-2]$').hasMatch(id);
}
