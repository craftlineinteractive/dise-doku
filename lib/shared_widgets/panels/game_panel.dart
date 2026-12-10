import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

enum GamePanelVariant { light, dark, inset }

/// The single panel look used by cards, dialogs, sheets and the tray.
///
/// Flat solid fill, large rounded corners, no border, no inner shadow, no
/// drop shadow. Separate a panel from the page with colour only.
class GamePanel extends StatelessWidget {
  const GamePanel({
    super.key,
    required this.child,
    this.variant = GamePanelVariant.light,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.radius = AppRadii.panel,
  });

  final Widget child;
  final GamePanelVariant variant;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final color = switch (variant) {
      GamePanelVariant.light => AppColors.cream,
      GamePanelVariant.dark => AppColors.navy,
      GamePanelVariant.inset => AppColors.panelGrey,
    };

    // Panels can sit outside a GameScaffold (dev tools, overlays); without a
    // DefaultTextStyle any Text would inherit MaterialApp's error style.
    return DefaultTextStyle(
      style: AppTextStyles.body,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.all(Radius.circular(radius)),
        ),
        padding: padding,
        child: child,
      ),
    );
  }
}
