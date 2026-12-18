import 'package:disedoku/core/theme/app_colors.dart';
import 'package:disedoku/features/map/domain/section_theme.dart';
import 'package:disedoku/features/map/presentation/widgets/map_chunk.dart';
import 'package:disedoku/features/profile/domain/level_stars_codec.dart';
import 'package:disedoku/features/profile/domain/player_profile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pages/pages_test_helpers.dart';

PlayerProfile _profileForSection(int section) {
  final start = (section - 1) * 100 + 1;
  var stars = '';
  for (var i = 0; i < 5; i++) {
    stars = LevelStarsCodec.withBest(stars, start + i, (i % 3) + 1);
  }
  return testProfile(
    currentLevel: start + 5,
    highestCompleted: start + 4,
  ).copyWith(bestStars: stars);
}

Widget _scene(int section) {
  final chunk = (section - 1) * 10;
  final theme = themeFor(section);
  return ColoredBox(
    color: AppColors.navy,
    child: Center(
      child: SizedBox(
        width: 360,
        height: 640,
        child: ClipRect(
          child: OverflowBox(
            maxWidth: 360,
            minWidth: 360,
            maxHeight: 920,
            minHeight: 920,
            alignment: Alignment.bottomCenter,
            child: RepaintBoundary(
              key: const ValueKey<String>('map-theme-golden'),
              child: MapChunk(
                chunkIndex: chunk,
                width: 360,
                theme: theme,
                profile: _profileForSection(section),
                pulse: 0.5,
                onNodeTap: (_, _) {},
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _app(Widget child) => testApp(
  DefaultTextStyle(
    style: const TextStyle(fontFamily: 'Fredoka'),
    child: child,
  ),
);

void main() {
  setUpAll(loadAppFonts);

  for (final section in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 55, 100]) {
    testWidgets('theme section $section golden', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(_scene(section)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await expectLater(
        find.byKey(const ValueKey<String>('map-theme-golden')),
        matchesGoldenFile(
          'goldens/theme_${section.toString().padLeft(3, '0')}.png',
        ),
      );
    });
  }
}
