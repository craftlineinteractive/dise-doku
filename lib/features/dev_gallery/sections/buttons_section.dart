import 'package:flutter/widgets.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared_widgets/buttons/booster_button.dart';
import '../../../shared_widgets/buttons/game_button.dart';
import '../../../shared_widgets/buttons/icon_game_button.dart';
import '../../../shared_widgets/icons/app_icon.dart';
import '../gallery_section.dart';

class ButtonsSection extends StatefulWidget {
  const ButtonsSection({super.key, required this.onTapDemo});

  final ValueChanged<String> onTapDemo;

  @override
  State<ButtonsSection> createState() => _ButtonsSectionState();
}

class _ButtonsSectionState extends State<ButtonsSection> {
  bool _loading = false;
  int _hints = 3;
  final int _undos = 0;

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: 'Buttons',
      children: [
        const GalleryLabel('Variants · large'),
        for (final variant in GameButtonVariant.values)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: GameButton(
              label: variant.name.toUpperCase(),
              variant: variant,
              size: GameButtonSize.large,
              expand: true,
              onPressed: () => widget.onTapDemo('${variant.name} pressed'),
            ),
          ),
        const GalleryLabel('Sizes · primary'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            GameButton(
              label: 'Large',
              size: GameButtonSize.large,
              onPressed: () => widget.onTapDemo('large'),
            ),
            GameButton(
              label: 'Medium',
              size: GameButtonSize.medium,
              onPressed: () => widget.onTapDemo('medium'),
            ),
            GameButton(
              label: 'Small',
              size: GameButtonSize.small,
              onPressed: () => widget.onTapDemo('small'),
            ),
          ],
        ),
        const GalleryLabel('With icon · watch ad'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            GameButton(
              label: 'Hint',
              icon: AppIconType.hintBulb,
              variant: GameButtonVariant.gold,
              onPressed: () => widget.onTapDemo('hint'),
            ),
            GameButton.watchAd(
              onPressed: () => widget.onTapDemo('watch ad'),
            ),
          ],
        ),
        const GalleryLabel('Disabled · loading'),
        Row(
          children: [
            const Expanded(
              child: GameButton(
                label: 'Disabled',
                isDisabled: true,
                onPressed: null,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: GameButton(
                label: 'Loading',
                isLoading: _loading,
                onPressed: () => setState(() => _loading = !_loading),
              ),
            ),
          ],
        ),
        const GalleryLabel('Icon buttons'),
        Row(
          children: [
            for (final icon in const [
              AppIconType.home,
              AppIconType.restart,
              AppIconType.settings,
              AppIconType.close,
            ])
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: IconGameButton(
                  icon: icon,
                  tooltip: icon.name,
                  onPressed: () => widget.onTapDemo('${icon.name} icon'),
                ),
              ),
          ],
        ),
        const GalleryLabel('Boosters · tap to spend'),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            BoosterButton(
              icon: AppIconType.hintBulb,
              label: 'Hint',
              count: _hints,
              onPressed: () => setState(() => _hints--),
            ),
            BoosterButton(
              icon: AppIconType.undo,
              label: 'Undo',
              count: _undos,
              onPressed: () {},
            ),
            BoosterButton(
              icon: AppIconType.eye,
              label: 'Reveal',
              count: 2,
              onPressed: () => widget.onTapDemo('reveal'),
            ),
          ],
        ),
        GalleryLabel(
          'Undo has 0 charges — face is greyed and the badge is faded.',
          textColor: AppColors.navy,
        ),
      ],
    );
  }
}
