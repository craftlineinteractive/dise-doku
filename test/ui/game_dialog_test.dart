import 'package:disedoku/shared_widgets/buttons/game_button.dart';
import 'package:disedoku/shared_widgets/dialogs/game_dialog.dart';
import 'package:disedoku/shared_widgets/typography/outlined_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_test_helpers.dart';

Widget _host({
  required bool dismissible,
  required FakeUiFeedback feedback,
}) {
  return testApp(
    Builder(
      builder: (context) => Center(
        child: GameButton(
          label: 'OPEN',
          onPressed: () => showGameDialog<void>(
            context,
            title: 'Hello',
            dismissible: dismissible,
            child: const OutlinedText(
              'Dialog body',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      ),
    ),
    feedback: feedback,
  );
}

void main() {
  testWidgets('opens and calls dialogOpen feedback', (tester) async {
    final feedback = FakeUiFeedback();
    await tester.pumpWidget(_host(dismissible: true, feedback: feedback));

    await tester.tap(find.byType(GameButton));
    await tester.pumpAndSettle();

    expect(find.text('Hello'), findsWidgets);
    expect(find.bySemanticsLabel('Close dialog'), findsOneWidget);
    expect(feedback.dialogsOpened, 1);
  });

  testWidgets('closes from the close button', (tester) async {
    final feedback = FakeUiFeedback();
    await tester.pumpWidget(_host(dismissible: true, feedback: feedback));

    await tester.tap(find.byType(GameButton));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Close dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Hello'), findsNothing);
    expect(feedback.dialogsClosed, 1);
  });

  testWidgets('closes on barrier tap when dismissible', (tester) async {
    final feedback = FakeUiFeedback();
    await tester.pumpWidget(_host(dismissible: true, feedback: feedback));

    await tester.tap(find.byType(GameButton));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(6, 6));
    await tester.pumpAndSettle();

    expect(find.text('Hello'), findsNothing);
  });

  testWidgets('ignores barrier taps when dismissible is false',
      (tester) async {
    final feedback = FakeUiFeedback();
    await tester.pumpWidget(_host(dismissible: false, feedback: feedback));

    await tester.tap(find.byType(GameButton));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(6, 6));
    await tester.pumpAndSettle();

    expect(find.text('Hello'), findsWidgets);
    expect(feedback.dialogsClosed, 0);
  });
}
