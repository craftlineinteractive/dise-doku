import 'package:disedoku/features/game/presentation/models/die_visual.dart';
import 'package:disedoku/features/game/presentation/models/mock_boards.dart';
import 'package:disedoku/features/game/presentation/models/tray_visual.dart';
import 'package:disedoku/features/game/presentation/widgets/dice_tray.dart';
import 'package:disedoku/features/game/presentation/widgets/dice_widget.dart';
import 'package:disedoku/shared_widgets/indicators/count_badge.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'game_test_helpers.dart';

void main() {
  testWidgets('used-up slots show a ghost die and no badge', (tester) async {
    await tester.pumpWidget(
      testApp(
        Center(
          child: DiceTray(tray: MockBoards.tray(), slotSize: 44),
        ),
      ),
    );
    await tester.pump();

    final ghosts = tester
        .widgetList<DiceWidget>(find.byType(DiceWidget))
        .where((die) => die.kind == DieKind.ghost);
    expect(ghosts, hasLength(2));

    final badges = tester.widgetList<CountBadge>(find.byType(CountBadge));
    expect(badges, hasLength(4));
  });

  testWidgets('all-empty tray shows only ghosts and no badges',
      (tester) async {
    await tester.pumpWidget(
      testApp(
        const Center(
          child: DiceTray(
            tray: TrayVisual(
              slots: [
                TraySlotVisual(value: 2, count: 0),
                TraySlotVisual(value: 5, count: 0),
              ],
            ),
            slotSize: 44,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CountBadge), findsNothing);
    expect(
      tester
          .widgetList<DiceWidget>(find.byType(DiceWidget))
          .every((die) => die.kind == DieKind.ghost),
      isTrue,
    );
  });

  testWidgets('tray slot semantics name the value and the count',
      (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(
      testApp(
        const Center(
          child: DiceTray(
            tray: TrayVisual(
              slots: [TraySlotVisual(value: 4, count: 2)],
            ),
            slotSize: 44,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.bySemanticsLabel('Die 4, 2 left'), findsOneWidget);

    handle.dispose();
  });
}
