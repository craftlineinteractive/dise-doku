import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/presentation/models/clue_visual.dart';
import 'package:disedoku/features/game/presentation/models/die_visual.dart';
import 'package:disedoku/features/game/presentation/painters/clue_style.dart';
import 'package:disedoku/features/game/presentation/painters/die_painter.dart';
import 'package:disedoku/features/game/presentation/widgets/board_panel.dart';
import 'package:disedoku/features/game/presentation/widgets/dice_tray.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pages/pages_test_helpers.dart';

/// Checks for the target game screen look that a colour cannot claim.
void main() {
  test('a mismatched clue shows no cross badge', () {
    final style = clueStyleFor(ClueState.mismatch);

    expect(style.badge, ClueBadge.none);
    expect(clueStyleFor(ClueState.pending).badge, ClueBadge.none);
    expect(clueStyleFor(ClueState.matched).badge, ClueBadge.check);
  });

  test('a locked die has the same face as a normal die', () {
    expect(dieFaceColorFor(DieKind.locked), dieFaceColorFor(DieKind.normal));
    expect(dieFaceColorFor(DieKind.ghost), isNot(dieFaceColorFor(DieKind.normal)));
  });

  testWidgets('the board panel and the tray share their left and right edges', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.gameFor(7), size: const Size(360, 640));

    final board = tester.getRect(find.byType(BoardPanel));
    final tray = tester.getRect(find.byType(DiceTray));

    expect(tray.left, board.left);
    expect(tray.right, board.right);
  });
}
