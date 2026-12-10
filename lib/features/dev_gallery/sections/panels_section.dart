import 'package:flutter/widgets.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared_widgets/panels/game_panel.dart';
import '../gallery_section.dart';

class PanelsSection extends StatelessWidget {
  const PanelsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: 'Panels',
      children: [
        const GalleryLabel('Light panel · flat cream'),
        GamePanel(
          child: Text(
            'Flat cream fill, no border, no shadow.',
            style: AppTextStyles.body,
          ),
        ),
        const GalleryLabel('Dark panel · flat navy'),
        GamePanel(
          variant: GamePanelVariant.dark,
          child: Text(
            'Navy fill for HUD pills and popovers.',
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
        const GalleryLabel('Section titles · plain bold text, no ribbon'),
        Text(
          'SETTINGS',
          style: AppTextStyles.title.copyWith(color: AppColors.navy),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'SHOP',
          style: AppTextStyles.sectionTitle.copyWith(color: AppColors.green),
        ),
      ],
    );
  }
}
