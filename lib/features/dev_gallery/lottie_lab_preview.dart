import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart' hide LottieCache;

import '../../shared_widgets/buttons/game_button.dart';
import '../../shared_widgets/controls/game_switch.dart';
import '../../shared_widgets/lottie/lottie_policy.dart';
import '../../shared_widgets/lottie/lottie_role.dart';

/// Preview background choices in the Lottie lab.
enum LabBackground { checker, dark, light }

const TextStyle _style = TextStyle(fontSize: 13, color: Colors.black87);

class LottieLabPreview extends ConsumerStatefulWidget {
  const LottieLabPreview({
    super.key,
    required this.role,
    required this.composition,
    required this.forceFallback,
    required this.reduceMotion,
    required this.bg,
  });

  final LottieRole role;
  final LottieComposition? composition;
  final bool forceFallback;
  final bool reduceMotion;
  final LabBackground bg;

  @override
  ConsumerState<LottieLabPreview> createState() => LottieLabPreviewState();
}

class LottieLabPreviewState extends ConsumerState<LottieLabPreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final LottiePolicy _policy;
  bool _playing = false;
  bool _holding = false;
  bool _loop = false;

  @override
  void initState() {
    super.initState();
    _loop = widget.role.isLoop;
    _policy = ref.read(lottiePolicyProvider);
    _controller = AnimationController(
      vsync: this,
      duration: _durationFor(widget.role, widget.composition),
    )..addStatusListener(_onStatus);
  }

  static Duration _durationFor(LottieRole role, LottieComposition? comp) {
    var d = comp?.duration ?? const Duration(milliseconds: 1);
    final cap = role.maxDurationMs;
    if (cap != null && d > Duration(milliseconds: cap)) {
      d = Duration(milliseconds: cap);
    }
    return d <= Duration.zero ? const Duration(milliseconds: 1) : d;
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _holding) {
      _release();
      if (mounted) setState(() => _playing = false);
    }
  }

  void _release() {
    if (!_holding) return;
    _holding = false;
    _policy.release();
  }

  bool get _hidden =>
      widget.composition == null || widget.forceFallback || widget.reduceMotion;

  void _stop() {
    _controller.stop();
    _release();
    if (mounted) setState(() => _playing = false);
  }

  void _toggle() {
    if (_playing) {
      _stop();
      return;
    }
    if (_hidden) return;
    if (!_policy.acquire()) return;
    _holding = true;
    setState(() => _playing = true);
    if (_loop) {
      _controller.repeat();
    } else {
      if (_controller.value >= 1) _controller.value = 0;
      _controller.forward();
    }
  }

  void _scrub(double value) {
    _controller.stop();
    _release();
    _controller.value = value.clamp(0.0, 1.0);
    if (mounted) setState(() => _playing = false);
  }

  @override
  void didUpdateWidget(covariant LottieLabPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.role != widget.role || oldWidget.composition != widget.composition) {
      _controller.duration = _durationFor(widget.role, widget.composition);
      _loop = widget.role.isLoop;
      if (_playing) _stop();
    } else if (_hidden && _playing) {
      _stop();
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatus);
    _release();
    _controller.dispose();
    super.dispose();
  }

  Widget _background(Widget child) {
    final decoration = switch (widget.bg) {
      LabBackground.dark => BoxDecoration(color: Colors.black87),
      LabBackground.light => BoxDecoration(color: Colors.white),
      LabBackground.checker => BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black26),
        ),
    };
    return Container(
      width: 124,
      height: 124,
      decoration: decoration,
      child: Stack(
        children: [
          if (widget.bg == LabBackground.checker)
            const Positioned.fill(
              child: CustomPaint(painter: _CheckerPainter()),
            ),
          Center(child: child),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final comp = widget.composition;
    final Widget preview;
    if (comp == null || widget.forceFallback) {
      preview = const SizedBox(
        key: ValueKey('lottie-lab-fallback-preview'),
        width: 100,
        height: 100,
        child: Center(child: Text('fallback', style: TextStyle(color: Colors.black54))),
      );
    } else if (widget.reduceMotion) {
      preview = RawLottie(
        composition: comp,
        progress: widget.role.isLoop ? 0.0 : 1.0,
        width: 110,
        height: 110,
      );
    } else {
      preview = Lottie(
        composition: comp,
        controller: _controller,
        frameRate: FrameRate.composition,
        width: 110,
        height: 110,
        addRepaintBoundary: false,
      );
    }

    final frames = math.max(1, comp == null ? 1 : comp.durationFrames.round());
    final label = widget.role.label;
    final canPlay = !_hidden && (comp != null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _background(preview),
        const SizedBox(height: 6),
        Row(
          children: [
            GameButton(
              key: ValueKey('lottie-lab-play-$label'),
              label: _playing ? 'Pause' : 'Play',
              size: GameButtonSize.small,
              onPressed: canPlay || _playing ? _toggle : null,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text('Loop', style: _style)),
            GameSwitch(
              key: ValueKey('lottie-lab-loop-$label'),
              value: _loop,
              onChanged: (v) => setState(() => _loop = v),
              label: 'Loop $label',
            ),
          ],
        ),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Material(
            color: Colors.transparent,
            child: Slider(
              key: ValueKey('lottie-lab-slider-$label'),
              value: _controller.value.clamp(0.0, 1.0),
              divisions: frames.clamp(1, 240),
              onChanged: widget.reduceMotion || comp == null ? null : _scrub,
            ),
          ),
        ),
      ],
    );
  }
}

class _CheckerPainter extends CustomPainter {
  const _CheckerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 12.0;
    final dark = Paint()..color = const Color(0xFFD9D9D9);
    for (var y = 0; y * cell < size.height; y++) {
      for (var x = 0; x * cell < size.width; x++) {
        if ((x + y).isEven) continue;
        canvas.drawRect(
          Rect.fromLTWH(x * cell, y * cell, cell, cell),
          dark,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_CheckerPainter old) => false;
}
