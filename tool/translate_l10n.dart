// Translates lib/l10n/app_en.arb into every language of the catalog.
//
// Run it with: dart run tool/translate_l10n.dart
// Redo all:    dart run tool/translate_l10n.dart --force
// Check only:  dart run tool/translate_l10n.dart --check
//
// The build-time helper keeps the work in one place:
//   - placeholders ({count}) and every digit run are swapped for ZXQnQZX
//     tokens, so the translator cannot change them,
//   - a fixed line of "@@" marks the border between two strings,
//   - keys are batched 20 at a time,
//   - the English text is never translated (it is the template).
//
// The output is one ARB file per language with the same keys. Descriptions are
// copied from the template so a translator always has the context.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

const String _source = 'lib/l10n/app_en.arb';
const String _separator = '\n@@\n';
const int _batch = 20;

/// Locale tags of lib/l10n/language_catalog.dart, in picker order.
const List<String> _tags = [
  'es',
  'pt-BR',
  'pt-PT',
  'fr',
  'de',
  'it',
  'nl',
  'ru',
  'uk',
  'pl',
  'cs',
  'sk',
  'hu',
  'ro',
  'bg',
  'el',
  'tr',
  'sv',
  'nb',
  'da',
  'fi',
  'hr',
  'sr',
  'ca',
  'hi',
  'gu',
  'bn',
  'mr',
  'ta',
  'te',
  'ur',
  'ar',
  'fa',
  'he',
  'zh-Hans',
  'zh-Hant',
  'ja',
  'ko',
  'id',
  'ms',
  'vi',
  'th',
  'fil',
];

/// Sets "@@locale" of every file from its own name. gen-l10n refuses a file
/// whose tag and name disagree.
void repairLocales() {
  final folder = Directory('lib/l10n');
  if (!folder.existsSync()) return;
  for (final entity in folder.listSync()) {
    if (entity is! File || !entity.path.endsWith('.arb')) continue;
    final name = entity.path.replaceAll('\\', '/').split('/').last;
    if (name == 'app_en.arb') continue;
    final tag = name.substring('app_'.length, name.length - '.arb'.length);
    final fileTag = _fileTag(tag);
    final data = jsonDecode(entity.readAsStringSync()) as Map<String, dynamic>;
    final target = File('lib/l10n/app_$fileTag.arb');
    if (data['@@locale'] != fileTag) {
      data['@@locale'] = fileTag;
      target.writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(data)}\n',
      );
      stdout.writeln('$tag: locale tag fixed');
    } else if (target.path != entity.path) {
      entity.renameSync(target.path);
      stdout.writeln('$tag: renamed');
    }
  }
}

/// Keeps a translation only when it still carries exactly the placeholders of
/// the English text. Anything else falls back to English, so the app never
/// shows a raw token or a missing number.
void repairPlaceholders() {
  final template =
      jsonDecode(File(_source).readAsStringSync()) as Map<String, dynamic>;
  final placeholder = RegExp(r'\{[a-zA-Z0-9_]+\}');
  final folder = Directory('lib/l10n');
  for (final entity in folder.listSync()) {
    if (entity is! File || !entity.path.endsWith('.arb')) continue;
    final name = entity.path.replaceAll('\\', '/').split('/').last;
    if (name == 'app_en.arb') continue;
    final data = jsonDecode(entity.readAsStringSync()) as Map<String, dynamic>;
    var changed = 0;
    for (final entry in template.entries) {
      if (entry.key.startsWith('@')) continue;
      final english = entry.value as String;
      final value = data[entry.key];
      if (value is! String) continue;
      final expected = placeholder.allMatches(english).length;
      final found = placeholder.allMatches(value).length;
      if (expected != found || value.contains('ZXQ')) {
        data[entry.key] = english;
        changed++;
      }
    }
    if (changed == 0) continue;
    entity.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(data)}\n',
    );
    stdout.writeln('$name: $changed values kept in English');
  }
}

Future<void> main(List<String> args) async {
  final check = args.contains('--check');
  repairLocales();
  repairPlaceholders();
  final file = File(_source);
  if (!file.existsSync()) {
    stderr.writeln('Missing $_source');
    exit(1);
  }
  final template = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final keys = <String>[
    for (final entry in template.entries)
      if (!entry.key.startsWith('@')) entry.key,
  ];

  stdout.writeln('${keys.length} keys, ${_tags.length} languages');

  if (check) {
    var missing = 0;
    for (final tag in _tags) {
      final out = File(_pathFor(tag));
      if (!out.existsSync()) {
        stdout.writeln('$tag: no file');
        missing++;
        continue;
      }
      final data = jsonDecode(out.readAsStringSync()) as Map<String, dynamic>;
      final gone = keys.where((key) => !data.containsKey(key)).length;
      stdout.writeln('$tag: ${gone == 0 ? 'complete' : '$gone missing'}');
      if (gone != 0) missing++;
    }
    exit(missing == 0 ? 0 : 1);
  }

  final force = args.contains('--force');
  for (final tag in _tags) {
    // A stopped run keeps the files it finished; start it again to go on.
    if (!force && File(_pathFor(tag)).existsSync()) {
      stdout.writeln('$tag: kept');
      continue;
    }
    final translations = <String, String>{};
    for (var i = 0; i < keys.length; i += _batch) {
      final slice = keys.sublist(i, i + _batch > keys.length ? keys.length : i + _batch);
      final tokens = <String, String>{};
      final texts = <String>[];

      String protect(String text) => text.replaceAllMapped(
        RegExp(r'\{[a-zA-Z0-9_]+\}|\d+'),
        (match) {
          final name = 'ZXQ${tokens.length}QZX';
          tokens[name] = match.group(0)!;
          return name;
        },
      );

      for (final key in slice) {
        texts.add(protect(template[key] as String));
      }

      final translated = await _translate(texts.join(_separator), tag);
      final parts = translated.split(_separator);
      if (parts.length != slice.length) {
        stderr.writeln('$tag: batch of ${slice.length} came back as ${parts.length}');
        for (var p = 0; p < slice.length; p++) {
          final fallback = texts[p];
          translations[slice[p]] = _restore(fallback, tokens);
        }
        continue;
      }
      for (var p = 0; p < slice.length; p++) {
        translations[slice[p]] = _restore(parts[p].trim(), tokens);
      }
      // The public endpoint throttles a fast client.
      await Future<void>.delayed(const Duration(milliseconds: 700));
    }

    final output = <String, dynamic>{'@@locale': _fileTag(tag)};
    for (final entry in template.entries) {
      // "@@locale" of the template must never win over the file's own tag.
      if (entry.key.startsWith('@@')) continue;
      if (entry.key.startsWith('@')) {
        // Keep the description of the key that follows it.
        output[entry.key] = entry.value;
        continue;
      }
      output[entry.key] = translations[entry.key] ?? entry.value;
    }
    final target = File(_pathFor(tag));
    target.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(output)}\n',
    );
    stdout.writeln('$tag: ${translations.length} strings');
  }
}

String _restore(String text, Map<String, String> tokens) {
  var out = text;
  for (final entry in tokens.entries) {
    out = out.replaceAll(entry.key, entry.value);
  }
  return out;
}

/// gen-l10n compares the tag in the file name with @@locale, and a dash in
/// the name reads as a file extension, so a tag is always written with an
/// underscore: `pt-BR` becomes `pt_BR`.
String _fileTag(String tag) => tag.replaceAll('-', '_');

String _pathFor(String tag) => 'lib/l10n/app_${_fileTag(tag)}.arb';

/// One request to the public translate endpoint. The text travels in the query
/// string: a batch of 20 short strings stays well under any URL limit, and a
/// POST is not followed across the endpoint's redirects.
Future<String> _translate(String text, String tag) async {
  final language = tag.replaceAll('-', '_');
  Object? lastError;
  for (var attempt = 1; attempt <= 4; attempt++) {
    final client = HttpClient();
    try {
      final uri = Uri.https('translate.googleapis.com', '/translate_a/single', {
        'client': 'gtx',
        'sl': 'en',
        'tl': language,
        'dt': 't',
        'q': text,
      });
      final request = await client.getUrl(uri);
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode} for $tag');
      }
      final decoded = jsonDecode(body) as List<dynamic>;
      final first = decoded.first as List<dynamic>;
      final buffer = StringBuffer();
      for (final segment in first) {
        buffer.write((segment as List<dynamic>).first as String);
      }
      return buffer.toString();
    } catch (error) {
      lastError = error;
      // 429 means too fast: wait long enough for the quota to refill.
      await Future<void>.delayed(Duration(seconds: attempt * 8));
    } finally {
      client.close(force: true);
    }
  }
  throw HttpException('translation failed for $tag: $lastError');
}
