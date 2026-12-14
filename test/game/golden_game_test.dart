import 'package:disedoku/core/theme/app_colors.dart';
import 'package:disedoku/core/theme/app_game_colors.dart';
import 'package:disedoku/features/game/presentation/models/board_visual.dart';
import 'package:disedoku/features/game/presentation/models/clue_visual.dart';
import 'package:disedoku/features/game/presentation/models/die_visual.dart';
import 'package:disedoku/features/game/presentation/models/mock_boards.dart';
import 'package:disedoku/features/game/presentation/models/tray_visual.dart';
import 'package:disedoku/features/game/presentation/widgets/board_view.dart';
import 'package:disedoku/features/game/presentation/widgets/clue_tile.dart';
import 'package:disedoku/features/game/presentation/widgets/dice_tray.dart';
import 'package:disedoku/features/game/presentation/widgets/dice_widget.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:disedoku/features/game/presentation/widgets/lifted_die.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'game_test_helpers.dart';

Future<void> _pumpGolden(
  WidgetTester tester,
  Widget child, {
  Size surface = const Size(420, 900),
}) async {
  useSurface(tester, surface);
  await tester.pumpWidget(
    testApp(
      Container(
        color: AppColors.skyMid,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(16),
        child: RepaintBoundary(key: gameGoldenKey, child: child),
      ),
    ),
  );
  await pumpFrames(tester, 3);
}

Future<void> _pumpBoardGolden(WidgetTester tester, BoardVisual board) async {
  useSurface(tester, const Size(360, 640));
  await tester.pumpWidget(
    testApp(
      ColoredBox(
        color: AppColors.skyMid,
        child: RepaintBoundary(
          key: gameGoldenKey,
          child: BoardView(board: board),
        ),
      ),
    ),
  );
  await pumpFrames(tester, 3);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  testWidgets('dice faces', (tester) async {
    await _pumpGolden(
      tester,
      SizedBox(
        width: 470,
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var value = 1; value <= 6; value++)
              DiceWidget(value: value, size: 58),
          ],
        ),
      ),
      surface: const Size(520, 240),
    );

    await expectLater(
      find.byKey(gameGoldenKey),
      matchesGoldenFile('goldens/dice_faces.png'),
    );
  });

  testWidgets('dice kinds', (tester) async {
    await _pumpGolden(
      tester,
      const SizedBox(
        width: 500,
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            DiceWidget(value: 5, size: 62),
            DiceWidget(value: 5, size: 62, kind: DieKind.locked),
            DiceWidget(value: 5, size: 62, kind: DieKind.decoy),
            DiceWidget(value: 5, size: 62, kind: DieKind.ghost),
            DiceWidget(value: 5, size: 62, dragging: true),
          ],
        ),
      ),
      surface: const Size(540, 260),
    );

    await expectLater(
      find.byKey(gameGoldenKey),
      matchesGoldenFile('goldens/dice_kinds.png'),
    );
  });

  testWidgets('clue tile states', (tester) async {
    await _pumpGolden(
      tester,
      Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final state in ClueState.values)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ClueTile(
                  target: 8,
                  current: 3,
                  state: state,
                  size: 70,
                  side: ClueSide.top,
                  lineIndex: 0,
                ),
              ),
          ],
        ),
      ),
    );

    await expectLater(
      find.byKey(gameGoldenKey),
      matchesGoldenFile('goldens/clue_states.png'),
    );
  });

  final boards = {
    'simple4x4': MockBoards.simple4x4(),
    'staggered': MockBoards.staggered(),
    'locked': MockBoards.locked(),
    'hidden': MockBoards.hiddenDecoys(),
  };

  for (final entry in boards.entries) {
    testWidgets('board ${entry.key} at 360x640', (tester) async {
      await _pumpBoardGolden(tester, entry.value);

      await expectLater(
        find.byKey(gameGoldenKey),
        matchesGoldenFile('goldens/board_${entry.key}.png'),
      );
    });
  }

  testWidgets('hud chips', (tester) async {
    await _pumpGolden(
      tester,
      const SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GameHud(title: 'Level 5', moves: null, hearts: 3, maxHearts: 5),
            SizedBox(height: 8),
            GameHud(title: 'Level 12', moves: 24, hearts: 2, maxHearts: 5),
            SizedBox(height: 8),
            GameHud(title: 'Level 40', moves: 3, hearts: 1, maxHearts: 5),
            SizedBox(height: 8),
            GameHud(title: 'Level 99', moves: 0, hearts: 0, maxHearts: 5),
          ],
        ),
      ),
      // Four HUDs: each is a top row plus the hearts row.
      surface: const Size(392, 420),
    );

    await expectLater(
      find.byKey(gameGoldenKey),
      matchesGoldenFile('goldens/hud_chips.png'),
    );
  });

  testWidgets('tray with ghost slots', (tester) async {
    await _pumpGolden(
      tester,
      DiceTray(tray: MockBoards.tray(), slotSize: 46, selectedIndex: 0),
    );

    await expectLater(
      find.byKey(gameGoldenKey),
      matchesGoldenFile('goldens/tray_with_ghost.png'),
    );
  });

  testWidgets('die lift steps', (tester) async {
    await _pumpGolden(
      tester,
      Container(
        color: GameColors.screenFlat,
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final t in [0.0, 0.5, 1.0])
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: SizedBox.square(
                  dimension: 80,
                  child: LiftedDie(value: 3, size: 64, fixedLift: t),
                ),
              ),
          ],
        ),
      ),
      surface: const Size(360, 160),
    );

    await expectLater(
      find.byKey(gameGoldenKey),
      matchesGoldenFile('goldens/die_lift_steps.png'),
    );
  });

  testWidgets('tray die lifts on select', (tester) async {
    await _pumpGolden(
      tester,
      DiceTray(
        tray: const TrayVisual(
          slots: [
            TraySlotVisual(value: 2, count: 1),
            TraySlotVisual(value: 3, count: 1),
            TraySlotVisual(value: 4, count: 1),
          ],
        ),
        slotSize: 46,
        selectedIndex: 1,
      ),
    );

    await expectLater(
      find.byKey(gameGoldenKey),
      matchesGoldenFile('goldens/tray_lift.png'),
    );
  });

  testWidgets('tray panel keeps its grey backdrop', (tester) async {
    await _pumpGolden(
      tester,
      Container(
        color: GameColors.boardPanel,
        padding: const EdgeInsets.all(12),
        child: DiceTray(tray: MockBoards.tray(), slotSize: 46),
      ),
    );

    await expectLater(
      find.byKey(gameGoldenKey),
      matchesGoldenFile('goldens/tray_backdrop.png'),
    );
  });
}
