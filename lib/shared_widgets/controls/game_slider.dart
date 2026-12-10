import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';

/// Styled slider: rounded glossy track, chunky coin-like thumb.
class GameSlider extends StatelessWidget {
  const GameSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.semanticLabel,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      slider: true,
      // Material is structural only (Slider requires the ancestor); its
      // surface stays transparent so nothing Material-looking is painted.
      child: Material(
        type: MaterialType.transparency,
        child: SliderTheme(
        data: SliderThemeData(
          trackHeight: 14,
          activeTrackColor: AppColors.green,
          inactiveTrackColor: AppColors.cellGrey,
          overlayColor: AppColors.transparent,
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 0),
          thumbShape: const _ChunkyThumb(),
          trackShape: const _RoundedTrackShape(),
          showValueIndicator: ShowValueIndicator.never,
          disabledActiveTrackColor: AppColors.disabled,
          disabledInactiveTrackColor: AppColors.panelGrey,
          disabledThumbColor: AppColors.disabled,
        ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}

class _ChunkyThumb extends SliderComponentShape {
  const _ChunkyThumb();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size(28, 28);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    const radius = 14.0;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = AppGradients.lightFace
            .createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = AppColors.white,
    );
    canvas.drawCircle(
      center,
      radius * 0.45,
      Paint()..color = AppColors.green,
    );
  }
}

class _RoundedTrackShape extends RoundedRectSliderTrackShape {
  const _RoundedTrackShape();

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 2,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final radius = Radius.circular(rect.height / 2);
    final canvas = context.canvas;

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, radius),
      Paint()..color = AppColors.cellGrey,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(rect.left, rect.top, thumbCenter.dx, rect.bottom),
        radius,
      ),
      Paint()..shader = AppGradients.greenFace.createShader(rect),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, radius),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.white,
    );
  }
}
