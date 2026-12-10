import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_durations.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../icons/heart_shape.dart';

/// Lets the game trigger heart animations from outside (e.g. after a purchase
/// or a lost life) without rebuilding the indicator.
class HeartIndicatorController {
  final ValueNotifier<int> _pulse = ValueNotifier<int>(0);
  final ValueNotifier<int> _break = ValueNotifier<int>(0);

  void pulse() => _pulse.value++;
  void breakHeart() => _break.value++;

  void dispose() {
    _pulse.dispose();
    _break.dispose();
  }
}

/// Heart + count pill, with optional countdown text underneath.
class HeartIndicator extends StatefulWidget {
  const HeartIndicator({
    super.key,
    required this.count,
    this.max = 5,
    this.timerText,
    this.controller,
    this.size = 26,
  });

  final int count;
  final int max;
  final String? timerText;
  final HeartIndicatorController? controller;
  final double size;

  @override
  State<HeartIndicator> createState() => _HeartIndicatorState();
}

class _HeartIndicatorState extends State<HeartIndicator>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: AppDurations.pulse,
  );
  late final AnimationController _breakController = AnimationController(
    vsync: this,
    duration: AppDurations.slow,
  );

  @override
  void initState() {
    super.initState();
    widget.controller?._pulse.addListener(_onPulse);
    widget.controller?._break.addListener(_onBreak);
  }

  @override
  void didUpdateWidget(HeartIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._pulse.removeListener(_onPulse);
      oldWidget.controller?._break.removeListener(_onBreak);
      widget.controller?._pulse.addListener(_onPulse);
      widget.controller?._break.addListener(_onBreak);
    }
  }

  void _onPulse() => _pulseController.forward(from: 0);
  void _onBreak() => _breakController.forward(from: 0);

  @override
  void dispose() {
    widget.controller?._pulse.removeListener(_onPulse);
    widget.controller?._break.removeListener(_onBreak);
    _pulseController.dispose();
    _breakController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${widget.count} of ${widget.max} hearts',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _AnimatedHeart(
                  pulse: _pulseController,
                  shake: _breakController,
                  size: widget.size,
                  empty: widget.count <= 0,
                ),
                const SizedBox(width: AppSpacing.sm),
                _CountPill(
                  text: '${widget.count}/${widget.max}',
                  filled: widget.count > 0,
                ),
              ],
            ),
            if (widget.timerText != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                widget.timerText!,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.navy.withValues(alpha: 0.75),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnimatedHeart extends StatelessWidget {
  const _AnimatedHeart({
    required this.pulse,
    required this.shake,
    required this.size,
    required this.empty,
  });

  final AnimationController pulse;
  final AnimationController shake;
  final double size;
  final bool empty;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([pulse, shake]),
        builder: (context, child) {
          final t = pulse.value;
          final scale = 1 + math.sin(t * math.pi) * 0.22;
          final shakeX = math.sin(shake.value * math.pi * 6) *
              (1 - shake.value) *
              4;
          return Transform.translate(
            offset: Offset(shakeX, 0),
            child: Transform.scale(scale: scale, child: child),
          );
        },
        child: HeartShape(size: size, filled: !empty),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.text, required this.filled});

  final String text;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        gradient: filled
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.navyLight, AppColors.navy],
              )
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.panelGrey, AppColors.cellGrey],
              ),
        borderRadius: AppRadii.pillAll,
        border: Border.all(color: AppColors.white, width: 2),
      ),
      child: Text(
        text,
        style: AppTextStyles.numberSmall.copyWith(
          color: filled ? AppColors.textLight : AppColors.navy,
        ),
      ),
    );
  }
}
