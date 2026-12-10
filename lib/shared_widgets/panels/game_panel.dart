import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

enum GamePanelVariant { light, dark, inset }

/// The single panel look used by dialogs, sheets, the board tray and cards.
class GamePanel extends StatelessWidget {
  const GamePanel({
    super.key,
    required this.child,
    this.variant = GamePanelVariant.light,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.radius = AppRadii.panel,
    this.showLip = true,
  });

  final Widget child;
  final GamePanelVariant variant;
  final EdgeInsets padding;
  final double radius;
  final bool showLip;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.all(Radius.circular(radius));

    final (gradient, border, shadows) = switch (variant) {
      GamePanelVariant.light => (
        AppGradients.lightFace,
        Border.all(color: AppColors.white, width: 3),
        AppShadows.panel,
      ),
      GamePanelVariant.dark => (
        AppGradients.darkFace,
        Border.all(color: AppColors.navyLight, width: 3),
        AppShadows.panel,
      ),
      GamePanelVariant.inset => (
        AppGradients.greyFace,
        Border.all(color: AppColors.cellGrey, width: 3),
        <BoxShadow>[],
      ),
    };

    // Panels can sit outside a GameScaffold (dev tools, overlays); without a
    // DefaultTextStyle any Text would inherit MaterialApp's error style.
    return DefaultTextStyle(
      style: AppTextStyles.body,
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: borderRadius,
          border: border,
          boxShadow: showLip ? shadows : null,
        ),
        padding: padding,
        child: variant == GamePanelVariant.inset
            ? _InsetShading(borderRadius: borderRadius, child: child)
            : child,
      ),
    );
  }
}

/// Fakes an inner shadow for the inset (tray) variant with a dark top edge.
class _InsetShading extends StatelessWidget {
  const _InsetShading({required this.borderRadius, required this.child});

  final BorderRadius borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.shadowSoft,
            AppColors.transparent,
            AppColors.glossTop,
          ],
          stops: const [0.0, 0.35, 1.0],
        ),
      ),
      child: child,
    );
  }
}
