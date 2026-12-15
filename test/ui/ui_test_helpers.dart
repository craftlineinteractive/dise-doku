import 'dart:io';

import 'package:disedoku/core/feedback/ui_feedback.dart';
import 'package:disedoku/core/feedback/ui_feedback_provider.dart';
import 'package:disedoku/core/theme/app_text_styles.dart';
import 'package:disedoku/core/theme/app_theme.dart';
import 'package:disedoku/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records every feedback call so tests can assert on it.
class FakeUiFeedback implements UiFeedback {
  int taps = 0;
  int successes = 0;
  int errors = 0;
  int pops = 0;
  int toggles = 0;
  int dialogsOpened = 0;
  int dialogsClosed = 0;
  int selectionClicks = 0;
  int lightImpacts = 0;
  int mediumImpacts = 0;
  int heavyImpacts = 0;

  @override
  void tap() => taps++;

  @override
  void success() => successes++;

  @override
  void error() => errors++;

  @override
  void pop() => pops++;

  @override
  void toggle({bool? on}) => toggles++;

  @override
  void dialogOpen() => dialogsOpened++;

  @override
  void dialogClose() => dialogsClosed++;

  @override
  void selectionClick() => selectionClicks++;

  @override
  void lightImpact() => lightImpacts++;

  @override
  void mediumImpact() => mediumImpacts++;

  @override
  void heavyImpact() => heavyImpacts++;
}

/// Wraps a widget in the app theme, a ProviderScope and a MaterialApp.
Widget testApp(
  Widget child, {
  UiFeedback? feedback,
}) {
  return ProviderScope(
    overrides: [
      if (feedback != null) uiFeedbackProvider.overrideWithValue(feedback),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // MaterialApp's own DefaultTextStyle is an error style (red monospace
      // with a yellow double underline) for text outside a Material, so give
      // every test the game's body style instead.
      home: DefaultTextStyle(style: AppTextStyles.body, child: child),
    ),
  );
}

/// Loads the bundled fonts so golden tests do not render boxes.
Future<void> loadAppFonts() async {
  final display = FontLoader('LilitaOne')
    ..addFont(_fontBytes('assets/fonts/lilitaone_regular.ttf'));
  await display.load();

  final body = FontLoader('Fredoka')
    ..addFont(_fontBytes('assets/fonts/fredoka_regular.ttf'))
    ..addFont(_fontBytes('assets/fonts/fredoka_medium.ttf'))
    ..addFont(_fontBytes('assets/fonts/fredoka_bold.ttf'));
  await body.load();
}

Future<ByteData> _fontBytes(String path) async {
  final bytes = await File(path).readAsBytes();
  return ByteData.view(bytes.buffer);
}

/// Fixes the surface size so goldens are stable across machines.
void useFixedSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(420, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}
