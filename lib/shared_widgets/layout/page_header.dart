import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../l10n/locale_override.dart';
import '../buttons/icon_game_button.dart';
import '../icons/app_icon.dart';

/// Page header used by Settings, Shop and Credits: a flat back button and a
/// plain bold title. No ribbon, no diamond, no AppBar.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.onBack,
    this.trailing = const [],
    this.titleColor,
  });

  final String title;
  final VoidCallback? onBack;
  final List<Widget> trailing;

  /// Optional title colour for pages on a dark background, such as map
  /// sections with a night palette. Defaults to navy.
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          IconGameButton(
            icon: AppIconType.arrowBack,
            tooltip: context.l10n.commonBack,
            size: 48,
            onPressed: onBack,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.title.copyWith(
                  color: titleColor ?? AppColors.navy,
                ),
              ),
            ),
          ),
          for (final widget in trailing) ...[
            const SizedBox(width: AppSpacing.xs),
            widget,
          ],
        ],
      ),
    );
  }
}
