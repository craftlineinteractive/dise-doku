import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Flat slider: solid rounded track, plain round thumb. No gloss, no border.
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
            trackHeight: 12,
            activeTrackColor: AppColors.green,
            inactiveTrackColor: AppColors.navy.withValues(alpha: 0.15),
            overlayColor: AppColors.transparent,
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 0),
            thumbShape: const _FlatThumb(),
            trackShape: const RoundedRectSliderTrackShape(),
            showValueIndicator: ShowValueIndicator.never,
            disabledActiveTrackColor: AppColors.disabled,
            disabledInactiveTrackColor: AppColors.panelGrey,
            disabledThumbColor: AppColors.cellGrey,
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

class _FlatThumb extends SliderComponentShape {
  const _FlatThumb();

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
    final enabled = enableAnimation.value > 0;
    canvas.drawCircle(
      center,
      14,
      Paint()..color = enabled ? AppColors.cream : AppColors.cellGrey,
    );
    canvas.drawCircle(
      center,
      7,
      Paint()..color = enabled ? AppColors.green : AppColors.disabled,
    );
  }
}
