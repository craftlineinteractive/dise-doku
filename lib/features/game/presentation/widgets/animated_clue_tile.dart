import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_curves.dart';
import '../../../../core/theme/app_durations.dart';
import '../../../../core/theme/line_color_palette.dart';
import '../models/clue_visual.dart';
import '../painters/clue_style.dart';
import '../painters/line_colors.dart';
import 'clue_tile.dart';

/// Animates a [ClueTile] between states: colour cross-fade, number tween,
/// check-badge pop, one-shot sparkle ring and the hidden reveal flip.
class AnimatedClueTile extends StatefulWidget {
  const AnimatedClueTile({
    super.key,
    required this.clue,
    required this.size,
    this.revealTrigger = 0,
  });

  final ClueVisual clue;
  final double size;

  /// Bump to force a reveal flip even when the state is already visible.
  final int revealTrigger;

  @override
  State<AnimatedClueTile> createState() => _AnimatedClueTileState();
}

class _AnimatedClueTileState extends State<AnimatedClueTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.dialog,
  )..addStatusListener(_onStatus);

  late ClueStyle _fromStyle;
  late ClueStyle _toStyle;
  late int _fromCurrent;
  late int _toCurrent;
  bool _flipping = false;
  bool _shaking = false;

  @override
  void initState() {
    super.initState();
    _fromStyle = _toStyle = clueStyleFor(widget.clue.state, _tone);
    _fromCurrent = _toCurrent = widget.clue.current;
  }

  LineColorTone get _tone =>
      LineColors.forClue(widget.clue.side, widget.clue.lineIndex);

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    if (_flipping || _shaking) {
      setState(() {
        _flipping = false;
        _shaking = false;
      });
    }
  }

  @override
  void didUpdateWidget(AnimatedClueTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.clue;
    final next = widget.clue;

    final becameVisible =
        old.state == ClueState.hidden && next.state != ClueState.hidden;
    if (becameVisible ||
        (next.state == ClueState.hidden && old.state != ClueState.hidden) ||
        widget.revealTrigger != oldWidget.revealTrigger) {
      _flipping = true;
    }

    if (old.state != next.state || old.current != next.current) {
      _fromStyle = _controller.isAnimating
          ? lerpClueStyle(_fromStyle, _toStyle, _controller.value)
          : clueStyleFor(old.state, _tone);
      _fromCurrent = old.current;
      _toStyle = clueStyleFor(next.state, _tone);
      _toCurrent = next.current;
      _shaking = next.state == ClueState.mismatch;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final eased = AppCurves.smooth.transform(t);
          final style = lerpClueStyle(_fromStyle, _toStyle, eased);
          final current = (_fromCurrent + (_toCurrent - _fromCurrent) * eased)
              .round();

          var badgeScale = 1.0;
          if (_toStyle.badge == ClueBadge.check) {
            final pop = ((t - 0.3) / 0.45).clamp(0.0, 1.0);
            badgeScale = pop == 0 ? 0 : AppCurves.pop.transform(pop);
          }

          final sparkle = _toStyle.badge == ClueBadge.check && t < 1 ? t : 1.0;

          return ClueTile(
            target: widget.clue.target,
            current: current,
            state: widget.clue.state,
            size: widget.size,
            side: widget.clue.side,
            lineIndex: widget.clue.lineIndex,
            style: style,
            badgeScale: badgeScale,
            sparkle: sparkle,
            flip: _flipping ? t : 0,
            shake: _shaking ? t : 0,
          );
        },
      ),
    );
  }
}
