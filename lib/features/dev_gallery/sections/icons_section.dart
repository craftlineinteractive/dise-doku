import 'package:flutter/widgets.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared_widgets/icons/app_icon.dart';
import '../gallery_section.dart';

class IconsSection extends StatelessWidget {
  const IconsSection({super.key});

  static const List<AppIconType> _painted = [
    AppIconType.hintBulb,
    AppIconType.eye,
    AppIconType.vibration,
    AppIconType.play,
    AppIconType.gift,
    AppIconType.noAds,
  ];

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: 'Icons',
      ribbonColor: AppColors.blueLip,
      children: [
        const GalleryLabel('Asset icons (SVG + white PNG, tinted)'),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final icon in AppIconType.values)
              _IconTile(icon: icon),
          ],
        ),
        const GalleryLabel('Drawn in code (no asset existed)'),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final icon in _painted)
              _IconTile(icon: icon, color: AppColors.green),
          ],
        ),
        const GalleryLabel('Sizes 20 · 32 · 48'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final size in const [20.0, 32.0, 48.0])
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.lg),
                child: AppIcon(
                  AppIconType.trophy,
                  size: size,
                  color: AppColors.goldLip,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({required this.icon, this.color = AppColors.navy});

  final AppIconType icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.panelGrey,
              borderRadius: BorderRadius.circular(AppSpacing.md),
            ),
            child: Center(child: AppIcon(icon, size: 28, color: color)),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            icon.name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }
}
