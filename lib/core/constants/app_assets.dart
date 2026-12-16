/// Central registry of every bundled asset path used by DiceDoku.
///
/// Paths are relative to the Flutter project root and must match the folders
/// registered in `pubspec.yaml`. Reference them as:
/// `AppAssets.sfx.tap`, `AppAssets.music.menuLoop`, `AppAssets.icons.heart`.
final class AppAssets {
  const AppAssets._();

  static const Sfx sfx = Sfx();
  static const SfxAlternates sfxAlternates = SfxAlternates();
  static const Music music = Music();
  static const Jingles jingles = Jingles();
  static const Icons icons = Icons();
  static const FontFamilies fonts = FontFamilies();
  static const Lottie lottie = Lottie();
}

/// Short one-shot sound effects (WAV, 16-bit PCM).
final class Sfx {
  const Sfx();

  final String tap = 'assets/audio/sfx/tap.wav';
  final String placeDie = 'assets/audio/sfx/place_die.wav';
  final String pickupDie = 'assets/audio/sfx/pickup_die.wav';
  final String invalid = 'assets/audio/sfx/invalid.wav';
  final String tileGreen = 'assets/audio/sfx/tile_green.wav';
  final String win = 'assets/audio/sfx/win.wav';
  final String lose = 'assets/audio/sfx/lose.wav';
  final String coin = 'assets/audio/sfx/coin.wav';
  final String heartLost = 'assets/audio/sfx/heart_lost.wav';
  final String heartRefill = 'assets/audio/sfx/heart_refill.wav';
  final String hint = 'assets/audio/sfx/hint.wav';
  final String undo = 'assets/audio/sfx/undo.wav';
  final String whoosh = 'assets/audio/sfx/whoosh.wav';
  final String toggle = 'assets/audio/sfx/toggle.wav';
  final String dialogOpen = 'assets/audio/sfx/dialog_open.wav';
  final String dialogClose = 'assets/audio/sfx/dialog_close.wav';
  final String rewardClaim = 'assets/audio/sfx/reward_claim.wav';
  final String diceRoll = 'assets/audio/sfx/dice_roll.wav';

  List<String> get all => [
        tap,
        placeDie,
        pickupDie,
        invalid,
        tileGreen,
        win,
        lose,
        coin,
        heartLost,
        heartRefill,
        hint,
        undo,
        whoosh,
        toggle,
        dialogOpen,
        dialogClose,
        rewardClaim,
        diceRoll,
      ];
}

/// Alternate one-shot sound effects used only when selected in
/// `sfx_choices.dart` or auditioned in the Sound lab.
final class SfxAlternates {
  const SfxAlternates();

  final String tapAlt1 = 'assets/audio/sfx_alternates/tap_alt1.wav';
  final String tapAlt2 = 'assets/audio/sfx_alternates/tap_alt2.wav';
  final String placeDieAlt1 = 'assets/audio/sfx_alternates/place_die_alt1.wav';
  final String placeDieAlt2 = 'assets/audio/sfx_alternates/place_die_alt2.wav';
  final String pickupDieAlt1 = 'assets/audio/sfx_alternates/pickup_die_alt1.wav';
  final String pickupDieAlt2 = 'assets/audio/sfx_alternates/pickup_die_alt2.wav';
  final String invalidAlt1 = 'assets/audio/sfx_alternates/invalid_alt1.wav';
  final String invalidAlt2 = 'assets/audio/sfx_alternates/invalid_alt2.wav';
  final String tileGreenAlt1 = 'assets/audio/sfx_alternates/tile_green_alt1.wav';
  final String tileGreenAlt2 = 'assets/audio/sfx_alternates/tile_green_alt2.wav';
  final String winAlt1 = 'assets/audio/sfx_alternates/win_alt1.wav';
  final String winAlt2 = 'assets/audio/sfx_alternates/win_alt2.wav';
  final String loseAlt1 = 'assets/audio/sfx_alternates/lose_alt1.wav';
  final String loseAlt2 = 'assets/audio/sfx_alternates/lose_alt2.wav';
  final String coinAlt1 = 'assets/audio/sfx_alternates/coin_alt1.wav';
  final String coinAlt2 = 'assets/audio/sfx_alternates/coin_alt2.wav';
  final String heartLostAlt1 = 'assets/audio/sfx_alternates/heart_lost_alt1.wav';
  final String heartLostAlt2 = 'assets/audio/sfx_alternates/heart_lost_alt2.wav';
  final String heartRefillAlt1 = 'assets/audio/sfx_alternates/heart_refill_alt1.wav';
  final String heartRefillAlt2 = 'assets/audio/sfx_alternates/heart_refill_alt2.wav';
  final String hintAlt1 = 'assets/audio/sfx_alternates/hint_alt1.wav';
  final String hintAlt2 = 'assets/audio/sfx_alternates/hint_alt2.wav';
  final String undoAlt1 = 'assets/audio/sfx_alternates/undo_alt1.wav';
  final String undoAlt2 = 'assets/audio/sfx_alternates/undo_alt2.wav';
  final String whooshAlt1 = 'assets/audio/sfx_alternates/whoosh_alt1.wav';
  final String whooshAlt2 = 'assets/audio/sfx_alternates/whoosh_alt2.wav';
  final String toggleAlt1 = 'assets/audio/sfx_alternates/toggle_alt1.wav';
  final String toggleAlt2 = 'assets/audio/sfx_alternates/toggle_alt2.wav';
  final String dialogOpenAlt1 = 'assets/audio/sfx_alternates/dialog_open_alt1.wav';
  final String dialogOpenAlt2 = 'assets/audio/sfx_alternates/dialog_open_alt2.wav';
  final String dialogCloseAlt1 = 'assets/audio/sfx_alternates/dialog_close_alt1.wav';
  final String dialogCloseAlt2 = 'assets/audio/sfx_alternates/dialog_close_alt2.wav';
  final String rewardClaimAlt1 = 'assets/audio/sfx_alternates/reward_claim_alt1.wav';
  final String rewardClaimAlt2 = 'assets/audio/sfx_alternates/reward_claim_alt2.wav';
  final String diceRollAlt1 = 'assets/audio/sfx_alternates/dice_roll_alt1.wav';
  final String diceRollAlt2 = 'assets/audio/sfx_alternates/dice_roll_alt2.wav';

  List<String> get all => [
        tapAlt1, tapAlt2, placeDieAlt1, placeDieAlt2,
        pickupDieAlt1, pickupDieAlt2, invalidAlt1, invalidAlt2,
        tileGreenAlt1, tileGreenAlt2, winAlt1, winAlt2, loseAlt1, loseAlt2,
        coinAlt1, coinAlt2, heartLostAlt1, heartLostAlt2,
        heartRefillAlt1, heartRefillAlt2, hintAlt1, hintAlt2,
        undoAlt1, undoAlt2, whooshAlt1, whooshAlt2, toggleAlt1, toggleAlt2,
        dialogOpenAlt1, dialogOpenAlt2, dialogCloseAlt1, dialogCloseAlt2,
        rewardClaimAlt1, rewardClaimAlt2, diceRollAlt1, diceRollAlt2,
      ];
}

/// Looping background tracks (MP3, 128 kbps).
final class Music {
  const Music();

  final String menuLoop = 'assets/audio/music/menu_loop.mp3';
  final String gameLoop = 'assets/audio/music/game_loop.mp3';
  final String gameLoopAlt = 'assets/audio/music/game_loop_alt.mp3';

  List<String> get all => [menuLoop, gameLoop, gameLoopAlt];
}

/// Short end-of-round / milestone stingers (MP3, 128 kbps).
final class Jingles {
  const Jingles();

  final String win = 'assets/audio/jingles/win_jingle.mp3';
  final String lose = 'assets/audio/jingles/lose_jingle.mp3';
  final String levelStart = 'assets/audio/jingles/level_start_jingle.mp3';
  final String reward = 'assets/audio/jingles/reward_jingle.mp3';

  List<String> get all => [win, lose, levelStart, reward];
}

/// Single-colour white icon glyphs, tinted at runtime.
final class Icons {
  const Icons();

  final String undo = 'assets/icons/undo.svg';
  final String restart = 'assets/icons/restart.svg';
  final String heart = 'assets/icons/heart.svg';

  final String trash = 'assets/icons/trash.png';
  final String settings = 'assets/icons/settings.png';
  final String home = 'assets/icons/home.png';
  final String soundOn = 'assets/icons/sound_on.png';
  final String soundOff = 'assets/icons/sound_off.png';
  final String musicOn = 'assets/icons/music_on.png';
  final String musicOff = 'assets/icons/music_off.png';
  final String coinOrStar = 'assets/icons/coin_or_star.png';
  final String lock = 'assets/icons/lock.png';
  final String check = 'assets/icons/check.png';
  final String close = 'assets/icons/close.png';
  final String shop = 'assets/icons/shop.png';
  final String pause = 'assets/icons/pause.png';
  final String trophy = 'assets/icons/trophy.png';
  final String info = 'assets/icons/info.png';
  final String plus = 'assets/icons/plus.png';
  final String arrowBack = 'assets/icons/arrow_back.png';

  List<String> get all => [
        undo,
        restart,
        heart,
        trash,
        settings,
        home,
        soundOn,
        soundOff,
        musicOn,
        musicOff,
        coinOrStar,
        lock,
        check,
        close,
        shop,
        pause,
        trophy,
        info,
        plus,
        arrowBack,
      ];
}

/// Font families declared in `pubspec.yaml`.
final class FontFamilies {
  const FontFamilies();

  final String fredoka = 'Fredoka';
  final String lilitaOne = 'LilitaOne';
}

/// Lottie animations (JSON) live in `assets/lottie/`.
/// All roles are optional: a missing file falls back to the code-drawn visual.
final class Lottie {
  const Lottie();

  final String confettiBurst = 'assets/lottie/confetti_burst.json';
  final String sparkles = 'assets/lottie/sparkles.json';
  final String chestOpen = 'assets/lottie/chest_open.json';
  final String coinsBurst = 'assets/lottie/coins_burst.json';
  final String heartBreak = 'assets/lottie/heart_break.json';
  final String heartRefill = 'assets/lottie/heart_refill.json';
  final String tutorialHand = 'assets/lottie/tutorial_hand.json';

  List<String> get all => [
        confettiBurst,
        sparkles,
        chestOpen,
        coinsBurst,
        heartBreak,
        heartRefill,
        tutorialHand,
      ];
}
