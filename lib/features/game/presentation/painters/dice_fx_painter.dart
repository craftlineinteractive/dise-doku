import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../../../core/theme/app_game_colors.dart';
import 'board_metrics.dart';
import 'clue_style.dart';

/// Small particles that burst out of a cleared decoy die.
class PoofPainter extends CustomPainter {
  const PoofPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;

    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);
    final spread = s * BoardMetrics.poofRadiusRatio * (0.4 + progress * 0.9);
    final fade = 1 - progress;
    final paint = Paint()..isAntiAlias = true;

    for (var i = 0; i < 7; i++) {
      final angle = i * (math.pi * 2 / 7) + 0.4;
      final distance = spread * (0.55 + (i % 3) * 0.25);
      paint.color = (i.isEven ? GameColors.dieDecoyEdge : GameColors.hintGold)
          .withValues(alpha: fade);
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * distance,
        s * 0.045 * fade + s * 0.012,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(PoofPainter old) => old.progress != progress;
}

/// One-shot gold ring and four sparks when a clue turns matched.
class SparkleRingPainter extends CustomPainter {
  const SparkleRingPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;

    final s = size.shortestSide;
    final rect = Offset.zero & size;
    final fade = 1 - progress;
    final ringRect = Rect.fromCenter(
      center: rect.center,
      width: s * (0.7 + progress * BoardMetrics.sparkleRingRatio * 2),
      height: s * (0.7 + progress * BoardMetrics.sparkleRingRatio * 2),
    );

    final paint = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.06 * fade
      ..color = GameColors.hintGold.withValues(alpha: fade * 0.8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        ringRect,
        Radius.circular(s * BoardMetrics.clueRadiusRatio),
      ),
      paint,
    );

    final spark = Paint()
      ..isAntiAlias = true
      ..color = GameColors.sparkleRing.withValues(alpha: fade);
    for (var i = 0; i < 4; i++) {
      final angle = i * math.pi / 2 + math.pi / 4;
      final distance = s * (0.4 + progress * 0.45);
      canvas.drawCircle(
        rect.center + Offset(math.cos(angle), math.sin(angle)) * distance,
        s * 0.05 * fade,
        spark,
      );
    }
  }

  @override
  bool shouldRepaint(SparkleRingPainter old) => old.progress != progress;
}

/// Corner badge for a clue tile: check, cross, or nothing.
class ClueBadgePainter extends CustomPainter {
  const ClueBadgePainter(this.badge, this.progress);

  final ClueBadge badge;

  /// 0..1 pop progress; 0 hides the badge.
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (badge == ClueBadge.none ||
        badge == ClueBadge.question ||
        progress <= 0) {
      return;
    }
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = s * 0.5;

    final face = Paint()
      ..isAntiAlias = true
      ..color = GameColors.badgeFace;
    final edge = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.08
      ..color = GameColors.cluePendingLip.withValues(alpha: 0.35);
    final mark = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.14
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = badge == ClueBadge.check
          ? GameColors.badgeCheck
          : GameColors.badgeCross;

    canvas.drawCircle(center, radius, face);
    canvas.drawCircle(center, radius - s * 0.04, edge);

    if (badge == ClueBadge.check) {
      final path = Path()
        ..moveTo(center.dx - s * 0.22, center.dy)
        ..lineTo(center.dx - s * 0.05, center.dy + s * 0.17)
        ..lineTo(center.dx + s * 0.24, center.dy - s * 0.18);
      canvas.drawPath(path, mark);
    } else {
      canvas.drawLine(
        center + const Offset(-1, -1) * (s * 0.19),
        center + const Offset(1, 1) * (s * 0.19),
        mark,
      );
      canvas.drawLine(
        center + Offset(s * 0.19, -s * 0.19),
        center + Offset(-s * 0.19, s * 0.19),
        mark,
      );
    }
  }

  @override
  bool shouldRepaint(ClueBadgePainter old) =>
      old.badge != badge || old.progress != progress;
}

/// Small padlock for a locked die. Drawn in code so it never waits on an
/// asset and stays crisp at tray sizes.
class LockBadgePainter extends CustomPainter {
  const LockBadgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);
    final face = Paint()
      ..isAntiAlias = true
      ..color = GameColors.badgeFace;
    final edge = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.07
      ..color = GameColors.cluePendingLip.withValues(alpha: 0.4);
    canvas.drawCircle(center, s * 0.5, face);
    canvas.drawCircle(center, s * 0.5 - s * 0.035, edge);

    final shackle = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.1
      ..strokeCap = StrokeCap.round
      ..color = GameColors.cluePendingBottom;
    canvas.drawArc(
      Rect.fromCenter(
        center: center.translate(0, -s * 0.08),
        width: s * 0.34,
        height: s * 0.34,
      ),
      math.pi,
      math.pi,
      false,
      shackle,
    );

    final body = Paint()
      ..isAntiAlias = true
      ..color = GameColors.cluePendingBottom;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center.translate(0, s * 0.09),
          width: s * 0.4,
          height: s * 0.3,
        ),
        Radius.circular(s * 0.06),
      ),
      body,
    );
  }

  @override
  bool shouldRepaint(LockBadgePainter old) => false;
}

/// Crossed marker for a decoy die: a second signal besides the warm tint.
class DecoyMarkerPainter extends CustomPainter {
  const DecoyMarkerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);
    final face = Paint()
      ..isAntiAlias = true
      ..color = GameColors.badgeFace;
    final edge = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.08
      ..color = GameColors.dieDecoyEdge;
    final mark = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.12
      ..strokeCap = StrokeCap.round
      ..color = GameColors.badgeCross;
    canvas.drawCircle(center, s * 0.5, face);
    canvas.drawCircle(center, s * 0.5 - s * 0.04, edge);
    canvas.drawLine(
      center + Offset(-s * 0.17, s * 0.17),
      center + Offset(s * 0.17, -s * 0.17),
      mark,
    );
  }

  @override
  bool shouldRepaint(DecoyMarkerPainter old) => false;
}
