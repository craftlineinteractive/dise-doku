part of 'clue_tile.dart';

class _ClueNumbers extends StatelessWidget {
  const _ClueNumbers({
    required this.target,
    required this.current,
    required this.size,
    required this.style,
  });

  final int target;
  final int current;
  final double size;
  final ClueStyle style;

  @override
  Widget build(BuildContext context) {
    final showsCurrent = current > 0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size * 0.06),
      // Scales down instead of overflowing: tiles are tiny at 7x7 and can
      // carry a 1.5x system text scale.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$target',
              maxLines: 1,
              style: AppTextStyles.number.copyWith(
                fontSize: size * BoardMetrics.clueTargetRatio,
                height: 1.15,
                color: style.textColor,
              ),
            ),
            if (showsCurrent)
              Padding(
                padding: EdgeInsets.only(top: size * 0.02),
                child: Text(
                  '$current',
                  maxLines: 1,
                  style: AppTextStyles.numberSmall.copyWith(
                    fontSize: size * BoardMetrics.clueCurrentRatio,
                    height: 1.15,
                    color: style.textColor.withValues(alpha: 0.85),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Hidden clue: a "?" with a slow shimmer band across the face, and a small
/// dot in the colour of the line it hides.
class _HiddenFace extends StatefulWidget {
  const _HiddenFace({required this.size, required this.color, this.dot});

  final double size;
  final Color color;
  final Color? dot;

  @override
  State<_HiddenFace> createState() => _HiddenFaceState();
}

class _HiddenFaceState extends State<_HiddenFace>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.shimmer,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Stack(
          alignment: Alignment.center,
          children: [
            child!,
            if (widget.dot != null)
              Positioned(
                top: widget.size * 0.12,
                left: widget.size * 0.12,
                child: SizedBox.square(
                  dimension: widget.size * 0.16,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: widget.dot,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            Positioned.fill(
              child: IgnorePointer(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(widget.size * 0.18),
                  child: CustomPaint(
                    painter: _ShimmerPainter(_controller.value),
                  ),
                ),
              ),
            ),
          ],
        ),
        child: Text(
          '?',
          maxLines: 1,
          style: AppTextStyles.number.copyWith(
            fontSize: widget.size * 0.5,
            height: 1.15,
            color: widget.color.withValues(alpha: 0.9),
          ),
        ),
      ),
    );
  }
}

class _ShimmerPainter extends CustomPainter {
  const _ShimmerPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final bandWidth = size.width * 0.5;
    final x = -bandWidth + (size.width + bandWidth * 2) * progress;
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0x00FFFFFF),
          const Color(0x47FFFFFF),
          const Color(0x00FFFFFF),
        ],
      ).createShader(Rect.fromLTWH(x, 0, bandWidth, size.height));
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(_ShimmerPainter old) => old.progress != progress;
}
