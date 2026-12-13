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
  Locale? build() => null;

  /// Null goes back to the device language.
  void set(Locale? locale) => state = locale;
}

/// Shorthand for the current translations.
extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
