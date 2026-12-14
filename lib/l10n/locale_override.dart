import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_localizations.dart';

/// The language the player picked, or null to follow the device.
///
/// Persistence and the picker arrive in a later step; this is the one source
/// MaterialApp reads.
final NotifierProvider<LocaleOverride, Locale?> localeOverrideProvider =
    NotifierProvider<LocaleOverride, Locale?>(LocaleOverride.new);

class LocaleOverride extends Notifier<Locale?> {
  @override
  Locale? build() {
    // Dev knob: `--dart-define=FORCE_LOCALE=ru` starts the app in a language
    // without a picker tap. Debug builds only.
    const forced = String.fromEnvironment('FORCE_LOCALE');
    if (forced.isEmpty || !kDebugMode) return null;
    final parts = forced.split('-');
    final rest = parts.length > 1 ? parts[1] : null;
    return Locale.fromSubtags(
      languageCode: parts.first,
      scriptCode: rest != null && rest.length == 4 ? rest : null,
      countryCode: rest != null && rest.length == 2 ? rest : null,
    );
  }

  /// Null goes back to the device language.
  void set(Locale? locale) => state = locale;
}

/// Shorthand for the current translations.
extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
