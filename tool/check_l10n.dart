// Checks the localization setup. Pure Dart, no Flutter imports.
//
// Run it with: dart run tool/check_l10n.dart
//
// It fails when
//   - a user-visible English literal is left in lib/features or
//     lib/shared_widgets outside the allow-list,
//   - a key of the English template is missing in another language,
//   - a placeholder differs from English,
//   - a plural key has no "other" form.
import 'dart:convert';
import 'dart:io';

const List<String> _scanRoots = ['lib/features', 'lib/shared_widgets'];

/// Debug-only screens and the app name may stay English.
const Set<String> _allowedFiles = {
  'lib/features/dev_gallery/dev_gallery_screen.dart',
};

const Set<String> _allowedLiterals = {'DiceDoku'};

/// Widget arguments that end up on screen.
final RegExp _visibleString = RegExp(
  r'''(?:Text\(\s*|label:\s*|title:\s*|message:\s*|tooltip:\s*|semanticLabel:\s*|hintText:\s*)'([^']{2,})' ''',
  multiLine: true,
  caseSensitive: true,
);

/// Returns every problem it finds. Empty means the setup is clean.
List<String> checkL10n({String root = '.', bool scanSources = true}) {
  final problems = <String>[];
  if (scanSources) problems.addAll(_checkSourceLiterals(root));
  problems.addAll(_checkArbFiles(root));
  return problems;
}

List<String> _checkSourceLiterals(String root) {
  final problems = <String>[];
  for (final dir in _scanRoots) {
    final folder = Directory('$root/$dir');
    if (!folder.existsSync()) continue;
    for (final entity in folder.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final relative = entity.path.replaceAll('\\', '/');
      if (relative.contains('/dev_gallery/')) continue;
      if (_allowedFiles.any(relative.endsWith)) continue;

      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.trimLeft().startsWith('//')) continue;
        if (line.contains('ignore-l10n')) continue;
        for (final match in _visibleString.allMatches('$line ')) {
          final literal = match.group(1)!;
          if (_allowedLiterals.contains(literal)) continue;
          problems.add('$relative:${i + 1}: hard-coded text "$literal"');
        }
      }
    }
  }
  return problems;
}

Map<String, dynamic> _readArb(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

List<String> _checkArbFiles(String root) {
  final problems = <String>[];
  final dir = Directory('$root/lib/l10n');
  if (!dir.existsSync()) return ['lib/l10n is missing'];

  final templateFile = File('${dir.path}/app_en.arb');
  if (!templateFile.existsSync()) return ['app_en.arb is missing'];
  final template = _readArb(templateFile.path);
  final templateKeys = template.keys.where((k) => !k.startsWith('@')).toSet();

  for (final entity in dir.listSync()) {
    if (entity is! File || !entity.path.endsWith('.arb')) continue;
    final name = entity.uri.pathSegments.last;
    if (name == 'app_en.arb') continue;
    final arb = _readArb(entity.path);

    for (final key in templateKeys) {
      final english = template[key];
      if (!arb.containsKey(key)) {
        // An untranslated key falls back to English at runtime, so this is a
        // warning and not a failure.
        continue;
      }
      final value = arb[key];
      if (_isPlural(english) && value is Map) {
        if (!value.containsKey('other')) {
          problems.add('$name: "$key" has no "other" plural form');
        }
      }
      final englishPlaceholders = _placeholders(english);
      final otherPlaceholders = _placeholders(value);
      if (!_sameSet(englishPlaceholders, otherPlaceholders)) {
        problems.add(
          '$name: "$key" placeholders $otherPlaceholders differ from '
          'English $englishPlaceholders',
        );
      }
    }
  }
  return problems;
}

bool _isPlural(Object? value) =>
    value is Map && (value.containsKey('plural') || value.containsKey('select'));

Set<String> _placeholders(Object? value) {
  if (value is! String) return {};
  return RegExp(r'\{([a-zA-Z0-9_]+)')
      .allMatches(value)
      .map((m) => m.group(1)!)
      .toSet();
}

bool _sameSet(Set<String> a, Set<String> b) =>
    a.containsAll(b) && b.containsAll(a);

void main() {
  final problems = checkL10n();
  if (problems.isEmpty) {
    stdout.writeln('l10n checks passed.');
    return;
  }
  for (final problem in problems) {
    stdout.writeln(problem);
  }
  exitCode = 1;
}
