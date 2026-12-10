import 'package:disedoku/shared_widgets/indicators/coin_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_test_helpers.dart';

void main() {
  testWidgets('animates from the old value to the new one', (tester) async {
    await tester.pumpWidget(testApp(const CoinIndicator(value: 100)));
    expect(find.text('100'), findsOneWidget);

    await tester.pumpWidget(testApp(const CoinIndicator(value: 250)));
    await tester.pump(const Duration(milliseconds: 120));

    final midValue = tester.widget<Text>(find.byType(Text)).data;
    expect(midValue, isNot('100'));
    expect(midValue, isNot('250'));

    await tester.pumpAndSettle();
    expect(find.text('250'), findsOneWidget);
  });

  testWidgets('plus button fires the callback and tap feedback',
      (tester) async {
    final feedback = FakeUiFeedback();
    var additions = 0;

    await tester.pumpWidget(
      testApp(
        CoinIndicator(value: 10, onPlus: () => additions++),
        feedback: feedback,
      ),
    );

    await tester.tap(find.bySemanticsLabel('Add coins'));
    await tester.pumpAndSettle();

    expect(additions, 1);
    expect(feedback.taps, 1);
  });
}
