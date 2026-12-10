import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/settings/data/mock/settings_mock.dart';
import 'package:disedoku/features/settings/presentation/pages/credits_page.dart';
import 'package:disedoku/shared_widgets/controls/game_switch.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

void main() {
  testWidgets('music toggle flips the mock setting', (tester) async {
    await pumpRoute(tester, AppRoutes.settingsPath);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameSwitch).first),
    );
    expect(container.read(settingsMockProvider).music, isTrue);

    final musicSwitch = find.byWidgetPredicate(
      (widget) => widget is GameSwitch && widget.label == 'Music',
    );
    await tester.tap(musicSwitch);
    await tester.pump();

    expect(container.read(settingsMockProvider).music, isFalse);
  });

  testWidgets('reduce motion toggle is available', (tester) async {
    await pumpRoute(tester, AppRoutes.settingsPath);

    expect(find.text('Reduce motion'), findsOneWidget);
    expect(find.text('Reset progress'), findsWidgets);
    expect(find.text('DiceDoku v1.0.0 (mock)'), findsOneWidget);
  });

  testWidgets('credits render text from the loader', (tester) async {
    await tester.pumpWidget(
      testApp(
        CreditsPage(
          loader: () async => '# Credits\n## Art\n- Dice by the team\n',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Credits'), findsWidgets);
    expect(find.text('ART'), findsOneWidget);
    expect(find.text('Dice by the team'), findsOneWidget);
  });

  testWidgets('credits show an error state and retry', (tester) async {
    await tester.pumpWidget(
      testApp(CreditsPage(loader: () async => throw Exception('missing'))),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Could not load credits'), findsWidgets);
    expect(find.text('Retry'), findsWidgets);
  });
}
