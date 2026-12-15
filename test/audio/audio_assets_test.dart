import 'dart:io';

import 'package:disedoku/core/audio/jingle.dart';
import 'package:disedoku/core/audio/music_track.dart';
import 'package:disedoku/core/audio/sfx.dart';
import 'package:disedoku/core/audio/sfx_choices.dart';
import 'package:disedoku/core/constants/app_assets.dart' as assets;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SFX roles and variants', () {
    test('every Sfx role has main plus two alternate files on disk', () {
      for (final sfx in Sfx.values) {
        expect(File(sfx.path).existsSync(), isTrue, reason: sfx.path);
        expect(File(sfx.alt1Path).existsSync(), isTrue, reason: sfx.alt1Path);
        expect(File(sfx.alt2Path).existsSync(), isTrue, reason: sfx.alt2Path);
      }
    });

    test('alternate paths live under sfx_alternates and are unique', () {
      final all = <String>[
        for (final sfx in Sfx.values) ...[sfx.alt1Path, sfx.alt2Path],
      ];
      expect(all.length, Sfx.values.length * 2);
      expect(all.toSet().length, all.length);
      for (final path in all) {
        expect(
          path.startsWith('assets/audio/sfx_alternates/'),
          isTrue,
          reason: path,
        );
      }
      expect(assets.AppAssets.sfxAlternates.all.toSet(), all.toSet());
      expect(assets.AppAssets.sfxAlternates.all.length, all.length);
    });

    test('sfx_choices covers every role', () {
      expect(sfxChoices.keys.toSet(), Sfx.values.toSet());
    });

    test('the chosen path follows sfxChoices for every role', () {
      for (final sfx in Sfx.values) {
        final variant = sfxChoices[sfx]!;
        expect(chosenPathFor(sfx), pathForVariant(sfx, variant));
        expect(
          chosenPathFor(sfx),
          switch (variant) {
            SfxVariant.main => sfx.path,
            SfxVariant.alt1 => sfx.alt1Path,
            SfxVariant.alt2 => sfx.alt2Path,
          },
        );
        expect(File(chosenPathFor(sfx)).existsSync(), isTrue);
      }
    });

    test('the default choices are all main', () {
      for (final sfx in Sfx.values) {
        expect(sfxChoices[sfx], SfxVariant.main, reason: sfx.name);
      }
    });

    test('pathsForVariant resolves main, alt1 and alt2', () {
      final sfx = Sfx.values.first;
      expect(pathForVariant(sfx, SfxVariant.main), sfx.path);
      expect(pathForVariant(sfx, SfxVariant.alt1), sfx.alt1Path);
      expect(pathForVariant(sfx, SfxVariant.alt2), sfx.alt2Path);
    });
  });

  group('bundled audio assets', () {
    test('every alternate SFX is registered and loadable from the bundle', () async {
      for (final sfx in Sfx.values) {
        final alt1 = await rootBundle.load(sfx.alt1Path);
        final alt2 = await rootBundle.load(sfx.alt2Path);
        expect(alt1.lengthInBytes, greaterThan(0), reason: sfx.alt1Path);
        expect(alt2.lengthInBytes, greaterThan(0), reason: sfx.alt2Path);
      }
    });

    test('every main SFX is registered and loadable from the bundle', () async {
      for (final sfx in Sfx.values) {
        final data = await rootBundle.load(sfx.path);
        expect(data.lengthInBytes, greaterThan(0), reason: sfx.path);
      }
    });

    test('every jingle exists and loads from the bundle', () async {
      for (final jingle in Jingle.values) {
        expect(File(jingle.path).existsSync(), isTrue, reason: jingle.path);
        final data = await rootBundle.load(jingle.path);
        expect(data.lengthInBytes, greaterThan(0), reason: jingle.path);
      }
    });

    test('every music track exists on disk under the music folder', () {
      for (final track in MusicTrack.values) {
        expect(File(track.path).existsSync(), isTrue, reason: track.path);
        expect(track.path.startsWith('assets/audio/music/'), isTrue);
      }
    });

    test('the three music tracks are distinct files', () {
      final paths = MusicTrack.values.map((t) => t.path).toSet();
      expect(paths.length, MusicTrack.values.length);
    });
  });
}
