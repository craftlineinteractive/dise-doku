import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui/ui_test_helpers.dart';

export '../ui/ui_test_helpers.dart';

/// Key used by every game golden.
const ValueKey<String> gameGoldenKey = ValueKey<String>('game-golden');

/// Sets a fixed logical surface so layout goldens are machine independent.
void useSurface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Pumps fixed frames instead of `pumpAndSettle`, because hidden clue tiles
/// and the shimmer repeat forever.
Future<void> pumpFrames(WidgetTester tester, [int frames = 4]) async {
  await tester.pump();
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

/// Wraps [child] in the app theme and a text scale, for layout tests.
Widget scaledApp(Widget child, {double textScale = 1.0}) {
  return testApp(
    MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 640),
        textScaler: TextScaler.linear(textScale),
      ),
      child: child,
    ),
  );
}
