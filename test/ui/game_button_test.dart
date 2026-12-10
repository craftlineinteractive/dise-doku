import 'package:disedoku/core/feedback/ui_feedback.dart';
import 'package:disedoku/core/feedback/ui_feedback_provider.dart';
import 'package:disedoku/shared_widgets/buttons/game_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_test_helpers.dart';

void main() {
  testWidgets('tap fires callback and ui feedback', (tester) async {
    final feedback = FakeUiFeedback();
    var taps = 0;

    await tester.pumpWidget(
      testApp(
        GameButton(label: 'PLAY', onPressed: () => taps++),
        feedback: feedback,
      ),
    );

    await tester.tap(find.byType(GameButton));
    await tester.pump();

    expect(taps, 1);
    expect(feedback.taps, 1);
  });

  testWidgets('disabled button ignores taps', (tester) async {
    final feedback = FakeUiFeedback();
    var taps = 0;

    await tester.pumpWidget(
      testApp(
        const GameButton(label: 'OFF', onPressed: null),
        feedback: feedback,
      ),
    );

    await tester.tap(find.byType(GameButton));
    await tester.pump();

    expect(taps, 0);
    expect(feedback.taps, 0);
    expect(find.bySemanticsLabel('OFF'), findsOneWidget);
  });

  testWidgets('loading blocks taps', (tester) async {
    final feedback = FakeUiFeedback();
    var taps = 0;

    await tester.pumpWidget(
      testApp(
        GameButton(
          label: 'SAVE',
          isLoading: true,
          onPressed: () => taps++,
        ),
        feedback: feedback,
      ),
    );

    await tester.tap(find.byType(GameButton));
    await tester.pump();

    expect(taps, 0);
    expect(feedback.taps, 0);
  });

  testWidgets('pressed state sinks the face without throwing', (tester) async {
    await tester.pumpWidget(
      testApp(GameButton(label: 'PRESS', onPressed: () {})),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(GameButton)),
    );
    await tester.pump(const Duration(milliseconds: 120));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('honours the minimum 48x48 touch target', (tester) async {
    await tester.pumpWidget(
      testApp(
        Center(
          child: GameButton(
            label: 'S',
            size: GameButtonSize.small,
            onPressed: () {},
          ),
        ),
      ),
    );

    final size = tester.getSize(find.byType(GameButton));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(size.width, greaterThanOrEqualTo(48));
  });

  test('default feedback provider is the no-op implementation', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(uiFeedbackProvider), isA<NoopUiFeedback>());
  });
}
