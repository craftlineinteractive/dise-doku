import 'dart:convert';
import 'dart:io';

import 'package:disedoku/l10n/app_localizations.dart';
import 'package:disedoku/l10n/language_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards the shipped translations: every language of the picker has an ARB
/// file, and that file has exactly the keys of the English template.
/// ARB files carry the tag with an underscore (gen-l10n reads a dash as a
/// file extension).
String _fileName(String tag) => 'app_${tag.replaceAll('-', '_')}.arb';

String _path(String tag) => 'lib/l10n/${_fileName(tag)}';

void main() {
  final template =
      jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
          as Map<String, dynamic>;
  final keys = <String>[
    for (final key in template.keys)
      if (!key.startsWith('@')) key,
  ];

  test('the catalog holds every language once, English first', () {
    expect(appLanguages.length, greaterThanOrEqualTo(40));
    expect(appLanguages.first.locale.languageCode, 'en');
    final tags = appLanguages.map((language) => language.tag).toSet();
    expect(tags.length, appLanguages.length, reason: 'a language repeats');
  });

  test('every shipped language has a complete ARB file', () {
    // The picker offers exactly the languages the build supports, so every
    // one of them must carry every key of the template.
    for (final locale in AppLocalizations.supportedLocales) {
      final language = languageFor(locale);
      expect(language, isNotNull, reason: '$locale is not in the catalog');
      final file = File('lib/l10n/${_fileName(language!.tag)}');
      expect(file.existsSync(), isTrue, reason: '${language.tag} has no ARB');
      final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final missing = keys.where((key) => !data.containsKey(key)).toList();
      expect(missing, isEmpty, reason: '${language.tag} misses $missing');
      expect(data['@@locale'], language.tag.replaceAll('-', '_'));
    }
  });

  test('no translation keeps an English placeholder token or lost a value', () {
    for (final language in appLanguages) {
      if (language.tag == 'en') continue;
      if (!AppLocalizations.supportedLocales.contains(language.locale)) {
        continue;
      }
      final data =
          jsonDecode(File(_path(language.tag)).readAsStringSync())
              as Map<String, dynamic>;
      for (final key in keys) {
        final value = data[key];
        expect(value, isA<String>(), reason: '${language.tag}:$key');
        expect(value, isNotEmpty, reason: '${language.tag}:$key is empty');
        expect(
          (value as String).contains('ZXQ'),
          isFalse,
          reason: '${language.tag}:$key kept a translator token',
        );
      }
    }
  });

  test('every placeholder of the template is in every translation', () {
    final placeholder = RegExp(r'\{[a-zA-Z0-9_]+\}');
    for (final language in appLanguages) {
      if (language.tag == 'en') continue;
      if (!AppLocalizations.supportedLocales.contains(language.locale)) {
        continue;
      }
      final data =
          jsonDecode(File(_path(language.tag)).readAsStringSync())
              as Map<String, dynamic>;
      for (final key in keys) {
        final expected = placeholder.allMatches(template[key] as String).length;
        final found = placeholder.allMatches(data[key] as String).length;
        expect(
          found,
          expected,
          reason: '${language.tag}:$key placeholder count',
        );
      }
    }
  });
}
