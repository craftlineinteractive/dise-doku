import 'package:disedoku/core/theme/app_colors.dart';
import 'package:disedoku/shared_widgets/buttons/game_button.dart';
import 'package:disedoku/shared_widgets/indicators/heart_indicator.dart';
import 'package:disedoku/shared_widgets/indicators/star_rating.dart';
import 'package:disedoku/shared_widgets/panels/game_panel.dart';
import 'package:disedoku/shared_widgets/typography/outlined_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_test_helpers.dart';

const ValueKey<String> _goldenKey = ValueKey<String>('golden-target');

Future<void> _pumpGolden(WidgetTester tester, Widget child) async {
  useFixedSurface(tester);
  await tester.pumpWidget(
    testApp(
      Container(
        color: AppColors.skyMid,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: RepaintBoundary(key: _goldenKey, child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  testWidgets('game button variants', (tester) async {
    await _pumpGolden(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final variant in GameButtonVariant.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: GameButton(
                label: variant.name.toUpperCase(),
                variant: variant,
                size: GameButtonSize.medium,
                onPressed: () {},
              ),
            ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: GameButton(label: 'DISABLED', onPressed: null),
          ),
        ],
      ),
    );

    await expectLater(
      find.byKey(_goldenKey),
      matchesGoldenFile('goldens/game_button_variants.png'),
    );
  });

  testWidgets('game panel variants', (tester) async {
    await _pumpGolden(
      tester,
      SizedBox(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GamePanel(
              child: OutlinedText(
                'Light panel',
                style: const TextStyle(fontSize: 18, color: AppColors.navy),
                strokeColor: AppColors.white,
                strokeWidth: 0,
              ),
            ),
            const SizedBox(height: 16),
            GamePanel(
              variant: GamePanelVariant.dark,
              child: OutlinedText(
                'Dark panel',
                style: const TextStyle(
                  fontSize: 18,
                  color: AppColors.textLight,
                ),
                strokeColor: AppColors.navy,
                strokeWidth: 0,
              ),
            ),
            const SizedBox(height: 16),
            GamePanel(
              variant: GamePanelVariant.inset,
              child: const SizedBox(
                height: 56,
                child: SizedBox.expand(),
              ),
            ),
          ],
        ),
      ),
    );

    await expectLater(
      find.byKey(_goldenKey),
      matchesGoldenFile('goldens/game_panel_variants.png'),
    );
  });

  testWidgets('heart indicator', (tester) async {
    await _pumpGolden(
      tester,
      const HeartIndicator(count: 3, max: 5, timerText: 'Next heart 11:24'),
    );

    await expectLater(
      find.byKey(_goldenKey),
      matchesGoldenFile('goldens/heart_indicator.png'),
    );
  });

  for (var stars = 0; stars <= 3; stars++) {
    testWidgets('star rating $stars', (tester) async {
      await _pumpGolden(tester, StarRating(value: stars));

      await expectLater(
        find.byKey(_goldenKey),
        matchesGoldenFile('goldens/star_rating_$stars.png'),
      );
    });
  }
}
