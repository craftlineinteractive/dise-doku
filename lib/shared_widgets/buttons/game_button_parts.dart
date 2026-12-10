part of 'game_button.dart';

class _ButtonFace extends StatelessWidget {
  const _ButtonFace({
    required this.palette,
    required this.size,
    required this.label,
    required this.icon,
    required this.isLoading,
    required this.expand,
  });

  final _ButtonPalette palette;
  final GameButtonSize size;
  final String label;
  final AppIconType? icon;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Center(
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: _ButtonSpinner(color: palette.label),
              )
            else if (icon != null)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: AppIcon(icon!, size: size.iconSize, color: palette.label),
              ),
            Flexible(
              child: OutlinedText(
                label,
                style: size.labelStyle.copyWith(color: palette.label),
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ButtonSpinner extends StatefulWidget {
  const _ButtonSpinner({required this.color});

  final Color color;

  @override
  State<_ButtonSpinner> createState() => _ButtonSpinnerState();
}

class _ButtonSpinnerState extends State<_ButtonSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 18,
      child: RepaintBoundary(
        child: RotationTransition(
          turns: _controller,
          child: CustomPaint(painter: _SpinnerPainter(widget.color)),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide * 0.16
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: [color.withValues(alpha: 0.15), color],
      ).createShader(rect);
    canvas.drawArc(rect.deflate(2), 0, 4.6, false, paint);
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) => old.color != color;
}

class _ButtonPalette {
  const _ButtonPalette({required this.fill, required this.label});

  final Color fill;
  final Color label;
}

_ButtonPalette _paletteFor(GameButtonVariant variant, bool disabled) {
  if (disabled) {
    return const _ButtonPalette(
      fill: AppColors.cellGrey,
      label: AppColors.white,
    );
  }
  switch (variant) {
    case GameButtonVariant.primary:
      return const _ButtonPalette(
        fill: AppColors.green,
        label: AppColors.textLight,
      );
    case GameButtonVariant.secondary:
      return const _ButtonPalette(
        fill: AppColors.blue,
        label: AppColors.textLight,
      );
    case GameButtonVariant.danger:
      return const _ButtonPalette(
        fill: AppColors.red,
        label: AppColors.textLight,
      );
    case GameButtonVariant.gold:
      return const _ButtonPalette(fill: AppColors.gold, label: AppColors.navy);
    case GameButtonVariant.ghost:
      return const _ButtonPalette(
        fill: AppColors.panelGrey,
        label: AppColors.navy,
      );
  }
}
