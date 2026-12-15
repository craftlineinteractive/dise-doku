import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_game_colors.dart';
import 'board_metrics.dart';
import 'clue_style.dart';

/// Small flat particles that burst out of a cleared decoy die.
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
      paint.color = (i.isEven ? GameColors.dieDecoyPip : GameColors.cellHintGold)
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

/// One-shot burst of four gold dots when a clue turns matched.
///
/// Flat fill only: no ring, no stroke.
class SparklePainter extends CustomPainter {
  const SparklePainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;

    final s = size.shortestSide;
    final fade = 1 - progress;
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..isAntiAlias = true
      ..color = GameColors.sparkle.withValues(alpha: fade);

    for (var i = 0; i < 4; i++) {
      final angle = i * math.pi / 2 + math.pi / 4;
      final distance = s * (0.3 + progress * 0.5);
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * distance,
        s * 0.055 * fade,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(SparklePainter old) => old.progress != progress;
}

/// Flat corner badge for a clue tile: a white circle with a green check.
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

    canvas.drawCircle(
      center,
      s * 0.5,
      Paint()..color = GameColors.badgeFace,
    );

    final mark = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = GameColors.badgeCheck;

    final path = Path()
      ..moveTo(center.dx - s * 0.22, center.dy)
      ..lineTo(center.dx - s * 0.05, center.dy + s * 0.17)
      ..lineTo(center.dx + s * 0.24, center.dy - s * 0.18);
    canvas.drawPath(path, mark);
  }

  @override
  bool shouldRepaint(ClueBadgePainter old) =>
      old.badge != badge || old.progress != progress;
}

/// Flat padlock for a locked die. No ring, just a white disc and the lock.
class LockBadgePainter extends CustomPainter {
  const LockBadgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);

    canvas.drawCircle(
      center,
      s * 0.5,
      Paint()..color = GameColors.badgeFace,
    );

    final shackle = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.11
      ..strokeCap = StrokeCap.round
      ..color = GameColors.diePip;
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

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center.translate(0, s * 0.09),
          width: s * 0.4,
          height: s * 0.3,
        ),
        Radius.circular(s * 0.07),
      ),
      Paint()..color = GameColors.diePip,
    );
  }

  @override
  bool shouldRepaint(LockBadgePainter old) => false;
}

/// Flat bulb badge for a hint die: a gold circle with a small bulb.
class HintBadgePainter extends CustomPainter {
  const HintBadgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);

    canvas.drawCircle(center, s * 0.5, Paint()..color = AppColors.gold);

    final ink = Paint()..color = GameColors.diePip;
    canvas.drawCircle(center.translate(0, -s * 0.08), s * 0.17, ink);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center.translate(0, s * 0.18),
          width: s * 0.14,
          height: s * 0.1,
        ),
        Radius.circular(s * 0.03),
      ),
      ink,
    );
  }

  @override
  bool shouldRepaint(HintBadgePainter old) => false;
}

/// Flat crossed marker for a decoy die: a second signal besides the tint.
class DecoyMarkerPainter extends CustomPainter {
  const DecoyMarkerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);

    canvas.drawCircle(
      center,
      s * 0.5,
      Paint()..color = GameColors.badgeFace,
    );

    final mark = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.13
      ..strokeCap = StrokeCap.round
      ..color = GameColors.badgeCross;
    canvas.drawLine(
      center + Offset(-s * 0.18, s * 0.18),
      center + Offset(s * 0.18, -s * 0.18),
      mark,
    );
  }

  @override
  bool shouldRepaint(DecoyMarkerPainter old) => false;
}
