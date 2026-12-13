import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../models/board_visual.dart';
import '../models/clue_visual.dart';
import '../painters/board_metrics.dart';
import '../painters/line_colors.dart';
import 'board_cell.dart';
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

  @override
  State<BoardView> createState() => _BoardViewState();
}

class _BoardViewState extends State<BoardView> {
  (int, int)? _hovered;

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

        final cell = _fitCell(maxWidth, maxHeight, columns, rows);
        final gap = cell * BoardMetrics.gapRatio;
        final pad = cell * BoardMetrics.boardPaddingRatio;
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

        for (final cellVisual in board.cells) {
          if (cellVisual.isHole) continue;
          final isPlayable =
              cluedRows.contains(cellVisual.row) ||
              cluedCols.contains(cellVisual.col);
          if (!isPlayable && cellVisual.die == null) continue;
          final position = (cellVisual.row, cellVisual.col);
          final rowTone = cluedRows.contains(cellVisual.row)
              ? LineColors.row(cellVisual.row)
              : null;
          final columnTone = cluedCols.contains(cellVisual.col)
              ? LineColors.column(cellVisual.col)
              : null;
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
                        cellVisual.isHighlighted || _hovered == position,
                  ),
                  size: cell,
                  rowTint: rowTone?.soft,
                  columnColor: columnTone?.strong,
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
                  invalidHighlight: widget.invalidCell == position,
                  lifted: widget.heldCell == position,
                  shakeTrigger: widget.invalidCell == position
                      ? widget.shakeTrigger
                      : 0,
                  landTrigger: widget.placedCell == position
                      ? widget.landTrigger
                      : 0,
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
              padding: EdgeInsets.all(pad),
              child: SizedBox(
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

  /// Largest square cell that still fits, in logical pixels.
  double _fitCell(double maxWidth, double maxHeight, int columns, int rows) {
    // Small safety margin so the outer tiles never touch the screen edge.
    const chrome = 24.0;
    final columnUnits =
        columns +
        BoardMetrics.gapRatio * (columns - 1) +
        2 * BoardMetrics.boardPaddingRatio;
    final rowUnits =
        rows +
        BoardMetrics.gapRatio * (rows - 1) +
        2 * BoardMetrics.boardPaddingRatio;

    final byWidth = (maxWidth - chrome) / columnUnits;
    final byHeight = (maxHeight - chrome) / rowUnits;

    return math.min(math.min(byWidth, byHeight), BoardMetrics.maxCellSize) *
        BoardMetrics.cellScale;
  }
}
