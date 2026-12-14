import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_curves.dart';
import '../../../../core/theme/app_durations.dart';
import '../models/die_visual.dart';
import '../painters/die_lift.dart';
import '../painters/die_shadow_painter.dart';
import 'dice_widget.dart';

/// A die that can be picked up: it rises, grows, shows a thicker beige side
/// and casts a soft shadow that stays on the surface below it.
///
/// One animation controller is made the first time this die lifts, so a board
/// of resting dice owns none. When [fixedLift] is set the die does not
/// animate: the drag layer uses that for the die under the finger.
class LiftedDie extends StatefulWidget {
  const LiftedDie({
    super.key,
    required this.value,
    required this.size,
    this.kind = DieKind.normal,
    this.lifted = false,
    this.fixedLift,
    this.showShadow = true,
    this.landTrigger = 0,
    this.shakeTrigger = 0,
    this.poofTrigger = 0,
    this.semanticLabel,
  }) : assert(
         fixedLift == null || (fixedLift >= 0 && fixedLift <= 1),
         'fixedLift must be 0..1',
       );

  final int value;

  /// Size of the resting die face and side together.
  final double size;
  final DieKind kind;

  /// The player picked this die up: it stays lifted until this turns false.
  final bool lifted;

  /// Draw the die at this lift without a controller (drag layer).
  final double? fixedLift;

  final bool showShadow;
  final int landTrigger;
  final int shakeTrigger;
  final int poofTrigger;
  final String? semanticLabel;

  @override
  State<LiftedDie> createState() => _LiftedDieState();
}

class _LiftedDieState extends State<LiftedDie>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _lowering = false;

  @override
  void initState() {
    super.initState();
    if (widget.lifted && widget.fixedLift == null) {
      _controller = _createController()..value = 1;
    }
  }

  AnimationController _createController() {
    final controller = AnimationController(
      vsync: this,
      duration: AppDurations.liftUp,
    )..addStatusListener(_onStatus);
    return controller;
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed || status == AnimationStatus.dismissed) {
      if (mounted) setState(() => _lowering = false);
    }
  }

  /// Animates the raw controller linearly; the builder applies the ease, so an
  /// overshoot curve is not cut off by the controller's 0..1 clamp.
  void _animate({required double target, required Duration duration}) {
    final controller = _controller ??= _createController();
    setState(() => _lowering = target == 0);
    controller.animateTo(target, duration: duration);
  }

  @override
  void didUpdateWidget(LiftedDie oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.fixedLift != null) return;
    if (widget.lifted == oldWidget.lifted) return;
    if (widget.lifted) {
      _animate(target: 1, duration: AppDurations.liftUp);
    } else {
      _animate(target: 0, duration: AppDurations.liftDown);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fixed = widget.fixedLift;
    if (fixed != null) return _dieAt(fixed, 0);

    final controller = _controller;
    if (controller == null) return _dieAt(0, 0);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final raw = controller.value;
        final t = _lowering
            ? 1 - AppCurves.smooth.transform(1 - raw)
            : AppCurves.pop.transform(raw).clamp(0.0, 1.0);
        final dip = _lowering ? DieLift.landingSquash(1 - raw) : 0.0;
        return _dieAt(t, dip);
      },
    );
  }

  Widget _dieAt(double t, double squash) {
    final d = widget.size;

    final die = Transform.translate(
      offset: Offset(0, DieLift.offsetY(d, t)),
      child: Transform.scale(
        scale: DieLift.scale(t),
        child: Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.diagonal3Values(1, 1 - squash, 1),
          child: DiceWidget(
            value: widget.value,
            size: d,
            kind: widget.kind,
            tight: true,
            lift: t,
            landTrigger: widget.landTrigger,
            shakeTrigger: widget.shakeTrigger,
            poofTrigger: widget.poofTrigger,
            semanticLabel: widget.semanticLabel,
          ),
        ),
      ),
    );

    return SizedBox.square(
      dimension: d,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          if (widget.showShadow)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: GroundShadowPainter(
                      dieSize: d,
                      opacity: t,
                      scale: DieLift.shadowScale(t),
                    ),
                  ),
                ),
              ),
            ),
          die,
        ],
      ),
    );
  }
}

