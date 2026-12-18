import 'package:flutter/widgets.dart';

/// Flat padlock drawn in code.
class LockGlyph extends StatelessWidget {
  const LockGlyph({super.key, required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _LockPainter(color)),
    );
  }
}

class _LockPainter extends CustomPainter {
  const _LockPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final paint = Paint()..color = color;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.2, s * 0.44, s * 0.6, s * 0.46),
        Radius.circular(s * 0.12),
      ),
      paint,
    );
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.13
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromLTWH(s * 0.3, s * 0.12, s * 0.4, s * 0.56),
      3.14159,
      3.14159,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_LockPainter old) => old.color != color;
}

/// Flat chest badge drawn in code: a rounded box with a band and a clasp.
class ChestGlyph extends StatelessWidget {
  const ChestGlyph({
    super.key,
    required this.size,
    required this.baseColor,
    required this.accentColor,
  });

  final double size;
  final Color baseColor;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _ChestPainter(baseColor, accentColor),
      ),
    );
  }
}

class _ChestPainter extends CustomPainter {
  const _ChestPainter(this.base, this.accent);
  final Color base;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final paint = Paint()..isAntiAlias = true;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.12, s * 0.34, s * 0.76, s * 0.56),
        Radius.circular(s * 0.14),
      ),
      paint..color = base,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(s * 0.12, s * 0.14, s * 0.76, s * 0.34),
        Radius.circular(s * 0.16),
      ),
      paint..color = accent,
    );
    canvas.drawRect(
      Rect.fromLTWH(s * 0.42, s * 0.34, s * 0.16, s * 0.56),
      paint..color = accent,
    );
    canvas.drawCircle(Offset(s * 0.5, s * 0.53), s * 0.09, paint..color = base);
  }

  @override
  bool shouldRepaint(_ChestPainter old) =>
      old.base != base || old.accent != accent;
}
