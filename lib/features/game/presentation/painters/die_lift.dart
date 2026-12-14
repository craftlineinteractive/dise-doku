import 'dart:math' as math;

/// The numbers of a lifted die, as pure functions of the lift `t` (0 resting,
/// 1 fully lifted). A painter or widget never invents its own share.
abstract final class DieLift {
  /// Extra scale at full lift: 1 + 0.12.
  static const double scaleGain = 0.12;

  /// The die rises this share of its size at full lift.
  static const double riseRatio = 0.22;

  /// Beige side thickness of a resting die, share of the die size.
  static const double lipRestRatio = 0.035;

  /// Extra side thickness at full lift.
  static const double lipLiftGain = 0.055;

  /// Ground shadow width and height, share of the die size.
  static const double shadowWidthRatio = 0.55;
  static const double shadowHeightRatio = 0.10;

  /// Centre opacity of the ground shadow at full lift.
  static const double shadowAlpha = 0.20;

  /// How much the ground shadow shrinks while the die rests on the surface.
  static const double shadowScaleRest = 0.8;
  static const double shadowScaleLift = 1.0;

  static double _clamp(double t) => t.isNaN ? 0 : t.clamp(0.0, 1.0);

  /// Die scale for [t].
  static double scale(double t) => 1 + scaleGain * _clamp(t);

  /// Upward offset for [t], in pixels, for a die of [dieSize].
  static double offsetY(double dieSize, double t) => -riseRatio * dieSize * _clamp(t);

  /// Side lip thickness for [t], in pixels.
  static double lipHeight(double dieSize, double t) =>
      dieSize * (lipRestRatio + lipLiftGain * _clamp(t));

  /// Lip thickness as a share of the die, used inside the die painter.
  static double lipRatio(double t) => lipRestRatio + lipLiftGain * _clamp(t);

  /// Ground shadow opacity for [t].
  static double shadowOpacity(double t) => shadowAlpha * _clamp(t);

  /// Ground shadow width for a die of [dieSize].
  static double shadowWidth(double dieSize) => shadowWidthRatio * dieSize;

  /// Ground shadow height for a die of [dieSize].
  static double shadowHeight(double dieSize) => shadowHeightRatio * dieSize;

  /// Ground shadow scale for [t]: it grows a little as the die rises.
  static double shadowScale(double t) =>
      shadowScaleRest + (shadowScaleLift - shadowScaleRest) * _clamp(t);

  /// The scaleY dip of the put-down animation: about 0.94 near the end.
  static double landingSquash(double t) {
    final p = _clamp(t);
    if (p < 0.6) return 0;
    final phase = (p - 0.6) / 0.4;
    return math.sin(phase * math.pi) * 0.06;
  }
}
