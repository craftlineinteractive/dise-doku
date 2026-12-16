import 'package:disedoku/core/audio/audio_providers.dart';
import 'package:disedoku/core/audio/jingle.dart';
import 'package:disedoku/core/audio/music_track.dart';
import 'package:disedoku/core/audio/sfx.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/features/settings/application/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../pages/pages_test_helpers.dart';
import 'fakes.dart';

void main() {
  Future<(FakeAudioService, FakeSoundPlayerFactory)> pumpLab(
    WidgetTester tester,
  ) async {
    final audio = FakeAudioService()
      ..jingleDurations = {Jingle.win: const Duration(milliseconds: 900)};
    final factory = FakeSoundPlayerFactory();
    await pumpRoute(
      tester,
      AppRoutes.soundLabPath,
      overrides: [
        audioServiceProvider.overrideWithValue(audio),
        soundPlayerFactoryProvider.overrideWithValue(factory),
      ],
    );
    return (audio, factory);
  }

  testWidgets('sound lab builds with a fake audio service', (tester) async {
    final (audio, factory) = await pumpLab(tester);
    expect(find.text('Sound lab'), findsOneWidget);
    expect(find.text('win: 900 ms'), findsOneWidget);
    expect(factory.players, isEmpty);

    final choices = tester.widget<SelectableText>(
      find.byKey(const ValueKey('sound-lab-choices')),
    );
    expect(choices.data, contains('Sfx.tap: SfxVariant.main,'));
    expect(audio.preloads, 0);
  });

  testWidgets('music controls and jingles call the audio service', (
    tester,
  ) async {
    final (audio, _) = await pumpLab(tester);

    await tester.tap(find.byKey(const ValueKey('sound-lab-music-play')));
    await tester.pump();
    expect(audio.screenMusic.last, MusicTrack.menu);

    await tester.tap(find.byKey(const ValueKey('sound-lab-music-next')));
    await tester.pump();
    expect(audio.screenMusic.last, MusicTrack.gameA);

    await tester.tap(find.byKey(const ValueKey('sound-lab-music-jump')));
    await tester.pump();
    expect(audio.musicJumps, [const Duration(seconds: 2)]);

    await tester.tap(find.byKey(const ValueKey('sound-lab-music-stop')));
    await tester.pump();
    expect(audio.screenMusic.last, isNull);

    await tester.ensureVisible(
      find.byKey(const ValueKey('sound-lab-jingle-win')),
    );
    await tester.tap(find.byKey(const ValueKey('sound-lab-jingle-win')));
    await tester.pump();
    expect(audio.jingles, [Jingle.win]);
  });

  testWidgets('variant buttons play through the preview player', (
    tester,
  ) async {
    final (_, factory) = await pumpLab(tester);

    await tester.ensureVisible(
      find.byKey(const ValueKey('sound-lab-sfx-tap-alt1')),
    );
    await tester.pump();
    await tester.tap(
      find.byKey(const ValueKey('sound-lab-sfx-tap-alt1')),
    );
    await tester.pump();
    expect(factory.players, hasLength(1));
    expect(factory.players.single.sources, [Sfx.tap.alt1Path]);
    expect(factory.players.single.plays, 1);

    await tester.tap(
      find.byKey(const ValueKey('sound-lab-sfx-tap-alt2')),
    );
    await tester.pump();
    expect(factory.players.single.sources.last, Sfx.tap.alt2Path);
    expect(factory.players.single.plays, 2);

    final choices = tester.widget<SelectableText>(
      find.byKey(const ValueKey('sound-lab-choices')),
    );
    expect(choices.data, contains('Sfx.tap: SfxVariant.alt2,'));
    expect(find.textContaining('duration: not reported'), findsOneWidget);
  });

  testWidgets('switches change settings and degrade the service', (
    tester,
  ) async {
    final (audio, _) = await pumpLab(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.text('Sound lab')),
    );

    await tester.tap(find.byKey(const ValueKey('sound-lab-sfx-switch')));
    await tester.pump();
    expect(container.read(settingsProvider).sfx, isFalse);

    await tester.tap(find.byKey(const ValueKey('sound-lab-music-switch')));
    await tester.pump();
    expect(container.read(settingsProvider).music, isFalse);

    await tester.tap(find.byKey(const ValueKey('sound-lab-degraded-switch')));
    await tester.pump();
    expect(audio.degraded, isTrue);
    expect(find.text('degraded: true'), findsOneWidget);
  });
}
