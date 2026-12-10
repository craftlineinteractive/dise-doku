import 'package:disedoku/shared_widgets/buttons/booster_button.dart';
import 'package:disedoku/shared_widgets/icons/app_icon.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_test_helpers.dart';

void main() {
  testWidgets('shows the remaining count in the badge', (tester) async {
    await tester.pumpWidget(
      testApp(
        BoosterButton(
          icon: AppIconType.hintBulb,
          label: 'Hint',
          count: 3,
          onPressed: () {},
        ),
      ),
    );

    expect(find.text('3'), findsOneWidget);
    expect(find.text('Hint'), findsOneWidget);
  });

  testWidgets('is disabled at zero charges', (tester) async {
    final feedback = FakeUiFeedback();
    var taps = 0;

    await tester.pumpWidget(
      testApp(
        BoosterButton(
          icon: AppIconType.undo,
          label: 'Undo',
          count: 0,
          onPressed: () => taps++,
        ),
        feedback: feedback,
      ),
    );

    await tester.tap(find.byType(BoosterButton));
    await tester.pump();

    expect(taps, 0);
    expect(feedback.taps, 0);
    expect(find.text('0'), findsOneWidget);
    expect(find.bySemanticsLabel('Undo, 0 left'), findsOneWidget);
  });

  testWidgets('fires when charges are available', (tester) async {
    final feedback = FakeUiFeedback();
    var taps = 0;

    await tester.pumpWidget(
      testApp(
        BoosterButton(
          icon: AppIconType.eye,
          label: 'Reveal',
          count: 2,
          onPressed: () => taps++,
        ),
        feedback: feedback,
      ),
    );

    await tester.tap(find.byType(BoosterButton));
    await tester.pump();

    expect(taps, 1);
    expect(feedback.taps, 1);
  });
}
