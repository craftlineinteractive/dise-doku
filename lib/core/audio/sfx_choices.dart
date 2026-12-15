import 'sfx.dart';

/// Which file each SFX role plays. This is the only place to swap a sound.
enum SfxVariant { main, alt1, alt2 }

const Map<Sfx, SfxVariant> sfxChoices = {
  Sfx.tap: SfxVariant.main,
  Sfx.placeDie: SfxVariant.main,
  Sfx.pickupDie: SfxVariant.main,
  Sfx.invalid: SfxVariant.main,
  Sfx.tileGreen: SfxVariant.main,
  Sfx.win: SfxVariant.main,
  Sfx.lose: SfxVariant.main,
  Sfx.coin: SfxVariant.main,
  Sfx.heartLost: SfxVariant.main,
  Sfx.heartRefill: SfxVariant.main,
  Sfx.hint: SfxVariant.main,
  Sfx.undo: SfxVariant.main,
  Sfx.whoosh: SfxVariant.main,
  Sfx.toggle: SfxVariant.main,
  Sfx.dialogOpen: SfxVariant.main,
  Sfx.dialogClose: SfxVariant.main,
  Sfx.rewardClaim: SfxVariant.main,
  Sfx.diceRoll: SfxVariant.main,
};

SfxVariant variantFor(Sfx sfx) => sfxChoices[sfx] ?? SfxVariant.main;

String pathForVariant(Sfx sfx, SfxVariant variant) => switch (variant) {
  SfxVariant.main => sfx.path,
  SfxVariant.alt1 => sfx.alt1Path,
  SfxVariant.alt2 => sfx.alt2Path,
};

String chosenPathFor(Sfx sfx) => pathForVariant(sfx, variantFor(sfx));
