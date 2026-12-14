import 'package:disedoku/features/game/presentation/models/board_visual.dart';
import 'package:disedoku/features/game/presentation/models/die_visual.dart';
import 'package:disedoku/features/game/presentation/painters/board_metrics.dart';
import 'package:disedoku/features/game/presentation/painters/board_sizing.dart';
import 'package:disedoku/features/game/presentation/painters/cell_painter.dart';
import 'package:disedoku/features/game/presentation/widgets/board_cell.dart';
import 'package:disedoku/features/game/presentation/widgets/dice_widget.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'game_test_helpers.dart';

void main() {
  group('cellFor', () {
    test('a 1x1 board stops at the largest cell', () {
      expect(
        BoardSizing.cellFor(
          width: 800,
          height: 800,
          rows: 1,
          cols: 1,
          devicePixelRatio: 1,
        ),
        BoardMetrics.maxCellSize,
      );
    });

    test('a tiny box stops at the smallest cell', () {
      expect(
        BoardSizing.cellFor(
          width: 100,
          height: 100,
          rows: 5,
          cols: 5,
          devicePixelRatio: 1,
        ),
        BoardMetrics.minCellSize,
      );
    });

    test('the solved cell fits both rows and columns', () {
      const dpr = 2.0;
      final cell = BoardSizing.cellFor(
        width: 360,
        height: 300,
        rows: 4,
        cols: 6,
        devicePixelRatio: dpr,
      );
      final rows = BoardSizing.snap(cell * BoardMetrics.gapRatio, dpr);
      final rowHeight = 4 * cell + 3 * rows;
      final colWidth = 6 * cell + 5 * rows;
      expect(rowHeight, lessThanOrEqualTo(300));
      expect(colWidth, lessThanOrEqualTo(360));
    });

    test('the cell lands on a whole device pixel', () {
      for (final dpr in [1.0, 2.0, 2.625, 3.0]) {
        final cell = BoardSizing.cellFor(
          width: 361,
          height: 401,
          rows: 3,
          cols: 4,
          devicePixelRatio: dpr,
        );
        final pixels = cell * dpr;
        expect(pixels - pixels.roundToDouble(), closeTo(0, 1e-9));
      }
    });

    test('snap rounds down to the pixel grid', () {
      expect(BoardSizing.snap(10.37, 3), closeTo(10 + 1 / 3, 1e-9));
    });
  });

  test('a die and its cell share one radius', () {
    for (var size = BoardMetrics.minCellSize; size <= BoardMetrics.maxCellSize; size++) {
      expect(
        BoardMetrics.dieRadius(size),
        BoardMetrics.cellRadius(size),
        reason: 'size $size',
      );
    }
  });

  testWidgets('a die sits in its well with an even rim', (tester) async {
    const size = 48.0;
    await tester.pumpWidget(
      testApp(
        Center(
          child: BoardCell(
            cell: const BoardCellVisual(
              row: 0,
              col: 0,
              die: DieVisual(value: 3),
            ),
            size: size,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.getSize(find.byType(BoardCell)), const Size(size, size));

    // The die leaves a thin ring of well floor on all four sides.
    final rim = size * BoardMetrics.dieRimRatio;
    final dieSize = size - rim * 2;
    expect(BoardMetrics.dieInCell(size), dieSize);
    expect(tester.getSize(find.byType(DiceWidget)), Size(dieSize, dieSize));

    final cellPaint = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .firstWhere((paint) => paint.painter is CellPainter);
    expect(tester.getSize(find.byWidget(cellPaint)), const Size(size, size));

    // The die is centred, so the rim is the same on every side.
    final cellRect = tester.getRect(find.byType(BoardCell));
    final dieRect = tester.getRect(find.byType(DiceWidget));
    expect(dieRect.left - cellRect.left, closeTo(rim, 1e-9));
    expect(cellRect.right - dieRect.right, closeTo(rim, 1e-9));
    expect(dieRect.top - cellRect.top, closeTo(rim, 1e-9));
    expect(cellRect.bottom - dieRect.bottom, closeTo(rim, 1e-9));
  });
}
