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
            OutlinedText(
              '$target',
              style: AppTextStyles.number.copyWith(
                fontSize: size * BoardMetrics.clueTargetRatio,
                height: 1.15,
                color: style.textColor,
              ),
              strokeColor: style.lip,
              strokeWidth: size * 0.045,
              shadowColor: style.lip.withValues(alpha: 0.5),
              shadowOffset: Offset(0, size * 0.025),
              maxLines: 1,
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
                    color: style.textColor.withValues(alpha: 0.92),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Hidden clue: a "?" with a slow shimmer band across the face.
class _HiddenFace extends StatefulWidget {
  const _HiddenFace({required this.size, required this.color});

  final double size;
  final Color color;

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
        child: OutlinedText(
          '?',
          style: AppTextStyles.number.copyWith(
            fontSize: widget.size * 0.5,
            height: 1.15,
            color: widget.color.withValues(alpha: 0.92),
          ),
          strokeColor: AppColors.navy.withValues(alpha: 0.35),
          strokeWidth: widget.size * 0.03,
          maxLines: 1,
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
    final bandWidth = size.width * BoardMetrics.shimmerRatio;
    final x = -bandWidth + (size.width + bandWidth * 2) * progress;
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          AppColors.transparent,
          AppColors.white.withValues(alpha: 0.28),
          AppColors.transparent,
        ],
      ).createShader(Rect.fromLTWH(x, 0, bandWidth, size.height));
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShimmerPainter old) => old.progress != progress;
}
