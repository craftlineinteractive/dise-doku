import 'package:disedoku/shared_widgets/buttons/game_button.dart';
import 'package:disedoku/shared_widgets/feedback/game_toast.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ui_test_helpers.dart';

void main() {
  testWidgets('queues toasts so only one shows at a time', (tester) async {
    await tester.pumpWidget(
      testApp(
        Builder(
          builder: (context) => Center(
            child: GameButton(
              label: 'SHOW',
              onPressed: () {
                showGameToast(context, 'First toast');
                showGameToast(context, 'Second toast');
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(GameButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('First toast'), findsOneWidget);
    expect(find.text('Second toast'), findsNothing);

    // Wait out the first toast's hold and exit animation.
    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.text('First toast'), findsNothing);
    expect(find.text('Second toast'), findsOneWidget);

    // Drain the second toast; chained awaits schedule their timers as the
    // fake clock advances, so step through in slices.
    for (var i = 0; i < 14; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }

    expect(find.text('Second toast'), findsNothing);
  });

  testWidgets('renders nothing without an overlay', (tester) async {
    late BuildContext capturedContext;
    await tester.pumpWidget(
      testApp(
        Builder(
          builder: (context) {
            capturedContext = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    // No Overlay ancestor above the captured widget: must not throw.
    expect(
      () => showGameToast(capturedContext, 'nope'),
      returnsNormally,
    );
  });
}
