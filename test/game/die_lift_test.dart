import 'package:disedoku/core/theme/app_durations.dart';
import 'package:disedoku/core/theme/app_game_colors.dart';
import 'package:disedoku/features/game/presentation/models/board_visual.dart';
import 'package:disedoku/features/game/presentation/models/die_visual.dart';
import 'package:disedoku/features/game/presentation/painters/cell_painter.dart';
import 'package:disedoku/features/game/presentation/painters/die_lift.dart';
import 'package:disedoku/features/game/presentation/widgets/board_cell.dart';
import 'package:disedoku/features/game/presentation/widgets/dice_widget.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'game_test_helpers.dart';

void main() {
  group('die lift at rest, half and full', () {
    test('a resting die does not rise or grow', () {
      expect(DieLift.scale(0), 1);
      expect(DieLift.offsetY(60, 0), 0);
      expect(DieLift.lipHeight(60, 0), closeTo(60 * 0.035, 1e-9));
      expect(DieLift.shadowOpacity(0), 0);
    });

    test('a half lifted die sits halfway', () {
      expect(DieLift.scale(0.5), closeTo(1.06, 1e-9));
      expect(DieLift.offsetY(60, 0.5), closeTo(-6.6, 1e-9));
      expect(DieLift.lipHeight(60, 0.5), closeTo(60 * 0.0625, 1e-9));
      expect(DieLift.shadowOpacity(0.5), closeTo(0.1, 1e-9));
    });

    test('a fully lifted die grows, rises and casts a clear shadow', () {
      expect(DieLift.scale(1), closeTo(1.12, 1e-9));
      expect(DieLift.offsetY(60, 1), closeTo(-13.2, 1e-9));
      expect(DieLift.lipHeight(60, 1), closeTo(60 * 0.09, 1e-9));
      expect(DieLift.shadowOpacity(1), closeTo(0.2, 1e-9));
      expect(DieLift.shadowWidth(60), closeTo(33, 1e-9));
      expect(DieLift.shadowHeight(60), closeTo(6, 1e-9));
    });

    test('the lift stops at both ends', () {
      expect(DieLift.scale(-1), 1);
      expect(DieLift.scale(2), closeTo(1.12, 1e-9));
      expect(DieLift.shadowOpacity(4), closeTo(0.2, 1e-9));
    });

    test('the put-down squash dips then returns to flat', () {
      expect(DieLift.landingSquash(0), 0);
      expect(DieLift.landingSquash(0.8), greaterThan(0));
      expect(DieLift.landingSquash(1), closeTo(0, 1e-9));
    });
  });

  test('wells are recorded once per size and floor', () {
    CellWellSprites.clear();
    addTearDown(CellWellSprites.clear);

    final first = CellWellSprites.pictureFor(
      size: const Size(48, 48),
      floor: GameColors.cellFlat,
      devicePixelRatio: 2,
    );
    final again = CellWellSprites.pictureFor(
      size: const Size(48, 48),
      floor: GameColors.cellFlat,
      devicePixelRatio: 2,
    );
    expect(identical(first, again), isTrue);
    expect(CellWellSprites.cachedCount, 1);

    final other = CellWellSprites.pictureFor(
      size: const Size(56, 56),
      floor: GameColors.cellFlat,
      devicePixelRatio: 2,
    );
    expect(identical(first, other), isFalse);
    expect(CellWellSprites.cachedCount, 2);
  });

  testWidgets('a tapped die lifts out of its well and settles back', (
    tester,
  ) async {
    final lifted = ValueNotifier<bool>(false);
    addTearDown(lifted.dispose);

    await tester.pumpWidget(
      testApp(
        Center(
          child: ValueListenableBuilder<bool>(
            valueListenable: lifted,
            builder: (context, isLifted, _) => BoardCell(
              cell: const BoardCellVisual(
                row: 0,
                col: 0,
                die: DieVisual(value: 3),
              ),
              size: 64,
              lifted: isLifted,
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    double lift() =>
        tester.widget<DiceWidget>(find.byType(DiceWidget)).lift;

    expect(lift(), 0);

    lifted.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    final rising = lift();
    expect(rising, greaterThan(0));
    expect(rising, lessThan(1));

    await tester.pump(AppDurations.liftUp);
    expect(lift(), closeTo(1, 1e-6));

    lifted.value = false;
    await tester.pump();
    await tester.pump(AppDurations.liftDown);
    expect(lift(), closeTo(0, 1e-6));
  });

  testWidgets('a resting board keeps no lift controller alive', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        Center(
          child: BoardCell(
            cell: const BoardCellVisual(
              row: 0,
              col: 0,
              die: DieVisual(value: 4),
            ),
            size: 64,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.widget<DiceWidget>(find.byType(DiceWidget)).lift, 0);
  });
}
