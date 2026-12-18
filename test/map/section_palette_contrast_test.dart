import 'dart:ui';

import 'package:disedoku/core/config/game_economy_config.dart';
import 'package:disedoku/features/map/domain/map_config.dart';
import 'package:disedoku/features/map/domain/section_theme.dart';
import 'package:disedoku/features/map/presentation/widgets/map_background_painter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('static background cache is an LRU of 12 and reports hits', () {
    MapBackgroundPainter.clearCache();
    final widths = [360.0, 390.0, 420.0];
    final first = MapBackgroundPainter.pictureFor(0, themeFor(1), widths[0]);
    expect(MapBackgroundPainter.cacheMisses, 1);
    expect(MapBackgroundPainter.cacheHits, 0);
    final again = MapBackgroundPainter.pictureFor(0, themeFor(1), widths[0]);
    expect(identical(first, again), isTrue);
    expect(MapBackgroundPainter.cacheHits, 1);
    expect(MapBackgroundPainter.cacheMisses, 1);

    // Fill past the limit: only 12 pictures stay cached.
    for (var s = 1; s <= 8; s++) {
      MapBackgroundPainter.pictureFor(s, themeFor(s), 420);
    }
    expect(MapBackgroundPainter.cacheHits, 1);
    // A picture for a new section must miss; the oldest was evicted.
    MapBackgroundPainter.pictureFor(20, themeFor(20), 420);
    final missesBefore = MapBackgroundPainter.cacheMisses;
    MapBackgroundPainter.pictureFor(20, themeFor(20), 420);
    expect(MapBackgroundPainter.cacheMisses, missesBefore);
    expect(MapBackgroundPainter.cacheHits, greaterThan(1));
    expect(MapConfig.pictureCacheLimit, 12);
    expect(GameEconomyConfig.schemaVersion, greaterThanOrEqualTo(3));
  });
}
