import '../constants/app_assets.dart';

/// Looping background music tracks.
enum MusicTrack {
  menu,
  gameA,
  gameB;

  String get path => switch (this) {
    MusicTrack.menu => AppAssets.music.menuLoop,
    MusicTrack.gameA => AppAssets.music.gameLoop,
    MusicTrack.gameB => AppAssets.music.gameLoopAlt,
  };
}
