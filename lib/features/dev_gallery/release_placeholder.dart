import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared_widgets/layout/game_scaffold.dart';
import '../../shared_widgets/panels/game_panel.dart';
import '../../shared_widgets/typography/outlined_text.dart';

/// Shown at `/` in release builds until real screens exist.
class ReleasePlaceholder extends StatelessWidget {
  const ReleasePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      body: Center(
        child: GamePanel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedText(
                'DiceDoku',
                style: AppTextStyles.titleLarge
                    .copyWith(color: AppColors.textLight),
                strokeWidth: 4,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Screens are coming soon.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
