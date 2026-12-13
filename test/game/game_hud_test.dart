import 'package:disedoku/core/theme/app_colors.dart';
import 'package:disedoku/features/game/presentation/widgets/game_hud.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'game_test_helpers.dart';

Widget _hud({int? moves = 10, int hearts = 3}) => scaledApp(
  Center(
    child: SizedBox(
      width: 360,
      child: GameHud(
        title: 'Level 7',
        moves: moves,
        hearts: hearts,
        maxHearts: 5,
      ),
    ),
  ),
);

/// The first line of the moves chip: the number.
Text _movesNumber(WidgetTester tester) => tester.widget<Text>(
  find
      .descendant(
        of: find.byKey(const ValueKey('hud-moves')),
        matching: find.byType(Text),
      )
      .first,
);

/// Pumps the HUD and lets the moves count tween finish.
Future<void> _show(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(widget);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('the hearts chip shows the heart and the remaining count only', (
    tester,
  ) async {
    await _show(tester, _hud(hearts: 3));

    expect(find.text('3'), findsOne);
    expect(find.text('3/5'), findsNothing);
    expect(find.text('5'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the hearts chip keeps one size for one and two digits', (
    tester,
  ) async {
    await _show(tester, _hud(hearts: 1));
    final one = tester.getSize(find.byKey(const ValueKey('hud-hearts')));

    await _show(tester, _hud(hearts: 12));
    final two = tester.getSize(find.byKey(const ValueKey('hud-hearts')));

    expect(two, one);
  });

  testWidgets('the moves chip keeps one size with and without a limit', (
    tester,
  ) async {
    await _show(tester, _hud(moves: 11));
    final limited = tester.getSize(find.byKey(const ValueKey('hud-moves')));
    expect(find.byKey(const ValueKey('hud-infinity')), findsNothing);

    await _show(tester, _hud(moves: null));
    final unlimited = tester.getSize(find.byKey(const ValueKey('hud-moves')));
    expect(find.byKey(const ValueKey('hud-infinity')), findsOne);
    expect(find.text('∞'), findsNothing);

    expect(unlimited, limited);
  });

  testWidgets('the moves number turns amber at three and red at none', (
    tester,
  ) async {
    await _show(tester, _hud(moves: 4, hearts: 1));
    expect(_movesNumber(tester).data, '4');
    expect(_movesNumber(tester).style?.color, AppColors.textLight);

    await _show(tester, _hud(moves: 3, hearts: 1));
    expect(_movesNumber(tester).style?.color, AppColors.gold);

    await _show(tester, _hud(moves: 0, hearts: 1));
    expect(_movesNumber(tester).data, '0');
    expect(_movesNumber(tester).style?.color, AppColors.redLight);
  });

  testWidgets('both chips read out to a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    await _show(tester, _hud(moves: 8, hearts: 2));

    expect(
      tester.getSemantics(find.byKey(const ValueKey('hud-hearts'))).label,
      '2 of 5 hearts left',
    );
    expect(
      tester.getSemantics(find.byKey(const ValueKey('hud-moves'))).label,
      '8 moves left',
    );

    await _show(tester, _hud(moves: null));
    expect(
      tester.getSemantics(find.byKey(const ValueKey('hud-moves'))).label,
      'unlimited moves',
    );
    handle.dispose();
  });
}
