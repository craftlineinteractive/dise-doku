import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_curves.dart';
import '../../../../core/theme/app_durations.dart';
import '../painters/board_metrics.dart';
import '../painters/dice_fx_painter.dart';

/// Squash-and-stretch bounce when a die lands on the board.
///
/// Plays once each time [trigger] changes. Owns and disposes its controller.
class DiceLandAnimation extends StatefulWidget {
  const DiceLandAnimation({
    super.key,
    required this.trigger,
    required this.size,
    required this.child,
  });

  final int trigger;
  final double size;
  final Widget child;

  @override
  State<DiceLandAnimation> createState() => _DiceLandAnimationState();
}

class _DiceLandAnimationState extends State<DiceLandAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.medium,
  );

  @override
  void didUpdateWidget(DiceLandAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger) {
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final settle = math.sin(t * math.pi) * (1 - t);
        final scaleY = 1 + settle * BoardMetrics.landSquashRatio;
        final scaleX = 1 - settle * BoardMetrics.landSquashRatio * 0.8;
        return Transform.translate(
          offset: Offset(0, -settle * widget.size * 0.06),
          child: Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.diagonal3Values(scaleX, scaleY, 1),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Short side-to-side shake for an invalid drop.
class DiceShake extends StatefulWidget {
  const DiceShake({
    super.key,
    required this.trigger,
    required this.child,
    this.amplitude,
  });

  final int trigger;
  final Widget child;

  /// Peak movement in logical pixels. Defaults to 6.
  final double? amplitude;

  @override
  State<DiceShake> createState() => _DiceShakeState();
}

class _DiceShakeState extends State<DiceShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.slow,
  );

  @override
  void didUpdateWidget(DiceShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger) {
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
    final amplitude = widget.amplitude ?? 6;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final decay = 1 - t;
        return Transform.translate(
          offset: Offset(math.sin(t * math.pi * 6) * amplitude * decay, 0),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Particle puff overlay for a cleared decoy.
class DicePoof extends StatefulWidget {
  const DicePoof({
    super.key,
    required this.trigger,
    required this.size,
    required this.child,
  });

  final int trigger;
  final double size;
  final Widget child;

  @override
  State<DicePoof> createState() => _DicePoofState();
}

class _DicePoofState extends State<DicePoof>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.slow,
  );

  @override
  void didUpdateWidget(DicePoof oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger) {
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
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => _controller.value == 0
                    ? const SizedBox.shrink()
                    : CustomPaint(painter: PoofPainter(_controller.value)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Slow idle wiggle that marks a hinted die.
class DiceWiggle extends StatefulWidget {
  const DiceWiggle({super.key, required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<DiceWiggle> createState() => _DiceWiggleState();
}

class _DiceWiggleState extends State<DiceWiggle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Created up front: an inactive wiggle still has to dispose its controller.
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.pulse,
    );
    if (widget.active) _controller.repeat();
  }

  @override
  void didUpdateWidget(DiceWiggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.active && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.rotate(
          angle:
              math.sin(_controller.value * math.pi * 2) *
              BoardMetrics.dragTiltRadians,
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// One happy pop when a level is finished: every die hops once, in place.
///
/// Plays when [trigger] changes from 0 to 1 and returns to rest when it goes
/// back to 0, so the board needs no extra state of its own.
class DiceFinishPop extends StatefulWidget {
  const DiceFinishPop({
    super.key,
    required this.trigger,
    required this.size,
    required this.child,
  });

  final int trigger;
  final double size;
  final Widget child;

  @override
  State<DiceFinishPop> createState() => _DiceFinishPopState();
}

class _DiceFinishPopState extends State<DiceFinishPop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.slow,
  );

  @override
  void didUpdateWidget(DiceFinishPop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger && widget.trigger > 0) {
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final hop = math.sin(t * math.pi);
        return Transform.translate(
          offset: Offset(0, -hop * widget.size * 0.16),
          child: Transform.scale(scale: 1 + hop * 0.10, child: child),
        );
      },
      child: widget.child,
    );
  }
}

/// Rhythmic overshoot for a button-like child. Kept here so the die and clue
/// animations use the same curve family.
Curve dicePopCurve() => AppCurves.pop;
