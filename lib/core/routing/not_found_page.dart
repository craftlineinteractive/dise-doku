import 'package:flutter/widgets.dart';

import '../../shared_widgets/buttons/game_button.dart';
import '../../shared_widgets/layout/game_scaffold.dart';
import '../../shared_widgets/layout/game_top_bar.dart';
import '../../shared_widgets/typography/outlined_text.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_navigation.dart';

/// Game-style "page not found" screen. Also the router error page.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key, this.location});

  final String? location;

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      topBar: const GameTopBar(title: 'Oops'),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedText(
              '404',
              style: AppTextStyles.titleGiant.copyWith(
                fontSize: 96,
                color: AppColors.gold,
                height: 1,
              ),
              strokeWidth: 10,
              maxLines: 1,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'This page rolled off the board.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: AppColors.textLight),
            ),
            if (location != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                location!,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textLight.withValues(alpha: 0.7),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: 220,
              child: GameButton(
                label: 'Back home',
                expand: true,
                onPressed: () => context.goHome(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
