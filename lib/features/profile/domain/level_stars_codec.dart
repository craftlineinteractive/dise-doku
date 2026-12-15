import 'dart:convert';
import 'dart:typed_data';

import '../../../core/config/game_economy_config.dart';

/// Compact codec for the best stars of up to 10000 levels.
///
/// One byte per level (0..3), base64 in JSON. A missing level is 0.
abstract final class LevelStarsCodec {
  static const int maxLevels = GameEconomyConfig.totalLevels;

  static String encode(Map<int, int> starsByLevel) {
    final bytes = Uint8List(maxLevels);
    for (final entry in starsByLevel.entries) {
      final level = entry.key;
      if (level < 1 || level > maxLevels) continue;
      final stars = entry.value.clamp(0, GameEconomyConfig.maxStarsPerLevel);
      bytes[level - 1] = stars;
    }
    return base64Encode(bytes);
  }

  /// Tolerant decode: anything invalid gives an empty map.
  static Map<int, int> decode(String? encoded) {
    if (encoded == null || encoded.isEmpty) return const {};
    try {
      final bytes = base64Decode(encoded);
      final result = <int, int>{};
      final length = bytes.length < maxLevels ? bytes.length : maxLevels;
      for (var i = 0; i < length; i++) {
        final stars = bytes[i];
        if (stars > 0 && stars <= GameEconomyConfig.maxStarsPerLevel) {
          result[i + 1] = stars;
        }
      }
      return result;
    } catch (_) {
      return const {};
    }
  }

  static int starsFor(String? encoded, int level) {
    final map = decode(encoded);
    return map[level] ?? 0;
  }

  /// Returns a new encoded map with [stars] kept when it is the best so far.
  static String withBest(String? encoded, int level, int stars) {
    final map = Map<int, int>.of(decode(encoded));
    final current = map[level] ?? 0;
    final clamped = stars.clamp(0, GameEconomyConfig.maxStarsPerLevel);
    if (clamped > current) map[level] = clamped;
    return encode(map);
  }
}
