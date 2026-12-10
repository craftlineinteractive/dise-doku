import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared_widgets/panels/game_panel.dart';
import '../../shared_widgets/panels/ribbon_header.dart';

/// One labelled block in the dev gallery.
class GallerySection extends StatelessWidget {
  const GallerySection({
    super.key,
    required this.title,
    required this.children,
    this.ribbonColor = AppColors.blue,
    this.spacing = AppSpacing.md,
  });

  final String title;
  final List<Widget> children;
  final Color ribbonColor;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: SizedBox(
              width: 220,
              child: RibbonHeader(title: title, color: ribbonColor),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          GamePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) SizedBox(height: spacing),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Small caption above a demo row.
class GalleryLabel extends StatelessWidget {
  const GalleryLabel(this.text, {super.key, this.textColor});

  final String text;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text(
        text,
        style: AppTextStyles.caption.copyWith(
          color: textColor ?? AppColors.navy.withValues(alpha: 0.65),
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
