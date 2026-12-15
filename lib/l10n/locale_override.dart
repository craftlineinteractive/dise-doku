import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/application/settings_controller.dart';
import 'app_localizations.dart';

/// The saved language tag loaded by bootstrap, or null for device language.
final Provider<String?> initialLocaleTagProvider = Provider<String?>(
  (ref) => null,
);

/// Turns a saved tag such as `pt-BR` or `zh-Hans` back into a [Locale].
Locale? localeFromTag(String? tag) {
  if (tag == null || tag.isEmpty) return null;
  final parts = tag.split('-');
  final rest = parts.length > 1 ? parts[1] : null;
  return Locale.fromSubtags(
    languageCode: parts.first,
    scriptCode: rest != null && rest.length == 4 ? rest : null,
    countryCode: rest != null && rest.length == 2 ? rest : null,
  );
}

/// The language the player picked, or null to follow the device.
final NotifierProvider<LocaleOverride, Locale?> localeOverrideProvider =
    NotifierProvider<LocaleOverride, Locale?>(LocaleOverride.new);

class LocaleOverride extends Notifier<Locale?> {
  @override
  Locale? build() {
    // Dev knob: `--dart-define=FORCE_LOCALE=ru` starts the app in a language
    // without a picker tap. Debug builds only.
    const forced = String.fromEnvironment('FORCE_LOCALE');
    if (forced.isNotEmpty && kDebugMode) return localeFromTag(forced);
    return localeFromTag(ref.watch(initialLocaleTagProvider));
  }

  /// Null goes back to the device language. The choice is saved.
  void set(Locale? locale) {
    state = locale;
    final tag = locale?.toLanguageTag();
    ref.read(localeRepositoryProvider).save(tag);
  }
}

/// Shorthand for the current translations.
extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
