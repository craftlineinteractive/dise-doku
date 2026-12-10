import 'package:disedoku/shared_widgets/controls/game_switch.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_test_helpers.dart';

void main() {
  testWidgets('toggling reports the opposite value', (tester) async {
    final feedback = FakeUiFeedback();
    bool? reported;

    await tester.pumpWidget(
      testApp(
        GameSwitch(
          value: false,
          label: 'Sound',
          onChanged: (value) => reported = value,
        ),
        feedback: feedback,
      ),
    );

    await tester.tap(find.byType(GameSwitch));
    await tester.pumpAndSettle();

    expect(reported, isTrue);
    expect(feedback.toggles, 1);
    expect(find.bySemanticsLabel('Sound'), findsOneWidget);
  });

  testWidgets('on state toggles back to off', (tester) async {
    bool? reported;
    await tester.pumpWidget(
      testApp(
        GameSwitch(value: true, onChanged: (value) => reported = value),
      ),
    );

    await tester.tap(find.byType(GameSwitch));
    await tester.pumpAndSettle();

    expect(reported, isFalse);
  });

  testWidgets('disabled switch does not report', (tester) async {
    await tester.pumpWidget(
      testApp(const GameSwitch(value: false, onChanged: null)),
    );

    await tester.tap(find.byType(GameSwitch));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
