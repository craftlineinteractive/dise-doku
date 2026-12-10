import 'package:disedoku/features/game/presentation/models/mock_boards.dart';
import 'package:disedoku/features/game/presentation/widgets/board_cell.dart';
import 'package:disedoku/features/game/presentation/widgets/board_view.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/shared_widgets/indicators/heart_indicator.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'game_test_helpers.dart';

Future<void> _pumpBoard(
  WidgetTester tester, {
  required int rows,
  required int cols,
  double textScale = 1.0,
}) async {
  useSurface(tester, const Size(360, 640));
  await tester.pumpWidget(
    scaledApp(
      BoardView(
        board: MockBoards.uniform(rows: rows, cols: cols),
      ),
      textScale: textScale,
    ),
  );
  await pumpFrames(tester, 1);
}

void main() {
  final cases = [(rows: 3, cols: 3), (rows: 7, cols: 7)];

  for (final board in cases) {
    for (final scale in const [1.0, 1.3]) {
      testWidgets(
        '${board.rows}x${board.cols} board fits 360x640 at ${scale}x text',
        (tester) async {
          await _pumpBoard(
            tester,
            rows: board.rows,
            cols: board.cols,
            textScale: scale,
          );

          expect(tester.takeException(), isNull);

          final cells = tester.widgetList<BoardCell>(find.byType(BoardCell));
          expect(cells, isNotEmpty);

          final firstSize = tester.getSize(find.byType(BoardCell).first);
          expect(firstSize.width, moreOrLessEquals(firstSize.height));

          final boardSize = tester.getSize(find.byType(BoardView));
          expect(boardSize.width, lessThanOrEqualTo(360));
          expect(boardSize.height, lessThanOrEqualTo(640));
        },
      );
    }
  }

  testWidgets('HUD title is not cut on a 360 wide phone', (tester) async {
    useSurface(tester, const Size(360, 640));
    await tester.pumpWidget(
      scaledApp(
        const GameHud(
          title: 'Level 7',
          moves: 17,
          hearts: HeartIndicator(count: 4, max: 5, size: 16),
        ),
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
