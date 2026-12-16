// Pure Dart validator for the files in assets/lottie/.
//
// Run: dart run tool/check_lottie.dart
// Rules: valid JSON with the required Lottie keys, at most 100 KB per file and
// 400 KB total, no embedded or external raster images in "assets", duration at
// most the role cap, frame rate 0 < fr <= 60, no expressions ("x" key) and no
// 3D layers (ddd = 1).
import 'dart:convert';
import 'dart:io';

/// A single rule failure.
class LottieViolation {
  const LottieViolation(this.file, this.rule, this.detail);

  final String file;
  final String rule;
  final String detail;

  @override
  String toString() => '$file: $rule ($detail)';
}

/// Result of checking one file.
class LottieFileReport {
  const LottieFileReport({
    required this.file,
    required this.bytes,
    required this.ok,
    required this.durationMs,
    required this.frameRate,
    required this.violations,
  });

  final String file;
  final int bytes;
  final bool ok;
  final double? durationMs;
  final double? frameRate;
  final List<LottieViolation> violations;
}

/// Result of checking the whole folder.
class LottieFolderReport {
  const LottieFolderReport({required this.files, required this.totalBytes});

  final List<LottieFileReport> files;
  final int totalBytes;

  bool get ok => files.every((f) => f.ok);
  List<LottieViolation> get violations =>
      [for (final f in files) ...f.violations];
}

const int maxFileBytes = 100 * 1024;
const int maxTotalBytes = 400 * 1024;
const double maxFrameRate = 60;

/// Checks one file's contents for [role] (role may be null for an unknown file).
LottieFileReport checkLottieBytes(
  String fileName,
  List<int> bytes, {
  required String? roleLabel,
  int? maxDurationMs,
}) {
  final violations = <LottieViolation>[];
  void fail(String rule, String detail) =>
      violations.add(LottieViolation(fileName, rule, detail));

  if (roleLabel == null) {
    fail('unknown-file', 'file name does not match a LottieRole');
  }
  if (bytes.length > maxFileBytes) {
    fail('size', '${bytes.length} bytes > $maxFileBytes');
  }

  Object? decoded;
  try {
    decoded = jsonDecode(utf8.decode(bytes));
  } catch (error) {
    fail('json', 'invalid JSON: $error');
  }

  double? durationMs;
  double? frameRate;
  if (decoded != null) {
    if (decoded is! Map<String, dynamic>) {
      fail('json', 'root must be a JSON object');
    } else {
      final root = decoded;
      for (final key in const ['v', 'fr', 'ip', 'op', 'w', 'h', 'layers']) {
        if (!root.containsKey(key)) fail('keys', 'missing required key "$key"');
      }
      final fr = root['fr'];
      final ip = root['ip'];
      final op = root['op'];
      final w = root['w'];
      final h = root['h'];
      if (fr is! num || fr <= 0) {
        fail('fps', 'fr must be a positive number');
      } else {
        frameRate = fr.toDouble();
        if (frameRate > maxFrameRate) {
          fail('fps', '$frameRate > $maxFrameRate');
        }
      }
      if (ip is! num || op is! num) {
        fail('keys', 'ip and op must be numbers');
      } else if (frameRate != null) {
        durationMs = (op - ip) / frameRate * 1000;
        if (durationMs < 0) fail('duration', 'op is before ip');
        if (maxDurationMs != null && durationMs > maxDurationMs) {
          fail('duration', '${durationMs.round()} ms > $maxDurationMs ms');
        }
      }
      if (w is! num || w <= 0 || h is! num || h <= 0) {
        fail('keys', 'w and h must be positive numbers');
      }
      if (root['layers'] is! List) {
        fail('keys', 'layers must be a list');
      }
      _checkImages(root, fail);
      _checkExpressions(decoded, fail);
      _check3dLayers(decoded, fail);
    }
  }

  return LottieFileReport(
    file: fileName,
    bytes: bytes.length,
    ok: violations.isEmpty,
    durationMs: durationMs,
    frameRate: frameRate,
    violations: violations,
  );
}

void _checkImages(Map<String, dynamic> root, void Function(String, String) fail) {
  final assets = root['assets'];
  if (assets is! List) return;
  for (final asset in assets) {
    if (asset is! Map) continue;
    final p = asset['p'];
    if (p is String && p.trim().isNotEmpty) {
      final what = p.startsWith('data:') ? 'embedded base64 image' : 'external image';
      fail('image', '$what in assets ("${p.length > 32 ? '${p.substring(0, 32)}...' : p}")');
    }
  }
}

void _checkExpressions(Object? node, void Function(String, String) fail) {
  if (node is Map) {
    if (node.containsKey('x')) {
      fail('expression', 'found an "x" expression key');
      return;
    }
    for (final value in node.values) {
      _checkExpressions(value, fail);
    }
  } else if (node is List) {
    for (final value in node) {
      _checkExpressions(value, fail);
    }
  }
}

void _check3dLayers(Object? node, void Function(String, String) fail) {
  if (node is Map) {
    if (node['ddd'] == 1 || node['ddd'] == true) {
      fail('3d-layer', 'layer has ddd = 1');
      return;
    }
    for (final value in node.values) {
      _check3dLayers(value, fail);
    }
  } else if (node is List) {
    for (final value in node) {
      _check3dLayers(value, fail);
    }
  }
}

/// Checks every `.json` file in [directory] against the role table.
LottieFolderReport checkLottieFolder(
  Directory directory, {
  required Map<String, int?> roleCaps,
}) {
  final files = <LottieFileReport>[];
  var total = 0;
  if (directory.existsSync()) {
    final entries = directory
        .listSync()
        .whereType<File>()
        .where((f) => f.path.toLowerCase().endsWith('.json'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final file in entries) {
      final name = file.uri.pathSegments.last;
      final bytes = file.readAsBytesSync();
      total += bytes.length;
      final role = roleCaps.containsKey(name.replaceAll('.json', ''))
          ? name.replaceAll('.json', '')
          : null;
      files.add(
        checkLottieBytes(
          name,
          bytes,
          roleLabel: role,
          maxDurationMs: role == null ? null : roleCaps[role],
        ),
      );
    }
  }
  if (total > maxTotalBytes) {
    final report = LottieFileReport(
      file: 'assets/lottie/',
      bytes: total,
      ok: false,
      durationMs: null,
      frameRate: null,
      violations: [
        LottieViolation(
          'assets/lottie/',
          'total-size',
          '$total bytes > $maxTotalBytes',
        ),
      ],
    );
    files.add(report);
  }
  return LottieFolderReport(files: files, totalBytes: total);
}

/// Role caps for the repo validator. Kept here so this tool stays pure Dart.
Map<String, int?> repoRoleCaps() => const {
      'confetti_burst': 3000,
      'sparkles': null,
      'chest_open': 2500,
      'coins_burst': 2200,
      'heart_break': 1500,
      'heart_refill': 1200,
      'tutorial_hand': null,
    };

String formatReport(LottieFolderReport report) {
  final buffer = StringBuffer();
  buffer.writeln('file                 size      duration   fps    status');
  for (final f in report.files) {
    final duration = f.durationMs == null ? '-' : '${f.durationMs!.round()} ms';
    final fps = f.frameRate == null ? '-' : f.frameRate!.toStringAsFixed(1);
    buffer.writeln(
      '${f.file.padRight(20)} ${f.bytes.toString().padLeft(7)} B '
      '${duration.padLeft(10)} ${fps.padLeft(6)}   ${f.ok ? 'OK' : 'FAIL'}',
    );
    for (final v in f.violations) {
      buffer.writeln('  - ${v.rule}: ${v.detail}');
    }
  }
  if (report.files.isEmpty) buffer.writeln('(no files)');
  buffer.writeln('total: ${report.totalBytes} bytes / $maxTotalBytes');
  return buffer.toString();
}

void main(List<String> args) {
  final dir = Directory(args.isEmpty ? 'assets/lottie' : args.first);
  final report = checkLottieFolder(dir, roleCaps: repoRoleCaps());
  stdout.write(formatReport(report));
  if (!report.ok) exitCode = 1;
}
