import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/theme/app_curves.dart';
import '../../core/theme/app_durations.dart';

/// Slide + fade + pop entrance, delayed by [index].
///
/// Pass `animate: false` (from the reduce-motion setting) and the child is
/// rendered immediately with no motion at all.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    this.index = 0,
    this.animate = true,
    this.delayPerItem = const Duration(milliseconds: 60),
    this.child,
  });

  final int index;
  final bool animate;
  final Duration delayPerItem;
  final Widget? child;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.slow,
  );
  Timer? _delay;

  @override
  void initState() {
    super.initState();
    if (!widget.animate) {
      _controller.value = 1;
      return;
    }
    _delay = Timer(widget.delayPerItem * widget.index, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child ?? const SizedBox.shrink();
    if (!widget.animate) return child;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final fade = CurvedAnimation(
          parent: _controller,
          curve: AppCurves.smooth,
        ).value;
        final scale = Tween<double>(begin: 0.92, end: 1).animate(
          CurvedAnimation(parent: _controller, curve: AppCurves.pop),
        ).value;
        return Opacity(
          opacity: fade,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - fade)),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: child,
    );
  }
}
