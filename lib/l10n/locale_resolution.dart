import 'package:flutter/widgets.dart';

/// Picks the app language from the device locale.
///
/// Order: an exact script match, then an exact country match (pt-BR and
/// pt-PT stay apart), then the Chinese script family (Hans or Hant), then the
/// bare language (nb, fil, he, ...), then English.
Locale resolveAppLocale(Locale? device, Iterable<Locale> supported) {
  final list = supported.toList();
  if (list.isEmpty) return const Locale('en');
  if (device == null) return list.first;

  for (final locale in list) {
    if (locale.languageCode == device.languageCode &&
        device.scriptCode != null &&
        locale.scriptCode == device.scriptCode) {
      return locale;
    }
  }

  for (final locale in list) {
    if (locale.languageCode == device.languageCode &&
        device.countryCode != null &&
        locale.countryCode == device.countryCode) {
      return locale;
    }
  }

  if (device.languageCode == 'zh') {
    final traditional = const {'TW', 'HK', 'MO'}.contains(device.countryCode);
    final family = traditional ? 'Hant' : 'Hans';
    for (final locale in list) {
      final tag = locale.scriptCode ?? locale.countryCode;
      if (locale.languageCode == 'zh' && tag == family) return locale;
    }
  }

  for (final locale in list) {
    if (locale.languageCode == device.languageCode) return locale;
  }

  return const Locale('en');
}
