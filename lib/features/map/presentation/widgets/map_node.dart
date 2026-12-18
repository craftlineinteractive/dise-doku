import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/locale_override.dart';
import '../../domain/map_config.dart';
import '../../domain/map_node_state.dart';
import '../../domain/section_theme.dart';
import 'map_glyphs.dart';

/// One flat round level node with its stars, chest badge and lock.
///
/// The visual is 56 dp; the whole 64 dp box is tappable. The current node
/// gets a static ring here; the page drives the shared pulse.
class MapNode extends StatefulWidget {
  const MapNode({
    super.key,
    required this.state,
    required this.theme,
    required this.onTap,
    this.isLeaving = false,
    this.popTrigger = 0,
    this.shakeTrigger = 0,
    this.pulse = 0,
  });

  final MapNodeState state;
  final SectionTheme theme;
  final VoidCallback onTap;

  /// The avatar just hopped off this node: its stars pop in.
  final bool isLeaving;
  final int popTrigger;
  final int shakeTrigger;

  /// Shared idle pulse value 0..1.
  final double pulse;

  @override
  State<MapNode> createState() => _MapNodeState();
}

class _MapNodeState extends State<MapNode>
    with TickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  @override
  void didUpdateWidget(MapNode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.popTrigger != oldWidget.popTrigger && !widget.state.isLocked) {
      _pop.forward(from: 0);
    }
  }

  void _handleTap() {
    if (widget.state.isLocked) _shake.forward(from: 0);
    widget.onTap();
  }

  @override
  void dispose() {
    _shake.dispose();
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final theme = widget.theme;
    final fill = switch (s.status) {
      MapNodeStatus.completed => theme.nodeCompleted,
      MapNodeStatus.current => theme.nodeCurrent,
      MapNodeStatus.locked => theme.nodeLocked,
    };
    final textColor = switch (s.status) {
      MapNodeStatus.completed => theme.nodeTextCompleted,
      MapNodeStatus.current => theme.nodeTextCurrent,
      MapNodeStatus.locked => theme.nodeTextLocked,
    };
    final visual = MapConfig.nodeSize *
        (s.isCurrent ? MapConfig.nodeCurrentScale : 1.0);

    final semantic = switch (s.status) {
      MapNodeStatus.locked => context.l10n.mapNodeLocked(s.level),
      MapNodeStatus.current => context.l10n.mapNodeCurrent(s.level),
      MapNodeStatus.completed => context.l10n.mapNodeCompleted(
        s.level,
        s.stars,
      ),
    };

    return Semantics(
      button: true,
      label: semantic,
      child: ExcludeSemantics(
        child: GestureDetector(
          key: ValueKey<String>('map-node-${s.level}'),
          behavior: HitTestBehavior.opaque,
          onTap: _handleTap,
          child: AnimatedBuilder(
            animation: Listenable.merge([_shake, _pop]),
            builder: (context, child) {
              final shake = math.sin(_shake.value * math.pi * 4) *
                  (1 - _shake.value) *
                  MapConfig.nodeShakeDistance;
              final pop = _pop.isAnimating
                  ? 1 + 0.14 * math.sin(_pop.value * math.pi)
                  : 1.0;
              return Transform.translate(
                offset: Offset(shake, 0),
                child: Transform.scale(scale: pop, child: child),
              );
            },
            child: SizedBox(
              width: MapConfig.nodeTapSize,
              height: MapConfig.nodeTapSize,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  if (s.isCurrent)
                    _CurrentRing(
                      size: visual,
                      color: theme.nodeCurrent,
                      pulse: widget.pulse,
                      arrival: _pop.isAnimating ? _pop.value : 0,
                    ),
                  Container(
                    width: visual,
                    height: visual,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: fill,
                      shape: BoxShape.circle,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          '${s.level}',
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: 'LilitaOne',
                            fontSize: s.level >= 10000 ? 16 : 20,
                            height: 1.0,
                            color: textColor,
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (s.status == MapNodeStatus.locked)
                    Positioned(
                      bottom: 10,
                      child: LockGlyph(
                        size: MapConfig.lockSize,
                        color: textColor,
                      ),
                    ),
                  if (s.hasChest)
                    Positioned(
                      top: 2,
                      right: 2,
                      child: ChestGlyph(
                        size: MapConfig.chestBadgeSize,
                        baseColor: theme.gateColor,
                        accentColor: theme.gateAccent,
                      ),
                    ),
                  if (s.stars > 0 && s.status == MapNodeStatus.completed)
                    Positioned(
                      bottom: -12,
                      child: _NodeStars(stars: s.stars),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CurrentRing extends StatelessWidget {
  const _CurrentRing({
    required this.size,
    required this.color,
    required this.pulse,
    this.arrival = 0,
  });

  final double size;
  final Color color;
  final double pulse;

  /// One-time soft ring pulse after the avatar arrives (0..1).
  final double arrival;

  @override
  Widget build(BuildContext context) {
    final grow = MapConfig.pulseRingGrowth * pulse +
        (arrival > 0 ? 20 * arrival : 0);
    final alpha = arrival > 0
        ? (0.5 * (1 - arrival)).clamp(0.0, 1.0)
        : 0.34 - 0.18 * pulse;
    return Container(
      width: size + MapConfig.nodeRingWidth * 2 + grow,
      height: size + MapConfig.nodeRingWidth * 2 + grow,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: alpha),
      ),
    );
  }
}

class _NodeStars extends StatelessWidget {
  const _NodeStars({required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < MapConfig.maxStars; i++)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: MapConfig.starSpacing / 2,
            ),
            child: StarGlyph(
              size: MapConfig.starSize,
              earned: i < stars,
            ),
          ),
      ],
    );
  }
}

/// StarRating is reused in the start sheet; this helper keeps the node stars
/// tiny and flat without its entrance animation.
class StarGlyph extends StatelessWidget {
  const StarGlyph({super.key, required this.size, required this.earned});

  final double size;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _GlyphStarPainter(earned: earned),
      ),
    );
  }
}

class _GlyphStarPainter extends CustomPainter {
  const _GlyphStarPainter({required this.earned});

  final bool earned;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(s / 2, s / 2);
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? s * 0.48 : s * 0.23;
      final a = -math.pi / 2 + i * math.pi / 5;
      final p = Offset(
        center.dx + math.cos(a) * r,
        center.dy + math.sin(a) * r,
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = earned
            ? AppColors.gold
            : AppColors.navy.withValues(alpha: 0.16),
    );
  }

  @override
  bool shouldRepaint(_GlyphStarPainter old) => old.earned != earned;
}

