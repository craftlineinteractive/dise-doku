import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_lottie.dart';

Map<String, dynamic> _validMap() => {
      'v': '5.7.4',
      'fr': 30,
      'ip': 0,
      'op': 90,
      'w': 100,
      'h': 100,
      'assets': <dynamic>[],
      'layers': [
        {
          'ddd': 0,
          'ind': 1,
          'ty': 4,
          'nm': 'shape',
          'sr': 1,
          'ks': <String, dynamic>{},
          'ao': 0,
          'ip': 0,
          'op': 90,
          'st': 0,
          'bm': 0,
        },
      ],
    };

List<int> _bytes(Map<String, dynamic> map) => utf8.encode(jsonEncode(map));

LottieFileReport _check(
  Map<String, dynamic> map, {
  String? role = 'confetti_burst',
  int? cap = 3000,
  List<int>? raw,
}) =>
    checkLottieBytes(
      'file.json',
      raw ?? _bytes(map),
      roleLabel: role,
      maxDurationMs: cap,
    );

void main() {
  group('valid fixture', () {
    test('passes and reports duration and fps', () {
      final report = _check(_validMap());
      expect(report.ok, isTrue, reason: report.violations.join('; '));
      expect(report.durationMs, closeTo(3000, 0.01));
      expect(report.frameRate, 30);
    });

    test('loop role has no duration cap', () {
      final map = _validMap()..['op'] = 9000;
      final report = _check(map, role: 'sparkles', cap: null);
      expect(report.ok, isTrue, reason: report.violations.join('; '));
    });
  });

  group('rule failures', () {
    test('invalid JSON', () {
      final report = _check(const {}, raw: utf8.encode('{not json'));
      expect(report.ok, isFalse);
      expect(report.violations.map((v) => v.rule), contains('json'));
    });

    test('too big (> 100 KB)', () {
      final map = _validMap()..['pad'] = 'a' * (maxFileBytes + 1);
      final report = _check(map);
      expect(report.violations.map((v) => v.rule), contains('size'));
    });

    test('embedded base64 image', () {
      final map = _validMap()
        ..['assets'] = [
          {'id': 'img_0', 'w': 10, 'h': 10, 'p': 'data:image/png;base64,AAAA', 'u': ''},
        ];
      final report = _check(map);
      expect(report.violations.map((v) => v.rule), contains('image'));
    });

    test('external image path', () {
      final map = _validMap()
        ..['assets'] = [
          {'id': 'img_0', 'w': 10, 'h': 10, 'p': 'coin.png', 'u': 'images/'},
        ];
      expect(_check(map).violations.map((v) => v.rule), contains('image'));
    });

    test('precomp asset (no image path) is allowed', () {
      final map = _validMap()
        ..['assets'] = [
          {'id': 'comp_0', 'layers': <dynamic>[], 'w': 10, 'h': 10},
        ];
      expect(_check(map).ok, isTrue);
    });

    test('expression key "x" anywhere', () {
      final map = _validMap();
      (map['layers'] as List).first['ks'] = {
        'o': {'x': 'time * 2'},
      };
      final report = _check(map);
      expect(report.violations.map((v) => v.rule), contains('expression'));
    });

    test('3D layer ddd = 1', () {
      final map = _validMap();
      (map['layers'] as List).first['ddd'] = 1;
      final report = _check(map);
      expect(report.violations.map((v) => v.rule), contains('3d-layer'));
    });

    test('too long for the role cap', () {
      final map = _validMap()..['op'] = 300; // 10 s at 30 fps
      final report = _check(map, role: 'heart_refill', cap: 1200);
      expect(report.violations.map((v) => v.rule), contains('duration'));
    });

    test('missing required keys', () {
      final map = _validMap()..remove('layers');
      final report = _check(map);
      expect(report.violations.map((v) => v.rule), contains('keys'));
    });

    test('frame rate above 60', () {
      final map = _validMap()..['fr'] = 61;
      final report = _check(map);
      expect(report.violations.map((v) => v.rule), contains('fps'));
    });

    test('unknown file name', () {
      final report = _check(_validMap(), role: null, cap: null);
      expect(report.violations.map((v) => v.rule), contains('unknown-file'));
    });
  });

  group('folder', () {
    late Directory dir;

    setUp(() => dir = Directory.systemTemp.createTempSync('lottie_check_'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('zero files passes', () {
      final report = checkLottieFolder(dir, roleCaps: repoRoleCaps());
      expect(report.ok, isTrue);
      expect(report.files, isEmpty);
    });

    test('total size over 400 KB fails', () {
      const ops = {
        'confetti_burst': 90,
        'sparkles': 900,
        'chest_open': 75,
        'coins_burst': 66,
        'heart_break': 45,
      };
      for (final entry in ops.entries) {
        final map = _validMap()
          ..['op'] = entry.value
          ..['pad'] = 'a' * 85000;
        File('${dir.path}/${entry.key}.json').writeAsBytesSync(_bytes(map));
      }
      final report = checkLottieFolder(dir, roleCaps: repoRoleCaps());
      expect(report.ok, isFalse);
      expect(report.violations.map((v) => v.rule), contains('total-size'));
    });
  });

  group('repo assets', () {
    test('every shipped file in assets/lottie passes the validator', () {
      final report = checkLottieFolder(
        Directory('assets/lottie'),
        roleCaps: repoRoleCaps(),
      );
      expect(
        report.ok,
        isTrue,
        reason: report.violations.join('\n'),
      );
    });
  });
}
