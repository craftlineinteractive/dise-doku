import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_durations.dart';
import '../models/board_visual.dart';
import '../painters/board_metrics.dart';
import '../painters/cell_painter.dart';
import 'dice_widget.dart';

/// One grid slot: either a hole (nothing drawn) or an inset cell that can hold
/// a die, glow as a drop target, or pulse as a hint.
class BoardCell extends StatefulWidget {
  const BoardCell({
    super.key,
    required this.cell,
    required this.size,
    this.onTap,
    this.onHoverChanged,
    this.invalidHighlight = false,
    this.lifted = false,
    this.landTrigger = 0,
    this.shakeTrigger = 0,
    this.rowTint,
    this.columnColor,
  });

  final BoardCellVisual cell;
  final double size;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onHoverChanged;

  /// Red glow when a die may not be dropped here.
  final bool invalidHighlight;

  /// The player picked this cell's die up, ready to move it.
  final bool lifted;

  final int landTrigger;
  final int shakeTrigger;

  /// Soft fill of the row clue that watches this cell, or null.
  final Color? rowTint;

  /// Colour of the column clue that watches this cell, drawn as a top bar.
  final Color? columnColor;

  @override
  State<BoardCell> createState() => _BoardCellState();
}

class _BoardCellState extends State<BoardCell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hintController = AnimationController(
    vsync: this,
    duration: AppDurations.pulse,
  );

  @override
  void initState() {
    super.initState();
    if (widget.cell.isHint) _hintController.repeat();
  }

  @override
  void didUpdateWidget(BoardCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.cell.isHint && !_hintController.isAnimating) {
      _hintController.repeat();
    } else if (!widget.cell.isHint && _hintController.isAnimating) {
      _hintController.stop();
      _hintController.value = 0;
    }
  }

  @override
  void dispose() {
    _hintController.dispose();
    super.dispose();
  }

  String get _semanticsLabel {
    final cell = widget.cell;
    final row = cell.row + 1;
    final col = cell.col + 1;
    final die = cell.die;
    if (die == null) return 'Row $row, column $col, empty';
    if (die.isLocked) return 'Row $row, column $col, die ${die.value}, locked';
    return 'Row $row, column $col, die ${die.value}';
  }

  @override
  Widget build(BuildContext context) {
    final cell = widget.cell;
    if (cell.isHole) {
      return SizedBox.square(dimension: widget.size);
    }

    final state = cellStateFor(
      isHole: false,
      die: cell.die,
      isHighlighted: cell.isHighlighted,
      isHint: cell.isHint,
      invalidHighlight: widget.invalidHighlight,
    );

    final die = cell.die;
    final dieSize = widget.size * (1 - 2 * BoardMetrics.dieInsetRatio);

    return Semantics(
      label: _semanticsLabel,
      button: widget.onTap != null && (cell.isEmpty || die != null),
      child: ExcludeSemantics(
        child: MouseRegion(
          cursor: cell.isEmpty ? SystemMouseCursors.click : MouseCursor.defer,
          onEnter: (_) => widget.onHoverChanged?.call(true),
          onExit: (_) => widget.onHoverChanged?.call(false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: SizedBox.square(
              dimension: widget.size,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _hintController,
                        builder: (context, _) => CustomPaint(
                          painter: CellPainter(
                            state: state,
                            pulse: pulseWave(_hintController.value),
                            fill: widget.rowTint,
                            bar: widget.columnColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (die != null)
                    DiceWidget(
                      value: die.value,
                      size: dieSize,
                      kind: die.kind,
                      lifted: widget.lifted,
                      landTrigger: widget.landTrigger,
                      shakeTrigger: widget.shakeTrigger,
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
