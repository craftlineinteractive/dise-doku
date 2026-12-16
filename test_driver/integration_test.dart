import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Saves the screenshots of the Part B device pass into docs/reference/.
Future<void> main() async {
  await integrationDriver(
    onScreenshot: (String name, List<int> bytes, [Map<String, Object?>? _]) async {
      final file = File(
        name.startsWith('save_') || name.startsWith('audio_')
            ? 'docs/reference/$name.png'
            : 'docs/reference/part_b_$name.png',
      );
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes);
      return true;
    },
  );
}
