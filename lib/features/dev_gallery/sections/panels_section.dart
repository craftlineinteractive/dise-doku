import 'package:flutter/widgets.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared_widgets/panels/game_panel.dart';
import '../../../shared_widgets/panels/ribbon_header.dart';
import '../gallery_section.dart';

class PanelsSection extends StatelessWidget {
  const PanelsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: 'Panels',
      ribbonColor: AppColors.green,
      children: [
        const GalleryLabel('Light panel'),
        GamePanel(
          child: Text('Cream face, white highlight border, soft drop shadow.',
              style: AppTextStyles.body),
        ),
        const GalleryLabel('Dark panel'),
        GamePanel(
          variant: GamePanelVariant.dark,
          child: Text(
            'Navy face for HUD pills and popovers.',
            style: AppTextStyles.body.copyWith(color: AppColors.textLight),
          ),
        ),
        const GalleryLabel('Inset panel (board tray)'),
        GamePanel(
          variant: GamePanelVariant.inset,
          child: SizedBox(
            height: 96,
            child: Center(
              child: Text('Dice tray goes here', style: AppTextStyles.body),
            ),
          ),
        ),
        const GalleryLabel('Ribbon headers'),
        const SizedBox(width: 260, child: RibbonHeader(title: 'SETTINGS')),
        const SizedBox(height: AppSpacing.sm),
        const SizedBox(
          width: 260,
          child: RibbonHeader(title: 'SHOP', color: AppColors.goldLip),
        ),
        const SizedBox(height: AppSpacing.sm),
        const GameSectionTitle('SECTION TITLE'),
      ],
    );
  }
}
