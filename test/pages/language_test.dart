import 'package:disedoku/core/routing/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pages_test_helpers.dart';

/// Taps the first text layer of a button label.
Future<void> tapLabel(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).first);
  await tester.pump();
}

void main() {
  testWidgets('settings opens the language picker and switches the app', (
    tester,
  ) async {
    await pumpRoute(tester, AppRoutes.settingsPath);

    expect(find.text('Language'), findsOneWidget);
    await tapLabel(tester, 'Language');
    await pumpDialog(tester);
    await tester.pump(const Duration(milliseconds: 400));

    // The picker shows each language in its own words.
    expect(find.text('Español'), findsOneWidget);
    expect(find.text('Français'), findsOneWidget);

    await tester.tap(find.text('Español'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    // The whole app speaks Spanish now, and the row shows the choice.
    expect(find.text('Configuración'), findsOneWidget);
    expect(find.text('Idioma'), findsOneWidget);
    expect(find.text('Español'), findsOneWidget);
    // Let the "Language changed" toast finish so no timer stays pending.
    await flushToasts(tester);
  });

  testWidgets('the picker goes back to the device language', (tester) async {
    await pumpRoute(tester, AppRoutes.settingsPath);

    await tapLabel(tester, 'Language');
    await pumpDialog(tester);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Deutsch'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Einstellungen'), findsOneWidget);

    await tapLabel(tester, 'Sprache');
    await pumpDialog(tester);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Gerätesprache'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Settings'), findsOneWidget);
    await flushToasts(tester);
  });
}
