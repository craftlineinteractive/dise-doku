import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every shipped Lottie file has a credit entry in CREDITS.md', () {
    final dir = Directory('assets/lottie');
    if (!dir.existsSync()) return;
    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.toLowerCase().endsWith('.json'))
        .toList();
    if (files.isEmpty) return;
    final credits = File('assets/credits/CREDITS.md').readAsStringSync();
    for (final file in files) {
      final name = file.uri.pathSegments.last;
      expect(
        credits,
        contains('assets/lottie/$name'),
        reason: 'missing credit entry for $name in assets/credits/CREDITS.md',
      );
      expect(
        credits,
        contains('Author'),
        reason: 'credit entry for $name needs an author',
      );
    }
  });

  test('CREDITS.md has a Lottie section', () {
    final credits = File('assets/credits/CREDITS.md').readAsStringSync();
    expect(credits, contains('## Lottie animations'));
  });
}
