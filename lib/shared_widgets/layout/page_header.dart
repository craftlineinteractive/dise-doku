import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../buttons/icon_game_button.dart';
import '../icons/app_icon.dart';
import '../panels/ribbon_header.dart';

/// Page header used by Levels, Shop, Settings and Credits:
/// back button on the left, ribbon title in the middle, optional right slot.
/// The ribbon shrinks instead of overflowing; there is no AppBar anywhere.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.onBack,
    this.trailing = const [],
    this.ribbonColor,
  });

  final String title;
  final VoidCallback? onBack;
  final List<Widget> trailing;
  final Color? ribbonColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          IconGameButton(
            icon: AppIconType.arrowBack,
            tooltip: 'Back',
            size: 48,
            onPressed: onBack,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: RibbonHeader(
              title: title,
              color: ribbonColor ?? AppColors.blue,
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
