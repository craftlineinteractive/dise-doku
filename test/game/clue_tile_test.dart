import 'package:disedoku/core/theme/app_durations.dart';
import 'package:disedoku/features/game/presentation/models/clue_visual.dart';
import 'package:disedoku/features/game/presentation/widgets/clue_tile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'game_test_helpers.dart';

const _clue = ClueVisual(
  side: ClueSide.left,
  lineIndex: 1,
  target: 4,
  current: 2,
  state: ClueState.pending,
);

void main() {
  testWidgets('semantics name the row, target, current and state',
      (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(
      testApp(
        const Center(
          child: ClueTile(
            target: 4,
            current: 2,
            state: ClueState.pending,
            side: ClueSide.left,
            lineIndex: 1,
            size: 64,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(
      find.bySemanticsLabel('Row 2, target 4, current 2, not matched'),
      findsOneWidget,
    );

    handle.dispose();
  });

  testWidgets('mismatch and matched use their own words', (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(
      testApp(
        const Column(
          children: [
            ClueTile(
              target: 4,
              current: 6,
              state: ClueState.mismatch,
              side: ClueSide.top,
              lineIndex: 0,
              size: 64,
            ),
            ClueTile(
              target: 4,
              current: 4,
              state: ClueState.matched,
              side: ClueSide.right,
              lineIndex: 2,
              size: 64,
            ),
          ],
        ),
      ),
    );
    await tester.pump();

    expect(
      find.bySemanticsLabel('Column 1, target 4, current 6, over target'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Row 3, target 4, current 4, matched'),
      findsOneWidget,
    );

    handle.dispose();
  });

  testWidgets('matched pop runs to completion and the tile disposes',
      (tester) async {
    await tester.pumpWidget(
      testApp(const Center(child: AnimatedClueTile(clue: _clue, size: 64))),
    );
    await tester.pump();

    await tester.pumpWidget(
      testApp(
        const Center(
          child: AnimatedClueTile(
            clue: ClueVisual(
              side: ClueSide.left,
              lineIndex: 1,
              target: 4,
              current: 4,
              state: ClueState.matched,
            ),
            size: 64,
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(AppDurations.dialog * 0.5);
    await tester.pump(AppDurations.dialog);

    final tile = tester.widget<ClueTile>(find.byType(ClueTile));
    expect(tile.badgeScale, closeTo(1, 0.001));
    expect(tile.style?.badge, isNotNull);

    // Removing the tile disposes its controller without a pending timer.
    await tester.pumpWidget(testApp(const SizedBox.shrink()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('hidden tile flips to its number', (tester) async {
    await tester.pumpWidget(
      testApp(
        const Center(
          child: AnimatedClueTile(
            clue: ClueVisual(
              side: ClueSide.top,
              lineIndex: 2,
              target: 9,
              current: 0,
              state: ClueState.hidden,
            ),
            size: 64,
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.pumpWidget(
      testApp(
        const Center(
          child: AnimatedClueTile(
            clue: ClueVisual(
              side: ClueSide.top,
              lineIndex: 2,
              target: 9,
              current: 6,
              state: ClueState.pending,
            ),
            size: 64,
          ),
        ),
      ),
    );

    await pumpFrames(tester, 5);
    expect(tester.takeException(), isNull);

    final tile = tester.widget<ClueTile>(find.byType(ClueTile));
    expect(tile.flip, 0);
    expect(tile.current, 6);
  });
}
