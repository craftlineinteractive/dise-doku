import 'dart:io';

import 'package:disedoku/core/audio/music_track.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late String credits;

  setUpAll(() {
    credits = File('assets/credits/CREDITS.md').readAsStringSync();
  });

  test('every played music track is listed in CREDITS.md', () {
    for (final track in MusicTrack.values) {
      expect(
        credits,
        contains(track.path),
        reason: '${track.name} (${track.path}) is missing from CREDITS.md',
      );
    }
  });

  test('required SunixMuz attribution text and link are present', () {
    expect(credits, contains('Music by SunixMuz, licensed under CC BY 4.0'));
    expect(credits, contains('https://www.youtube.com/@SunixMuz'));
    expect(credits, contains('CC BY 4.0'));
  });

  test('the music credits file exists and is not empty', () {
    expect(File('assets/credits/CREDITS.md').existsSync(), isTrue);
    expect(credits.trim(), isNotEmpty);
  });
}
