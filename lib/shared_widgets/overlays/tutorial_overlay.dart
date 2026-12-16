import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/feedback/ui_feedback_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_durations.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../buttons/game_button.dart';
import '../lottie/game_lottie.dart';
import '../lottie/lottie_role.dart';
import '../panels/game_panel.dart';

/// One spot in the tutorial: a widget to highlight and what to say about it.
class TutorialStep {
  const TutorialStep({required this.targetKey, required this.text});

  final GlobalKey targetKey;
  final String text;
}

/// Dims the screen, cuts a spotlight around the current target and shows a
/// speech bubble with a "Got it" button. The pointer loops `tutorial_hand`;
/// the code-drawn bobbing hand is its fallback.
class TutorialOverlay extends ConsumerStatefulWidget {
  const TutorialOverlay({
    super.key,
    required this.steps,
    required this.onDone,
  });

  final List<TutorialStep> steps;
  final VoidCallback onDone;

  @override
  ConsumerState<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends ConsumerState<TutorialOverlay> {
  int _index = 0;
  Rect? _spotlight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted || widget.steps.isEmpty) return;
    final context = widget.steps[_index].targetKey.currentContext;
    final box = context?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final origin = box.localToGlobal(Offset.zero);
    setState(() {
      _spotlight = (origin & box.size).inflate(AppSpacing.sm);
    });
  }

  void _next() {
    ref.read(uiFeedbackProvider).tap();
    if (_index + 1 >= widget.steps.length) {
      widget.onDone();
      return;
    }
    setState(() {
      _index++;
      _spotlight = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.steps.isEmpty ? null : widget.steps[_index];
    final spotlight = _spotlight;
    final size = MediaQuery.sizeOf(context);

    return Semantics(
      liveRegion: true,
      label: step?.text,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: CustomPaint(
                painter: _SpotlightPainter(spotlight: spotlight),
              ),
            ),
          ),
          if (spotlight != null)
            Positioned(
              left: spotlight.center.dx - 22,
              top: spotlight.bottom - 6,
              child: const TutorialHandPointer(size: 44),
            ),
          Positioned(
            left: AppSpacing.xl,
            right: AppSpacing.xl,
            top: spotlight == null
                ? size.height * 0.4
                : (spotlight.bottom + 56).clamp(0.0, size.height - 200),
            child: GamePanel(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    step?.text ?? '',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(color: AppColors.navy),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  GameButton(
                    label: _index + 1 >= widget.steps.length
                        ? 'Got it'
                        : 'Next',
                    expand: true,
                    onPressed: _next,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  const _SpotlightPainter({required this.spotlight});

  final Rect? spotlight;

  @override
  void paint(Canvas canvas, Size size) {
    final screen = Offset.zero & size;
    final hole = spotlight;
    final path = Path()..addRect(screen);

    if (hole != null) {
      path.addRRect(
        RRect.fromRectAndRadius(hole, const Radius.circular(AppRadii.cell)),
      );
      path.fillType = PathFillType.evenOdd;
    }

    canvas.drawPath(path, Paint()..color = AppColors.barrier);
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) => old.spotlight != spotlight;
}

/// The tutorial pointer: `tutorial_hand` loops at the spotlight target.
/// The code-drawn bobbing hand is the fallback. Never takes input.
class TutorialHandPointer extends StatelessWidget {
  const TutorialHandPointer({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return GameLottie(
      key: const ValueKey('tutorial-hand'),
      role: LottieRole.tutorialHand,
      width: size,
      height: size,
      fallbackBuilder: (_) => _BobbingHand(size: size),
    );
  }
}

/// Code-drawn pointing hand, bobbing up and down.
class _BobbingHand extends StatefulWidget {
  const _BobbingHand({required this.size});

  final double size;

  @override
  State<_BobbingHand> createState() => _BobbingHandState();
}

class _BobbingHandState extends State<_BobbingHand>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.pulse,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.translate(
          offset: Offset(
            0,
            math.sin(_controller.value * math.pi) * -8,
          ),
          child: child,
        ),
        child: SizedBox.square(
          dimension: widget.size,
          child: CustomPaint(painter: const _HandPainter()),
        ),
      ),
    );
  }
}

class _HandPainter extends CustomPainter {
  const _HandPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final fill = Paint()..color = AppColors.cream;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.08
      ..strokeJoin = StrokeJoin.round
      ..color = AppColors.navy;

    final palm = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.22, s * 0.45, s * 0.46, s * 0.4),
      Radius.circular(s * 0.12),
    );
    final finger = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.42, s * 0.12, s * 0.18, s * 0.46),
      Radius.circular(s * 0.09),
    );

    canvas.drawRRect(palm, fill);
    canvas.drawRRect(finger, fill);
    canvas.drawRRect(palm, line);
    canvas.drawRRect(finger, line);
  }

  @override
  bool shouldRepaint(_HandPainter old) => false;
}
