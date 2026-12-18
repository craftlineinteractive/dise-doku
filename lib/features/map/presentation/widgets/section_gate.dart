import 'package:flutter/widgets.dart';

import '../../domain/map_config.dart';
import '../../domain/section_theme.dart';

/// Flat arch gate between two sections. Two chunks draw the two halves of the
/// same gate at their shared boundary, so the road passes through it.
class SectionGate extends StatelessWidget {
  const SectionGate({
    super.key,
    required this.section,
    required this.theme,
    required this.openProgress,
  });

  /// The section that starts after this gate.
  final int section;
  final SectionTheme theme;

  /// 0 closed, 1 fully open (halves slid apart).
  final double openProgress;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: MapConfig.gateWidth,
        height: MapConfig.gateHeight,
        child: CustomPaint(
          painter: _GatePainter(
            section: section,
            theme: theme,
            open: openProgress.clamp(0.0, 1.0),
          ),
        ),
      ),
    );
  }
}

class _GatePainter extends CustomPainter {
  const _GatePainter({
    required this.section,
    required this.theme,
    required this.open,
  });

  final int section;
  final SectionTheme theme;
  final double open;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final slide = open * MapConfig.gateSlideDistance;
    final style = theme.base.gateStyle;
    final isRoundArch = style != GateStyle.torii &&
        style != GateStyle.white &&
        style != GateStyle.crystal;

    void half(bool left) {
      canvas.save();
      final sign = left ? -1.0 : 1.0;
      canvas.translate(sign * slide, 0);
      canvas.clipRect(
        Rect.fromLTWH(left ? 0 : w / 2, 0, w / 2, h),
      );
      final beam = Paint()..color = theme.gateColor;
      final accent = Paint()..color = theme.gateAccent;
      // Pillars.
      final pillarW = style == GateStyle.torii ? 12.0 : 10.0;
      final leftX = 22.0;
      final rightX = w - 22.0 - pillarW;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(leftX, 16, pillarW, h - 16),
          const Radius.circular(5),
        ),
        beam,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(rightX, 16, pillarW, h - 16),
          const Radius.circular(5),
        ),
        beam,
      );
      // Pillar feet in the accent colour.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(leftX - 5, h - 16, pillarW + 10, 12),
          const Radius.circular(4),
        ),
        accent,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(rightX - 5, h - 16, pillarW + 10, 12),
          const Radius.circular(4),
        ),
        accent,
      );
      // Top beam / arch.
      if (isRoundArch) {
        final arch = Paint()
          ..color = theme.gateColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromLTWH(leftX - 2, 8, w - 2 * leftX + 4, 56),
          3.14159,
          3.14159,
          false,
          arch,
        );
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(8, 6, w - 16, 14),
            const Radius.circular(6),
          ),
          beam,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(14, 24, w - 28, 8),
            const Radius.circular(4),
          ),
          accent,
        );
      }
      canvas.restore();
    }

    half(true);
    half(false);

    // Section number on the top sign, fixed in the middle (does not slide).
    final sign = Paint()..color = theme.gateColor;
    final signRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w / 2, 16),
        width: 58,
        height: 24,
      ),
      const Radius.circular(10),
    );
    canvas.drawRRect(signRect, sign);
    final tp = TextPainter(
      text: TextSpan(
        text: '$section',
        style: TextStyle(
          fontFamily: 'LilitaOne',
          fontSize: 15,
          height: 1.0,
          color: readableOn(theme.gateColor),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(w / 2 - tp.width / 2, 16 - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(_GatePainter old) =>
      old.section != section ||
      old.open != open ||
      old.theme.section != theme.section;
}
