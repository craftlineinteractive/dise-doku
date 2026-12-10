import 'package:flutter/widgets.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared_widgets/buttons/game_button.dart';
import '../../../shared_widgets/indicators/coin_indicator.dart';
import '../../../shared_widgets/indicators/count_badge.dart';
import '../../../shared_widgets/indicators/game_progress_bar.dart';
import '../../../shared_widgets/indicators/heart_indicator.dart';
import '../../../shared_widgets/indicators/star_rating.dart';
import '../gallery_section.dart';

class IndicatorsSection extends StatefulWidget {
  const IndicatorsSection({super.key});

  @override
  State<IndicatorsSection> createState() => _IndicatorsSectionState();
}

class _IndicatorsSectionState extends State<IndicatorsSection> {
  final HeartIndicatorController _heartController = HeartIndicatorController();
  int _hearts = 3;
  int _coins = 1250;
  int _stars = 2;
  double _progress = 0.55;

  @override
  void dispose() {
    _heartController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: 'Indicators',
      ribbonColor: AppColors.goldLip,
      children: [
        const GalleryLabel('Hearts · pulse + break triggers'),
        Center(
          child: HeartIndicator(
            count: _hearts,
            max: 5,
            timerText: _hearts < 5 ? 'Next heart in 11:24' : null,
            controller: _heartController,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: GameButton(
                label: 'Pulse',
                size: GameButtonSize.small,
                variant: GameButtonVariant.secondary,
                onPressed: _heartController.pulse,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: GameButton(
                label: 'Break',
                size: GameButtonSize.small,
                variant: GameButtonVariant.danger,
                onPressed: _heartController.breakHeart,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: GameButton(
                label: '+',
                size: GameButtonSize.small,
                onPressed: _hearts >= 5
                    ? null
                    : () => setState(() => _hearts++),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: GameButton(
                label: '−',
                size: GameButtonSize.small,
                variant: GameButtonVariant.ghost,
                onPressed: _hearts <= 0
                    ? null
                    : () => setState(() => _hearts--),
              ),
            ),
          ],
        ),
        const GalleryLabel('Coins · animated tween'),
        Center(
          child: CoinIndicator(
            value: _coins,
            onPlus: () => setState(() => _coins += 25),
          ),
        ),
        const GalleryLabel('Star rating'),
        Center(child: StarRating(value: _stars)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i <= 3; i++)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                ),
                child: GameButton(
                  label: '$i',
                  size: GameButtonSize.small,
                  variant: i == _stars
                      ? GameButtonVariant.gold
                      : GameButtonVariant.ghost,
                  onPressed: () => setState(() => _stars = i),
                ),
              ),
          ],
        ),
        const GalleryLabel('Progress bar'),
        GameProgressBar(value: _progress, label: 'Level progress'),
        const SizedBox(height: AppSpacing.sm),
        GameButton(
          label: 'Advance',
          size: GameButtonSize.small,
          variant: GameButtonVariant.secondary,
          onPressed: () => setState(() {
            _progress = _progress >= 1 ? 0.1 : (_progress + 0.2).clamp(0, 1);
          }),
        ),
        const GalleryLabel('Count badge'),
        const Row(
          children: [
            CountBadge(count: 3),
            SizedBox(width: AppSpacing.sm),
            CountBadge(count: 27),
            SizedBox(width: AppSpacing.sm),
            CountBadge(count: 150),
            SizedBox(width: AppSpacing.sm),
            CountBadge(count: 0, faded: true),
          ],
        ),
      ],
    );
  }
}
