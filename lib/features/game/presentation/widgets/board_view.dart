import 'package:flutter/widgets.dart';

import '../models/board_visual.dart';
import '../models/clue_visual.dart';
import '../painters/board_metrics.dart';
import '../painters/board_sizing.dart';
import 'board_cell.dart';
import 'board_geometry.dart';
import 'cell_drop_target.dart';
import 'clue_tile.dart';

/// Places a [BoardVisual] in the gutter ring of clue tiles.
///
/// The cell size is solved from the available width and height, so a 3x3 and a
/// 7x7 board both fit a 360x640 phone with square cells and equal gaps. Cells
/// are absolutely positioned, which keeps staggered boards (holes) simple.
class BoardView extends StatefulWidget {
  const BoardView({
    super.key,
    required this.board,
    this.onCellTap,
    this.onCellHovered,
    this.landTrigger = 0,
    this.placedCell,
    this.heldCell,
    this.invalidCell,
    this.shakeTrigger = 0,
    this.revealTrigger = 0,
    this.onGeometry,
    this.onCellDragStart,
    this.onCellDragUpdate,
    this.onCellDragEnd,
    this.dragPoint,
    this.draggedOutCell,
    this.finishTrigger = 0,
  });

  final BoardVisual board;

  /// No-op today; wired to the demo controller in the preview screen.
  final void Function(int row, int col)? onCellTap;
  final void Function(int row, int col, bool hovered)? onCellHovered;

  /// Bumped after a placement; only [placedCell] plays the land animation.
  final int landTrigger;
  final (int row, int col)? placedCell;

  /// Die the player picked up to move; it grows and casts a shadow.
  final (int row, int col)? heldCell;

  final (int row, int col)? invalidCell;

  /// Bumped after a refused action; only [invalidCell] shakes.
  final int shakeTrigger;

  /// Bump to make hidden clue tiles flip over.
  final int revealTrigger;

  /// Reports where the cells sit, once per layout, for the drag layer.
  final void Function(BoardGeometry geometry)? onGeometry;

  /// A pan started on a board die. The page owns the floating die.
  final void Function(int row, int col, Offset global)? onCellDragStart;
  final void Function(Offset global)? onCellDragUpdate;
  final VoidCallback? onCellDragEnd;

  /// The finger during a drag, in global coordinates.
  final Offset? dragPoint;

  /// Cell whose die is under the finger; it shows an empty well.
  final (int, int)? draggedOutCell;

  /// Bumped when the level is won: every die hops once.
  final int finishTrigger;

  @override
  State<BoardView> createState() => _BoardViewState();
}

class _BoardViewState extends State<BoardView> {
  (int, int)? _hovered;
  final GlobalKey _contentKey = GlobalKey(debugLabel: 'board-content');

  @override
  Widget build(BuildContext context) {
    final board = widget.board;

    return LayoutBuilder(
      builder: (context, constraints) {
        final hasTop = board.hasCluesOn(ClueSide.top);
        final hasBottom = board.hasCluesOn(ClueSide.bottom);
        final hasLeft = board.hasCluesOn(ClueSide.left);
        final hasRight = board.hasCluesOn(ClueSide.right);

        final columns = board.cols + (hasLeft ? 1 : 0) + (hasRight ? 1 : 0);
        final rows = board.rows + (hasTop ? 1 : 0) + (hasBottom ? 1 : 0);

        final maxWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : 360.0;
        final maxHeight = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : maxWidth;

        final dpr = MediaQuery.devicePixelRatioOf(context);
        final cell = BoardSizing.cellFor(
          width: maxWidth,
          height: maxHeight,
          rows: rows,
          cols: columns,
          devicePixelRatio: dpr,
        );
        final gap = BoardSizing.snap(cell * BoardMetrics.gapRatio, dpr);
        final colOffset = hasLeft ? 1 : 0;
        final rowOffset = hasTop ? 1 : 0;

        final contentWidth = columns * cell + (columns - 1) * gap;
        final contentHeight = rows * cell + (rows - 1) * gap;

        double x(int col) => col * (cell + gap);
        double y(int row) => row * (cell + gap);

        final children = <Widget>[];

        // A cell draws only when a clue is on its row or its column. Every
        // other slot stays empty, so holes and dead cells show only the sky.
        final cluedRows = <int>{};
        final cluedCols = <int>{};
        for (final clue in board.clues) {
          switch (clue.side) {
            case ClueSide.left || ClueSide.right:
              cluedRows.add(clue.lineIndex);
            case ClueSide.top || ClueSide.bottom:
              cluedCols.add(clue.lineIndex);
          }
        }

        // The drag layer needs the real cell positions: report them once the
        // board is laid out.
        final onGeometry = widget.onGeometry;
        if (onGeometry != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final box = _contentKey.currentContext?.findRenderObject();
            if (box is! RenderBox || !box.hasSize) return;
            onGeometry(
              BoardGeometry(
                origin: box.localToGlobal(Offset.zero),
                cell: cell,
                gap: gap,
                rowOffset: rowOffset,
                colOffset: colOffset,
                rows: board.rows,
                cols: board.cols,
              ),
            );
          });
        }

        // A die under the finger tints the cell it hovers.
        (int, int)? dragCell;
        var dragCellValid = false;
        final dragPoint = widget.dragPoint;
        if (dragPoint != null) {
          final box = _contentKey.currentContext?.findRenderObject();
          if (box is RenderBox) {
            final local = box.globalToLocal(dragPoint);
            final col = (local.dx / (cell + gap)).floor() - colOffset;
            final row = (local.dy / (cell + gap)).floor() - rowOffset;
            if (row >= 0 && row < board.rows && col >= 0 && col < board.cols) {
              final rect = Rect.fromLTWH(
                x(col + colOffset),
                y(row + rowOffset),
                cell,
                cell,
              );
              final visual = board.cellAt(row, col);
              final playable =
                  cluedRows.contains(row) || cluedCols.contains(col);
              if (rect.contains(local) && !visual.isHole && playable) {
                dragCell = (row, col);
                dragCellValid = visual.die == null;
              }
            }
          }
        }

        for (final cellVisual in board.cells) {
          if (cellVisual.isHole) continue;
          final isPlayable =
              cluedRows.contains(cellVisual.row) ||
              cluedCols.contains(cellVisual.col);
          if (!isPlayable && cellVisual.die == null) continue;
          final position = (cellVisual.row, cellVisual.col);
          children.add(
            Positioned(
              key: ValueKey<String>('cell-${cellVisual.row}-${cellVisual.col}'),
              left: x(cellVisual.col + colOffset),
              top: y(cellVisual.row + rowOffset),
              width: cell,
              height: cell,
              child: CellDropTarget(
                row: cellVisual.row,
                col: cellVisual.col,
                child: BoardCell(
                  cell: cellVisual.copyWith(
                    isHighlighted:
                        cellVisual.isHighlighted ||
                        _hovered == position ||
                        (dragCell == position && dragCellValid),
                  ),
                  size: cell,
                  onTap: widget.onCellTap == null
                      ? null
                      : () => widget.onCellTap!(cellVisual.row, cellVisual.col),
                  onHoverChanged: (hovered) {
                    setState(() => _hovered = hovered ? position : null);
                    widget.onCellHovered?.call(
                      cellVisual.row,
                      cellVisual.col,
                      hovered,
                    );
                  },
                  invalidHighlight:
                      widget.invalidCell == position ||
                      (dragCell == position && !dragCellValid),
                  lifted: widget.heldCell == position,
                  hideDie: widget.draggedOutCell == position,
                  onDiePanStart:
                      widget.onCellDragStart == null ||
                          cellVisual.die == null ||
                          cellVisual.die!.isLocked
                      ? null
                                                : (global) => widget.onCellDragStart!(
                              cellVisual.row,
                              cellVisual.col,
                              global,
                            ),
                  onDiePanUpdate: widget.onCellDragUpdate,
                  onDiePanEnd: widget.onCellDragEnd,
                  shakeTrigger: widget.invalidCell == position
                      ? widget.shakeTrigger
                      : 0,
                  landTrigger: widget.placedCell == position
                      ? widget.landTrigger
                      : 0,
                  finishTrigger: widget.finishTrigger,
                ),
              ),
            ),
          );
        }

        for (final clue in board.clues) {
          final isRow =
              clue.side == ClueSide.left || clue.side == ClueSide.right;
          final lineLength = isRow ? board.rows : board.cols;
          if (clue.lineIndex < 0 || clue.lineIndex >= lineLength) continue;

          final int col;
          final int row;
          switch (clue.side) {
            case ClueSide.top:
              col = clue.lineIndex + colOffset;
              row = 0;
            case ClueSide.bottom:
              col = clue.lineIndex + colOffset;
              row = rows - 1;
            case ClueSide.left:
              col = 0;
              row = clue.lineIndex + rowOffset;
            case ClueSide.right:
              col = columns - 1;
              row = clue.lineIndex + rowOffset;
          }

          children.add(
            Positioned(
              key: ValueKey<String>('clue-${clue.side.name}-${clue.lineIndex}'),
              left: x(col),
              top: y(row),
              width: cell,
              height: cell,
              child: AnimatedClueTile(
                clue: clue,
                size: cell,
                revealTrigger: widget.revealTrigger,
              ),
            ),
          );
        }

        // No panel fill behind the cells: the sky shows through the gaps.
        return Center(
          child: RepaintBoundary(
            child: Padding(
              padding: const EdgeInsets.all(BoardMetrics.boardEdgeInset),
              child: SizedBox(
                key: _contentKey,
                width: contentWidth,
                height: contentHeight,
                child: Stack(clipBehavior: Clip.none, children: children),
              ),
            ),
          ),
        );
      },
    );
  }
}
