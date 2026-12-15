import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_audio_service.dart';
import 'audio_config.dart';
import 'audio_service.dart';
import 'audioplayers_sound_player.dart';
import 'sound_player.dart';

/// Policy values exposed for tests and later changes.
class AudioPolicy {
  const AudioPolicy({
    required this.musicRequestsAudioFocus,
    required this.sfxRequestsAudioFocus,
  });

  final bool musicRequestsAudioFocus;
  final bool sfxRequestsAudioFocus;
}

final Provider<AudioPolicy> audioPolicyProvider = Provider<AudioPolicy>(
  (ref) => const AudioPolicy(
    musicRequestsAudioFocus: AudioConfig.musicRequestsAudioFocus,
    sfxRequestsAudioFocus: AudioConfig.sfxRequestsAudioFocus,
  ),
);

final Provider<SoundPlayerFactory> soundPlayerFactoryProvider =
    Provider<SoundPlayerFactory>(
      (ref) => const AudioplayersSoundPlayerFactory(),
    );

/// Default is silent. `main.dart` overrides it with the real
/// [AppAudioService] and wires settings and lifecycle.
final Provider<AudioService> audioServiceProvider = Provider<AudioService>(
  (ref) => const NoopAudioService(),
);
