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
    final content = Row(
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
            strokeColor: palette.stroke,
            strokeWidth: 3.5,
            shadowColor: palette.stroke.withValues(alpha: 0.45),
            maxLines: 1,
          ),
        ),
      ],
    );

    return ChunkyFace(
      gradient: palette.face,
      borderColor: palette.stroke,
      radius: AppRadii.buttonAll,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Center(child: content),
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
  const _ButtonPalette({
    required this.face,
    required this.lip,
    required this.label,
    required this.stroke,
  });

  final Gradient face;
  final Color lip;
  final Color label;
  final Color stroke;
}

_ButtonPalette _paletteFor(GameButtonVariant variant, bool disabled) {
  if (disabled) {
    return const _ButtonPalette(
      face: AppGradients.disabledFace,
      lip: AppColors.cellGrey,
      label: AppColors.textLight,
      stroke: AppColors.disabled,
    );
  }
  switch (variant) {
    case GameButtonVariant.primary:
      return const _ButtonPalette(
        face: AppGradients.greenFace,
        lip: AppColors.greenLip,
        label: AppColors.textLight,
        stroke: AppColors.greenLip,
      );
    case GameButtonVariant.secondary:
      return const _ButtonPalette(
        face: AppGradients.blueFace,
        lip: AppColors.blueLip,
        label: AppColors.textLight,
        stroke: AppColors.blueLip,
      );
    case GameButtonVariant.danger:
      return const _ButtonPalette(
        face: AppGradients.redFace,
        lip: AppColors.redLip,
        label: AppColors.textLight,
        stroke: AppColors.redLip,
      );
    case GameButtonVariant.gold:
      return const _ButtonPalette(
        face: AppGradients.goldFace,
        lip: AppColors.goldLip,
        label: AppColors.textLight,
        stroke: AppColors.navy,
      );
    case GameButtonVariant.ghost:
      return const _ButtonPalette(
        face: AppGradients.greyFace,
        lip: AppColors.cellGrey,
        label: AppColors.navy,
        stroke: AppColors.white,
      );
  }
}
