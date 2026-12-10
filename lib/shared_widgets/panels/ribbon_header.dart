import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// Ribbon-shaped header used by dialogs and settings/shop sections.
/// The notched ends are painted in code — no image needed.
class RibbonHeader extends StatelessWidget {
  const RibbonHeader({
    super.key,
    required this.title,
    this.color = AppColors.blue,
    this.textStyle,
  });

  final String title;
  final Color color;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: SizedBox(
        height: 52,
        child: CustomPaint(
          painter: _RibbonPainter(color: color),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.sm,
            ),
            child: Center(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: (textStyle ?? AppTextStyles.sectionTitle).copyWith(
                  color: AppColors.textLight,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  const _RibbonPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final notch = size.height * 0.32;
    final body = Path()
      ..moveTo(notch, 0)
      ..lineTo(size.width - notch, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(size.width - notch, size.height)
      ..lineTo(notch, size.height)
      ..lineTo(0, size.height / 2)
      ..close();

    canvas.save();
    canvas.translate(0, 3);
    canvas.drawPath(
      body,
      Paint()..color = AppColors.shadowMedium,
    );
    canvas.restore();

    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.white.withValues(alpha: 0.35), color],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = AppColors.navy.withValues(alpha: 0.45),
    );

    // Gloss line across the top half.
    canvas.save();
    canvas.clipPath(body);
    canvas.drawRect(
      Rect.fromLTWH(notch, 4, size.width - notch * 2, size.height * 0.3),
      Paint()..color = AppColors.glossTop,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RibbonPainter old) => old.color != color;
}

/// Convenience: a ribbon with the "settings/shop" green face.
class GameSectionTitle extends StatelessWidget {
  const GameSectionTitle(this.title, {super.key, this.color});

  final String title;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: RibbonHeader(title: title, color: color ?? AppColors.green),
    );
  }
}
