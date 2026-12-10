import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../typography/outlined_text.dart';

/// A game HUD row: leading controls, an optional title, trailing controls.
class GameTopBar extends StatelessWidget {
  const GameTopBar({
    super.key,
    this.leading = const [],
    this.trailing = const [],
    this.title,
    this.padding = const EdgeInsets.only(bottom: AppSpacing.sm),
  });

  final List<Widget> leading;
  final List<Widget> trailing;
  final String? title;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          for (final widget in leading)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: widget,
            ),
          Expanded(
            child: title == null
                ? const SizedBox.shrink()
                : Center(
                    // Shrinks instead of ellipsizing: a long title or a wide
                    // right-hand slot must never turn "Level 7" into "Le...".
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: OutlinedText(
                        title!,
                        style: AppTextStyles.title.copyWith(
                          color: AppColors.textLight,
                        ),
                        strokeWidth: 4,
                        maxLines: 1,
                      ),
                    ),
                  ),
          ),
          for (final widget in trailing)
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.sm),
              child: widget,
            ),
        ],
      ),
    );
  }
}
