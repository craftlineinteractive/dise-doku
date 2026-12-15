import '../constants/app_assets.dart';

/// Short end-of-round stingers. [levelStart] stays unused for now.
enum Jingle {
  win,
  lose,
  reward,
  levelStart;

  String get path => switch (this) {
    Jingle.win => AppAssets.jingles.win,
    Jingle.lose => AppAssets.jingles.lose,
    Jingle.reward => AppAssets.jingles.reward,
    Jingle.levelStart => AppAssets.jingles.levelStart,
  };
}
