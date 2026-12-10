import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_curves.dart';
import '../../core/theme/app_spacing.dart';

/// 0–3 star rating. Earned stars pop in one after another.
class StarRating extends StatefulWidget {
  const StarRating({
    super.key,
    required this.value,
    this.max = 3,
    this.size = 34,
  });

  final int value;
  final int max;
  final double size;

  @override
  State<StarRating> createState() => _StarRatingState();
}

class _StarRatingState extends State<StarRating>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void didUpdateWidget(StarRating oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${widget.value} of ${widget.max} stars',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.max; i++)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                ),
                child: _AnimatedStar(
                  animation: _controller,
                  index: i,
                  size: widget.size,
                  earned: i < widget.value,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedStar extends StatelessWidget {
  const _AnimatedStar({
    required this.animation,
    required this.index,
    required this.size,
    required this.earned,
  });

  final Animation<double> animation;
  final int index;
  final double size;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final start = (index * 0.18).clamp(0.0, 0.6);
    final interval = CurvedAnimation(
      parent: animation,
      curve: Interval(start, 1, curve: AppCurves.pop),
    );

    if (!earned) {
      return SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: const _StarPainter(earned: false)),
      );
    }

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: interval,
        builder: (context, child) => Transform.scale(
          scale: interval.value,
          child: child,
        ),
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(painter: const _StarPainter(earned: true)),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter({required this.earned});

  final bool earned;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(s / 2, s / 2);
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? s * 0.48 : s * 0.23;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final p = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();

    if (earned) {
      canvas.drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.goldLight, AppColors.gold],
          ).createShader(Offset.zero & size),
      );
    } else {
      canvas.drawPath(path, Paint()..color = AppColors.cellGrey);
    }

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.08
        ..strokeJoin = StrokeJoin.round
        ..color = earned ? AppColors.goldLip : AppColors.disabled,
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.earned != earned;
}
