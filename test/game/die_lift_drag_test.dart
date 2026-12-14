import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/game/application/game_controller.dart';
import 'package:disedoku/features/game/domain/domain.dart';
import 'package:disedoku/features/game/presentation/widgets/dice_tray.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pages/pages_test_helpers.dart';

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(GameHud)));

GameSessionState _session(WidgetTester tester) =>
    _container(tester).read(gameControllerProvider);

Finder _cellKey(int row, int col) =>
    find.byKey(ValueKey<String>('cell-$row-$col'));

/// First empty, playable cell that the board actually draws.
(int, int)? _firstEmptyCell(WidgetTester tester) {
  final game = _session(tester).game!;
  for (final position in game.level.emptyPositions) {
    if (find.byKey(ValueKey<String>('cell-${position.row}-${position.col}')).evaluate().isNotEmpty) {
      return (position.row, position.col);
    }
  }
  return null;
}

Future<void> _drag(WidgetTester tester, Offset from, Offset to) async {
  await tester.timedDragFrom(from, to - from, const Duration(milliseconds: 300));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  testWidgets('a tray die dragged into a well is placed', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(7));

    final target = _firstEmptyCell(tester);
    expect(target, isNotNull, reason: 'level 7 has an empty cell to fill');
    final (row, col) = target!;

    final slot = tester.widget<TraySlot>(
      find.byKey(const ValueKey<String>('tray-slot-0')),
    );
    expect(slot.slot.count, greaterThan(0));

    await _drag(
      tester,
      tester.getCenter(find.byKey(const ValueKey<String>('tray-slot-0'))),
      tester.getCenter(_cellKey(row, col)),
    );

    final session = _session(tester);
    expect(session.game!.dieAt(Position(row, col))?.value.value, slot.slot.value);
    expect(session.game!.movesUsed, 1);
    expect(session.placedCell, Position(row, col));
  });

  testWidgets('a placed die dragged back to the tray returns', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(7));

    final target = _firstEmptyCell(tester);
    expect(target, isNotNull);
    final (row, col) = target!;

    final slot = find.byKey(const ValueKey<String>('tray-slot-0'));
    final slotDie = tester.widget<TraySlot>(slot).slot;
    final slotValue = slotDie.value;
    final before = slotDie.count!;
    await _drag(
      tester,
      tester.getCenter(slot),
      tester.getCenter(_cellKey(row, col)),
    );
    expect(_session(tester).game!.dieAt(Position(row, col)), isNotNull);

    await _drag(
      tester,
      tester.getCenter(_cellKey(row, col)),
      tester.getCenter(find.byKey(const ValueKey<String>('tray-slot-1'))),
    );

    final session = _session(tester);
    expect(session.game!.dieAt(Position(row, col)), isNull);
    expect(session.game!.movesUsed, 2);
    // The die is back in its own tray stack.
    expect(
      session.game!.tray
          .firstWhere(
            (stack) =>
                stack.value.value == slotValue &&
                stack.isDecoy == slotDie.isDecoy,
          )
          .count,
      before,
    );
  });

  testWidgets('a tray die dropped outside the board changes nothing', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.gameFor(7));

    final before = _session(tester).game!.dice.length;
    final slot = find.byKey(const ValueKey<String>('tray-slot-0'));
    await _drag(
      tester,
      tester.getCenter(slot),
      tester.getTopLeft(find.byType(GameHud)) + const Offset(4, 4),
    );

    final session = _session(tester);
    expect(session.game!.dice, hasLength(before));
    expect(session.game!.movesUsed, 0);
  });

  testWidgets('a drag does not leave a floating die behind', (tester) async {
    await pumpRoute(tester, AppRoutes.gameFor(7));

    final target = _firstEmptyCell(tester);
    final (row, col) = target!;
    expect(find.byKey(const ValueKey<String>('drag-ghost')), findsNothing);

    await _drag(
      tester,
      tester.getCenter(find.byKey(const ValueKey<String>('tray-slot-0'))),
      tester.getCenter(_cellKey(row, col)),
    );

    // The floating ghost is gone once the finger lifts.
    expect(find.byKey(const ValueKey<String>('drag-ghost')), findsNothing);
    expect(find.byType(DiceTray), findsOneWidget);
  });
}
