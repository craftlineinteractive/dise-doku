import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared_widgets/overlays/tutorial_overlay.dart';
import '../../../../shared_widgets/panels/game_panel.dart';

/// The forced tutorial of level 12.
///
/// Dims the screen, cuts a spotlight around the Clear Decoys button and shows
/// a short speech bubble. Every other input is blocked: only the spot over the
/// button takes a tap, and that tap uses the booster.
class ClearDecoysTutorial extends StatefulWidget {
  const ClearDecoysTutorial({
    super.key,
    required this.targetKey,
    required this.text,
    required this.onUse,
  });

  final GlobalKey targetKey;
  final String text;
  final VoidCallback onUse;

  @override
  State<ClearDecoysTutorial> createState() => _ClearDecoysTutorialState();
}

class _ClearDecoysTutorialState extends State<ClearDecoysTutorial> {
  Rect? _spotlight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted) return;
    final box = widget.targetKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final origin = box.localToGlobal(Offset.zero);
    setState(() => _spotlight = (origin & box.size).inflate(6));
  }

  @override
  Widget build(BuildContext context) {
    final spotlight = _spotlight;
    final size = MediaQuery.sizeOf(context);

    return Semantics(
      liveRegion: true,
      label: widget.text,
      child: Stack(
        children: [
          // The dim layer swallows every other tap.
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
            Positioned.fromRect(
              rect: spotlight,
              child: GestureDetector(
                key: const ValueKey('clear-decoys-tutorial-target'),
                behavior: HitTestBehavior.opaque,
                onTap: widget.onUse,
                child: const SizedBox.expand(),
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
                : (spotlight.top - 116).clamp(AppSpacing.xl, size.height - 140),
            child: GamePanel(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.text,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(color: AppColors.navy),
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
