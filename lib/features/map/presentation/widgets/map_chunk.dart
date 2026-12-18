import 'package:flutter/widgets.dart';

import '../../../profile/domain/player_profile.dart';
import '../../domain/lucky_spots.dart';
import '../../domain/map_config.dart';
import '../../domain/map_node_state.dart';
import '../../domain/path_geometry.dart';
import '../../domain/section_theme.dart';
import 'lucky_spot_widget.dart';
import 'map_background_painter.dart';
import 'map_node.dart';
import 'map_path_painter.dart';
import 'section_gate.dart';

/// One chunk of 10 levels: background slice, decor, path slice, gate halves
/// and the 10 nodes. Each chunk is its own repaint boundary.
class MapChunk extends StatelessWidget {
  const MapChunk({
    super.key,
    required this.chunkIndex,
    required this.width,
    required this.theme,
    required this.profile,
    required this.pulse,
    required this.onNodeTap,
    this.gateOpen = 0,
    this.unlockSection,
    this.leavingLevel,
    this.popTrigger = 0,
    this.currentPopTrigger = 0,
    this.shakeTrigger = 0,
    this.onLuckyTap,
    this.collectedSpotId,
    this.luckySeq = 0,
    this.showGeometry = false,
    this.extra = const [],
  });

  final int chunkIndex;
  final double width;
  final SectionTheme theme;
  final PlayerProfile profile;

  /// Shared idle pulse value 0..1.
  final double pulse;
  final void Function(int level, MapNodeState state) onNodeTap;

  /// Gate opening progress for the unlock moment.
  final double gateOpen;

  /// Section whose gate is opening, or null.
  final int? unlockSection;
  final int? leavingLevel;
  final int popTrigger;
  final int currentPopTrigger;
  final int shakeTrigger;
  final void Function(LuckySpot spot)? onLuckyTap;
  final String? collectedSpotId;
  final int luckySeq;
  final bool showGeometry;

  /// Extra overlays positioned in chunk coordinates.
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) {
    final bounds = PathGeometry.chunkBounds(chunkIndex);
    final current = profile.currentLevel.clamp(1, MapConfig.totalLevels);

    final gates = <Widget>[];
    // End of a section: the gate at the top edge of this chunk.
    if (chunkIndex % MapConfig.chunksPerSection ==
            MapConfig.chunksPerSection - 1 &&
        chunkIndex < MapConfig.chunkCount - 1) {
      final nextSection = (chunkIndex + 1) ~/ MapConfig.chunksPerSection + 1;
      final boundary = PathGeometry.segmentPoint(
        bounds.lastLevel,
        0.5,
        width,
      );
      gates.add(
        Positioned(
          left: boundary.dx - MapConfig.gateWidth / 2,
          top: -MapConfig.gateHeight / 2,
          child: SectionGate(
            key: ValueKey<String>('map-gate-$nextSection'),
            section: nextSection,
            theme: theme,
            openProgress: unlockSection == nextSection ? gateOpen : 0,
          ),
        ),
      );
    }
    // Start of a section (not section 1): the gate at the bottom edge.
    if (chunkIndex % MapConfig.chunksPerSection == 0 && chunkIndex > 0) {
      final section = chunkIndex ~/ MapConfig.chunksPerSection + 1;
      final boundary = PathGeometry.segmentPoint(
        bounds.firstLevel - 1,
        0.5,
        width,
      );
      gates.add(
        Positioned(
          left: boundary.dx - MapConfig.gateWidth / 2,
          top: MapConfig.chunkHeight - MapConfig.gateHeight / 2,
          child: SectionGate(
            key: ValueKey<String>('map-gate-start-$section'),
            section: section,
            theme: theme,
            openProgress: unlockSection == section ? gateOpen : 0,
          ),
        ),
      );
    }

    final nodes = <Widget>[];
    for (var k = 0; k < MapConfig.levelsPerChunk; k++) {
      final level = bounds.firstLevel + k;
      if (level > MapConfig.totalLevels) break;
      final state = nodeStateFor(level, profile);
      final x = PathGeometry.nodeX(level, width);
      final y = PathGeometry.chunkLocalY(level);
      nodes.add(
        Positioned(
          left: x - MapConfig.nodeTapSize / 2,
          top: y - MapConfig.nodeTapSize / 2,
          child: MapNode(
            key: ValueKey<String>('map-node-widget-$level'),
            state: state,
            theme: theme,
            onTap: () => onNodeTap(level, state),
            isLeaving: leavingLevel == level,
            popTrigger: leavingLevel == level
                ? popTrigger
                : (state.isCurrent ? currentPopTrigger : 0),
            shakeTrigger: shakeTrigger,
            pulse: pulse,
          ),
        ),
      );
    }

    final luckyWidgets = <Widget>[];
    if (onLuckyTap != null) {
      final section = chunkIndex ~/ MapConfig.chunksPerSection + 1;
      for (final spot in LuckySpots.spotsForSection(section)) {
        if (spot.levelBefore < bounds.firstLevel ||
            spot.levelBefore > bounds.lastLevel) {
          continue;
        }
        if (!spot.isUnlockedAt(profile.currentLevel)) continue;
        final point = PathGeometry.segmentPoint(
          spot.levelBefore,
          0.5,
          width,
        );
        final found = profile.luckySpotsFound.contains(spot.id);
        final localY = bounds.yTop - point.dy;
        luckyWidgets.add(
          Positioned(
            left: point.dx - LuckySpotWidget.tapSize / 2,
            top: localY - LuckySpotWidget.tapSize / 2,
            child: LuckySpotWidget(
              key: ValueKey<String>('map-lucky-${spot.id}'),
              found: found,
              collectTrigger:
                  collectedSpotId == spot.id ? luckySeq : 0,
              onTap: () => onLuckyTap!(spot),
            ),
          ),
        );
      }
    }

    return RepaintBoundary(
      child: SizedBox(
        height: MapConfig.chunkHeight,
        width: width,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: MapBackgroundPainter(
                    chunkIndex: chunkIndex,
                    theme: theme,
                    width: width,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: MapPathPainter(
                    chunkIndex: chunkIndex,
                    width: width,
                    theme: theme,
                    currentLevel: current,
                  ),
                ),
              ),
            ),
            ...gates,
            ...nodes,
            ...luckyWidgets,
            if (showGeometry)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _MapGeometryPainter(chunkIndex, width),
                  ),
                ),
              ),
            ...extra,
          ],
        ),
      ),
    );
  }
}

/// Debug-only overlay: node tap circles, path sample points and the side
/// decoration lanes.
class _MapGeometryPainter extends CustomPainter {
  const _MapGeometryPainter(this.chunkIndex, this.width);
  final int chunkIndex;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = PathGeometry.chunkBounds(chunkIndex);
    final lanePaint = Paint()..color = const Color(0x1AFF8800);
    for (final left in [width * 0.16, width * 0.58]) {
      canvas.drawRect(
        Rect.fromLTWH(left, 0, width * 0.26, size.height),
        lanePaint,
      );
    }
    final circle = Paint()
      ..color = const Color(0xCCFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final dot = Paint()..color = const Color(0xCC00AAFF);
    for (var k = 0; k < MapConfig.levelsPerChunk; k++) {
      final level = bounds.firstLevel + k;
      if (level > MapConfig.totalLevels) break;
      final cx = PathGeometry.nodeX(level, width);
      final cy = PathGeometry.chunkLocalY(level);
      canvas.drawCircle(
        Offset(cx, cy),
        MapConfig.nodeTapSize / 2,
        circle,
      );
      if (level < bounds.lastLevel) {
        for (final t in const [0.25, 0.5, 0.75]) {
          final p = PathGeometry.segmentPoint(level, t, width);
          canvas.drawCircle(Offset(p.dx, bounds.yTop - p.dy), 3, dot);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_MapGeometryPainter old) =>
      old.chunkIndex != chunkIndex || old.width != width;
}

