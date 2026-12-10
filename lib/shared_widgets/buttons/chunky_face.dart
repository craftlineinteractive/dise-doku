import 'package:flutter/widgets.dart';

import '../../core/theme/app_radii.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';

/// The single "chunky" face look: gradient fill, thick stroke, glossy strip
/// and a solid lip behind the face. `GameButton` and the board's clue tiles
/// both build on this, so the press/lip look exists once.
class ChunkyFace extends StatelessWidget {
  const ChunkyFace({
    super.key,
    required this.child,
    required this.gradient,
    required this.borderColor,
    required this.radius,
    this.padding = EdgeInsets.zero,
    this.borderWidth = 2.5,
    this.showGloss = true,
    this.glossInset = AppSpacing.sm,
    this.glossTop = 4,
    this.glossHeight = 12,
    this.boxShadow = AppShadows.soft,
  });

  final Widget child;
  final Gradient gradient;
  final Color borderColor;
  final BorderRadius radius;
  final EdgeInsets padding;
  final double borderWidth;
  final bool showGloss;
  final double glossInset;
  final double glossTop;
  final double glossHeight;
  final List<BoxShadow> boxShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: radius,
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: boxShadow,
      ),
      child: Stack(
        children: [
          if (showGloss)
            Positioned(
              left: glossInset,
              right: glossInset,
              top: glossTop,
              height: glossHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x8CFFFFFF), Color(0x00FFFFFF)],
                  ),
                  borderRadius: AppRadii.pillAll,
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

/// Solid block that sits behind a [ChunkyFace] and gives it thickness.
class ChunkyLip extends StatelessWidget {
  const ChunkyLip({
    super.key,
    required this.color,
    required this.radius,
    this.height = AppShadows.lipHeight,
  });

  final Color color;
  final BorderRadius radius;

  /// Lip height; the face is inset from the top by the same amount.
  final double height;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color, borderRadius: radius),
    );
  }
}
