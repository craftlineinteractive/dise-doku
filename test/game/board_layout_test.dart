import 'package:disedoku/features/game/presentation/models/mock_boards.dart';
import 'package:disedoku/features/game/presentation/painters/board_metrics.dart';
import 'package:disedoku/features/game/presentation/widgets/board_cell.dart';
import 'package:disedoku/features/game/presentation/widgets/board_view.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'game_test_helpers.dart';

Future<void> _pumpBoard(
  WidgetTester tester, {
  required int rows,
  required int cols,
  Size size = const Size(360, 640),
  double textScale = 1.0,
}) async {
  useSurface(tester, size);
  await tester.pumpWidget(
    scaledApp(
      BoardView(board: MockBoards.uniform(rows: rows, cols: cols)),
      textScale: textScale,
    ),
  );
  await pumpFrames(tester, 1);
}

void main() {
  const sizes = [Size(360, 640), Size(390, 844), Size(430, 932)];
  const boxes = [
    (rows: 3, cols: 3),
    (rows: 3, cols: 4),
    (rows: 4, cols: 4),
    (rows: 5, cols: 5),
    (rows: 7, cols: 7),
  ];

  for (final size in sizes) {
    for (final box in boxes) {
      for (final scale in const [1.0, 1.3]) {
        testWidgets(
          '${box.rows}x${box.cols} board fits ${size.width.toInt()}x'
          '${size.height.toInt()} at ${scale}x text',
          (tester) async {
            await _pumpBoard(
              tester,
              rows: box.rows,
              cols: box.cols,
              size: size,
              textScale: scale,
            );

            expect(tester.takeException(), isNull);

            final cells = find.byType(BoardCell);
            expect(cells.evaluate(), isNotEmpty);

            final first = tester.getSize(cells.first);
            expect(first.width, moreOrLessEquals(first.height));
            expect(
              first.width,
              greaterThanOrEqualTo(BoardMetrics.minCellSize),
            );
            expect(first.width, lessThanOrEqualTo(BoardMetrics.maxCellSize));

            // The whole board, clues included, stays inside the surface.
            final board = tester.getRect(find.byType(BoardView));
            expect(board.width, lessThanOrEqualTo(size.width));
            expect(board.height, lessThanOrEqualTo(size.height));

            for (var i = 0; i < cells.evaluate().length; i++) {
              final rect = tester.getRect(cells.at(i));
              expect(rect.left, greaterThanOrEqualTo(board.left - 0.5));
              expect(rect.top, greaterThanOrEqualTo(board.top - 0.5));
              expect(rect.right, lessThanOrEqualTo(board.right + 0.5));
              expect(rect.bottom, lessThanOrEqualTo(board.bottom + 0.5));
            }
          },
        );
      }
    }
  }

  testWidgets('HUD title is not cut on a 360 wide phone', (tester) async {
    useSurface(tester, const Size(360, 640));
    await tester.pumpWidget(
      scaledApp(
        const GameHud(title: 'Level 7', moves: 17, hearts: 4, maxHearts: 5),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);

    final title = tester.renderObject<RenderParagraph>(
      find.text('Level 7').first,
    );
    expect(title.didExceedMaxLines, isFalse);
  });

  testWidgets('staggered board keeps holes out of the cell tree', (
    tester,
  ) async {
    useSurface(tester, const Size(360, 640));
    await tester.pumpWidget(
      scaledApp(BoardView(board: MockBoards.staggered())),
    );
    await pumpFrames(tester, 1);

    expect(tester.takeException(), isNull);

    final total = MockBoards.staggered().rows * MockBoards.staggered().cols;
    final holes = MockBoards.staggered().cells
        .where((cell) => cell.isHole)
        .length;

    expect(find.byType(BoardCell), findsNWidgets(total - holes));
  });
}
