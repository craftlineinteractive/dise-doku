import 'jingle.dart';
import 'music_track.dart';
import 'sfx.dart';

/// Every audio number and policy flag. No audio magic numbers elsewhere.
abstract final class AudioConfig {
  const AudioConfig._();

  static const double sfxVolume = 0.9;
  static const double musicVolume = 0.35;
  static const double duckVolume = 0.12;
  static const Duration duckFade = Duration(milliseconds: 250);
  static const Duration crossfade = Duration(milliseconds: 600);
  static const Duration musicStopFade = Duration(milliseconds: 400);
  static const Duration rateLimit = Duration(milliseconds: 40);

  /// Safety net when a jingle completion event never arrives.
  static const Duration jingleSafetyMargin = Duration(milliseconds: 500);
  static const Duration jingleFallbackDuration = Duration(seconds: 3);

  /// Delay between the lose jingle and the heart-lost sound.
  static const Duration heartLostDelay = Duration(milliseconds: 350);

  /// How long the debug fake ad keeps audio suspended.
  static const Duration debugAdDuration = Duration(milliseconds: 200);

  /// Pool size per SFX role: 4 for the two rapid roles, 2 for the rest.
  static const int defaultPoolSize = 2;
  static const int rapidPoolSize = 4;

  /// Policy flags. Change here to request audio focus later.
  static const bool musicRequestsAudioFocus = false;
  static const bool sfxRequestsAudioFocus = false;

  static bool get requestsAudioFocus =>
      musicRequestsAudioFocus || sfxRequestsAudioFocus;

  static const Map<Sfx, double> sfxGain = {
    Sfx.tap: 0.85,
    Sfx.placeDie: 0.95,
    Sfx.pickupDie: 0.85,
    Sfx.invalid: 0.85,
    Sfx.tileGreen: 0.9,
    Sfx.win: 0.9,
    Sfx.lose: 0.9,
    Sfx.coin: 0.85,
    Sfx.heartLost: 0.9,
    Sfx.heartRefill: 0.9,
    Sfx.hint: 0.9,
    Sfx.undo: 0.85,
    Sfx.whoosh: 0.8,
    Sfx.toggle: 0.8,
    Sfx.dialogOpen: 0.75,
    Sfx.dialogClose: 0.75,
    Sfx.rewardClaim: 0.9,
    Sfx.diceRoll: 0.85,
  };

  static const Map<Jingle, double> jingleGain = {
    Jingle.win: 0.8,
    Jingle.lose: 0.8,
    Jingle.reward: 0.8,
    Jingle.levelStart: 0.8,
  };

  static const Map<MusicTrack, double> musicGain = {
    MusicTrack.menu: 1.0,
    MusicTrack.gameA: 1.0,
    MusicTrack.gameB: 1.0,
  };

  static int poolSizeFor(Sfx sfx) => switch (sfx) {
    Sfx.placeDie || Sfx.tap => rapidPoolSize,
    _ => defaultPoolSize,
  };

  static Duration rateLimitFor(Sfx sfx) => rateLimit;

  static double gainFor(Sfx sfx) => sfxGain[sfx] ?? 1.0;

  static double gainForJingle(Jingle jingle) => jingleGain[jingle] ?? 1.0;

  static double gainForMusic(MusicTrack track) => musicGain[track] ?? 1.0;
}
