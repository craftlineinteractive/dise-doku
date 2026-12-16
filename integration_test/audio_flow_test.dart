import 'dart:io';

import 'package:disedoku/core/audio/app_audio_service.dart';
import 'package:disedoku/core/audio/audio_providers.dart';
import 'package:disedoku/core/audio/jingle.dart';
import 'package:disedoku/core/audio/music_track.dart';
import 'package:disedoku/core/audio/sfx.dart';
import 'package:disedoku/core/feedback/audio_ui_feedback.dart';
import 'package:disedoku/core/feedback/haptic_ui_feedback.dart';
import 'package:disedoku/core/feedback/ui_feedback_provider.dart';
import 'package:disedoku/core/routing/app_routes.dart';
import 'package:disedoku/core/time/clock_provider.dart';
import 'package:disedoku/features/home/presentation/pages/home_page.dart';
import 'package:disedoku/features/settings/application/settings_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';

import 'app_harness.dart';

/// Real audio on the emulator. Run with no INITIAL_ROUTE, so the splash runs
/// its real preload:
/// flutter test integration_test/audio_flow_test.dart -d emulator-5554
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpFor(WidgetTester tester, Duration total) async {
    const step = Duration(milliseconds: 100);
    var elapsed = Duration.zero;
    while (elapsed < total) {
      await tester.pump(step);
      elapsed += step;
    }
  }

  late Directory saveDir;

  /// The same real audio overrides as `main.dart`.
  final audioOverrides = <dynamic>[
    audioServiceProvider.overrideWith((ref) {
      final audio = AppAudioService(
        playerFactory: ref.watch(soundPlayerFactoryProvider),
        clock: ref.watch(clockProvider),
        musicEnabled: ref.read(settingsProvider).music,
        sfxEnabled: ref.read(settingsProvider).sfx,
      );
      ref.listen(
        settingsProvider,
        (_, next) => audio.setSettings(music: next.music, sfx: next.sfx),
      );
      ref.onDispose(audio.dispose);
      return audio;
    }),
    uiFeedbackProvider.overrideWith((ref) {
      final haptics = ref.watch(settingsProvider.select((s) => s.haptics));
      return AudioUiFeedback(
        audio: ref.watch(audioServiceProvider),
        haptics: HapticUiFeedback(hapticsEnabled: haptics),
      );
    }),
  ];

  setUp(() async {
    saveDir = await Directory.systemTemp.createTemp('dicedoku_audio_');
  });

  tearDown(() async {
    if (await saveDir.exists()) await saveDir.delete(recursive: true);
  });

  testWidgets('a: splash preloads real audio and plays without degrading', (
    tester,
  ) async {
    final container = await pumpApp(
      tester,
      directory: saveDir,
      overrides: audioOverrides,
    );
    final service = container.read(audioServiceProvider);
    expect(service, isA<AppAudioService>());
    final audio = service as AppAudioService;
    if (!audio.isInitialized) await audio.preload();
    await pumpFor(tester, const Duration(milliseconds: 500));

    debugPrint(
      'AUDIO_PRELOAD initialized=${audio.isInitialized} '
      'ms=${audio.preloadDuration?.inMilliseconds} '
      'degraded=${audio.degraded} reason=${audio.degradedReason}',
    );
    expect(audio.isInitialized, isTrue, reason: '${audio.degradedReason}');
    expect(audio.degraded, isFalse, reason: '${audio.degradedReason}');
    expect(audio.jingleDurations[Jingle.win], isNotNull);

    audio.playSfx(Sfx.tap);
    audio.playSfx(Sfx.placeDie);
    audio.setScreenMusic(MusicTrack.menu);
    await pumpFor(tester, const Duration(seconds: 1));
    expect(audio.degraded, isFalse, reason: '${audio.degradedReason}');

    audio.playJingle(Jingle.win);
    await pumpFor(tester, const Duration(milliseconds: 600));
    expect(audio.degraded, isFalse, reason: '${audio.degradedReason}');

    await audio.jumpMusicNearEnd(const Duration(seconds: 2));
    await pumpFor(tester, const Duration(milliseconds: 500));
    expect(audio.degraded, isFalse, reason: '${audio.degradedReason}');

    audio.setScreenMusic(MusicTrack.gameA);
    await pumpFor(tester, const Duration(milliseconds: 800));
    audio.setScreenMusic(null);
    await pumpFor(tester, const Duration(milliseconds: 600));
    expect(audio.degraded, isFalse, reason: '${audio.degradedReason}');

    audio.simulateDegraded(true);
    expect(audio.degraded, isTrue);
    audio.playSfx(Sfx.tap);
    audio.simulateDegraded(false);
    expect(audio.degraded, isFalse);
    await stopApp(tester, container);
  });

  testWidgets('b: Sound lab opens, audition buttons run real players', (
    tester,
  ) async {
    final container = await pumpApp(
      tester,
      directory: saveDir,
      overrides: audioOverrides,
    );
    final audio = container.read(audioServiceProvider) as AppAudioService;
    if (!audio.isInitialized) await audio.preload();

    final router = GoRouter.of(tester.element(find.byType(HomePage)));
    router.go(AppRoutes.soundLabPath);
    await pumpFor(tester, const Duration(seconds: 1));
    expect(find.text('Sound lab'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('sound-lab-music-next')),
    );
    await tester.tap(find.byKey(const ValueKey('sound-lab-music-next')));
    await pumpFor(tester, const Duration(milliseconds: 800));
    await tester.tap(find.byKey(const ValueKey('sound-lab-jingle-win')));
    await pumpFor(tester, const Duration(milliseconds: 800));

    await tester.ensureVisible(
      find.byKey(const ValueKey('sound-lab-sfx-tap-alt1')),
    );
    await tester.tap(find.byKey(const ValueKey('sound-lab-sfx-tap-alt1')));
    await pumpFor(tester, const Duration(milliseconds: 500));

    debugPrint(
      'AUDIO_LAB degraded=${audio.degraded} reason=${audio.degradedReason}',
    );
    expect(audio.degraded, isFalse, reason: '${audio.degradedReason}');
    await stopApp(tester, container);
  });
}
