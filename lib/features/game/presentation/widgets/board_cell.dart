import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_durations.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../l10n/locale_override.dart';
import '../models/board_visual.dart';
import '../painters/cell_painter.dart';
import '../painters/board_metrics.dart';
import 'dice_animations.dart';
import 'lifted_die.dart';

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
    this.hideDie = false,
    this.onDiePanStart,
    this.onDiePanUpdate,
    this.onDiePanEnd,
    this.landTrigger = 0,
    this.shakeTrigger = 0,
    this.finishTrigger = 0,
  });

  final BoardCellVisual cell;
  final double size;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onHoverChanged;

  /// Red glow when a die may not be dropped here.
  final bool invalidHighlight;

  /// The player picked this cell's die up, ready to move it.
  final bool lifted;

  /// The die is under the finger in the drag layer, so the well shows empty.
  final bool hideDie;

  /// A pan started on the die: the drag layer takes it from here.
  final void Function(Offset global)? onDiePanStart;
  final void Function(Offset global)? onDiePanUpdate;
  final VoidCallback? onDiePanEnd;

  final int landTrigger;
  final int shakeTrigger;

  /// Bumped when the level is finished; every die hops once.
  final int finishTrigger;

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

  String _semanticsLabel(AppLocalizations l10n) {
    final cell = widget.cell;
    final row = cell.row + 1;
    final col = cell.col + 1;
    final die = cell.die;
    if (die == null) return l10n.boardCellEmpty(row, col);
    if (die.isLocked) return l10n.boardCellDieLocked(row, col, die.value);
    return l10n.boardCellDie(row, col, die.value);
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
    // The die sits inside the well with an even rim of floor on all sides.
    final dieSize = BoardMetrics.dieInCell(widget.size);
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Semantics(
      label: _semanticsLabel(context.l10n),
      button: widget.onTap != null && (cell.isEmpty || die != null),
      child: ExcludeSemantics(
        child: MouseRegion(
          cursor: cell.isEmpty ? SystemMouseCursors.click : MouseCursor.defer,
          onEnter: (_) => widget.onHoverChanged?.call(true),
          onExit: (_) => widget.onHoverChanged?.call(false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            onPanStart: widget.onDiePanStart == null
                ? null
                : (details) => widget.onDiePanStart!(details.globalPosition),
            onPanUpdate: widget.onDiePanUpdate == null
                ? null
                : (details) => widget.onDiePanUpdate!(details.globalPosition),
            onPanEnd: widget.onDiePanEnd == null
                ? null
                : (_) => widget.onDiePanEnd!(),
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
                            devicePixelRatio: dpr,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // A lifted die leaves its well: the floor shows until the
                  // die is placed again. A dragged die shows only the well.
                  if (die != null && !widget.hideDie)
                    DiceFinishPop(
                      trigger: widget.finishTrigger,
                      size: dieSize,
                      child: LiftedDie(
                        value: die.value,
                        size: dieSize,
                        kind: die.kind,
                        lifted: widget.lifted,
                        landTrigger: widget.landTrigger,
                        shakeTrigger: widget.shakeTrigger,
                      ),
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
