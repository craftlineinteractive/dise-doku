// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get appTitle => 'Terningdoku';

  @override
  String get commonCancel => 'Avbryt';

  @override
  String get commonClose => 'Lukk';

  @override
  String get commonYes => 'Ja';

  @override
  String get commonReset => 'Tilbakestill';

  @override
  String get commonRetry => 'Prøv på nytt';

  @override
  String get commonBack => 'Tilbake';

  @override
  String get commonHome => 'Hjem';

  @override
  String get commonNext => 'Neste';

  @override
  String get commonGotIt => 'Skjønner det';

  @override
  String get commonLoading => 'Laster';

  @override
  String get commonWatchAd => 'Se annonse';

  @override
  String get commonAdPlaying => 'Annonsen er ikke koblet til i denne versjonen';

  @override
  String get commonNotNow => 'Ikke nå';

  @override
  String commonLevelTitle(int level) {
    return 'Nivå $level';
  }

  @override
  String get homePlay => 'SPILL';

  @override
  String get homeReward => 'Belønning';

  @override
  String get homeShop => 'Handle';

  @override
  String get homeNoAds => 'Ingen annonser';

  @override
  String get homeSettings => 'Innstillinger';

  @override
  String homeNextHeartIn(String time) {
    return 'Neste hjerte i $time';
  }

  @override
  String get homeExitHint => 'Trykk tilbake igjen for å avslutte';

  @override
  String get settingsTitle => 'Innstillinger';

  @override
  String get settingsMusic => 'Musikk';

  @override
  String get settingsSfx => 'Lydeffekter';

  @override
  String get settingsHaptics => 'Haptics';

  @override
  String get settingsHapticsSub => 'Vibrer på kraner og fyrstikker';

  @override
  String get settingsReduceMotion => 'Reduser bevegelse';

  @override
  String get settingsReduceMotionSub => 'Hopp over sideinngangsanimasjoner';

  @override
  String get settingsRestore => 'Gjenopprett kjøp';

  @override
  String get settingsPrivacy => 'Personvernerklæring';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Personvern';

  @override
  String get settingsPrivacyBody =>
      'Hånt policytekst. Den virkelige policysiden legges til i et senere trinn.';

  @override
  String get settingsTerms => 'Vilkår for bruk';

  @override
  String get settingsTermsTitle => 'Vilkår';

  @override
  String get settingsTermsBody =>
      'Spot termtekst. Siden med ekte termer legges til i et senere trinn.';

  @override
  String get settingsRate => 'Vurder spillet';

  @override
  String get settingsResetProgress => 'Tilbakestill fremdriften';

  @override
  String get settingsResetTitle => 'Tilbakestille fremdriften?';

  @override
  String get settingsResetBody =>
      'Mock tilbakestilling. Alle falske mynter, hjerter og stjerner går tilbake til startverdiene.';

  @override
  String get settingsLanguage => 'Språk';

  @override
  String get settingsLanguageTitle => 'Velg ditt språk';

  @override
  String get settingsLanguageSystem => 'Enhetsspråk';

  @override
  String get settingsLanguageChanged => 'Språk endret';

  @override
  String get hintFreeUsedTitle => 'Gratis hint brukt';

  @override
  String get hintFreeUsedBody =>
      'Se en kort annonse for å få et hint til på dette nivået.';

  @override
  String get hintUnlocked => 'Hint plassert';

  @override
  String get boosterFreeUse => 'Gratis bruk';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (mock)';

  @override
  String get creditsTitle => 'Studiepoeng';

  @override
  String get creditsErrorTitle => 'Kunne ikke laste inn studiepoeng';

  @override
  String get creditsErrorBody => 'Kredittfilen mangler eller er uleselig.';

  @override
  String get shopTitle => 'Handle';

  @override
  String get shopTabCoins => 'Mynter';

  @override
  String get shopTabBoosters => 'Boostere';

  @override
  String get shopTabSpecial => 'Spesielt';

  @override
  String get shopRestore => 'Gjenopprett kjøp';

  @override
  String get shopBadgeBest => 'BESTE VERDI';

  @override
  String get shopBadgeDiscount => '-30 %';

  @override
  String get shopCoins500Title => '500 mynter';

  @override
  String get shopCoins500Sub => 'En liten pose';

  @override
  String get shopCoins1500Title => '1, 500 mynter';

  @override
  String get shopCoins1500Sub => 'Pluss 200 bonus';

  @override
  String get shopCoins4000Title => '4, 000 mynter';

  @override
  String get shopCoins4000Sub => 'Pluss 800 bonus';

  @override
  String get shopHintsTitle => '5 hint';

  @override
  String get shopHintsSub => 'Avslør en terning';

  @override
  String get shopClearTitle => '3 klare lokkefugler';

  @override
  String get shopClearSub => 'Fjern feil terninger';

  @override
  String get shopNoAdsTitle => 'Fjern annonser';

  @override
  String get shopNoAdsSub => 'Spill uten pauser';

  @override
  String get shopHeartsTitle => 'Ubegrenset hjerter';

  @override
  String get shopHeartsSub => '7 dager med nye forsøk';

  @override
  String shopPriceCoins(int coins) {
    return '$coins mynter';
  }

  @override
  String get rewardDailyTitle => 'Daglig belønning';

  @override
  String get rewardDailyIntro =>
      'Kom tilbake hver dag for en større belønning.';

  @override
  String rewardDayTitle(int day) {
    return 'Dag $day belønning';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Krav $amount';
  }

  @override
  String get rewardComeBack => 'Kom tilbake i morgen';

  @override
  String rewardDay(int day) {
    return 'Dag $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Dag $day, hevdet';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Dag $day, i dag, $amount mynter';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Dag $day, låst';
  }

  @override
  String get gameLeaveTitle => 'Vil du forlate nivået?';

  @override
  String get gameLeaveBody => 'Fremgangen din på dette nivået vil gå tapt.';

  @override
  String get gameLeaveConfirm => 'Gå';

  @override
  String get gameRestartTitle => 'Vil du starte nivået på nytt?';

  @override
  String get gameRestartBody =>
      'Du vil miste et hjerte. (Hån: ingen hjerte er brukt.)';

  @override
  String get gameRestartConfirm => 'Start på nytt';

  @override
  String get gameRestartTooltip => 'Start nivået på nytt';

  @override
  String get gameMovesCaption => 'BLYTTER';

  @override
  String gameMovesLeft(int count) {
    return '$count beveger seg til venstre';
  }

  @override
  String get gameUnlimitedMoves => 'Ubegrensede trekk';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count av $max hjerter igjen';
  }

  @override
  String get gameUnlimitedHearts => 'Ubegrenset hjerter';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Låser opp på nivå $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster brukt';
  }

  @override
  String get gameHintTakeBack => 'Ta denne diesen tilbake';

  @override
  String get gameTutorialPlace =>
      'Trykk på en terning og deretter en tom celle for å plassere den.';

  @override
  String get gameTutorialBoosters =>
      'Sitter du fast? Boosters hjelper deg ut av et hjørne.';

  @override
  String get boosterHint => 'Hint';

  @override
  String get boosterUndo => 'Angre';

  @override
  String get boosterClearDecoys => 'Klare lokkefugler';

  @override
  String get boosterReveal => 'Avsløre';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Nivå fullført!';

  @override
  String get dialogLoseTitle => 'Ute av trekk';

  @override
  String get dialogNoHeartsTitle => 'Ut av hjerter';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Ingen $booster igjen';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Du har ingen $booster igjen.';
  }

  @override
  String get winMoves => 'BLYTTER';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Neste nivå';

  @override
  String winNextLevelSemantics(int level) {
    return 'Neste nivå, nivå $level';
  }

  @override
  String get winDoubleCoins => 'x2 mynter · Annons';

  @override
  String get winDoubleCoinsSemantics => 'Doble mynter med en belønnet annonse';

  @override
  String get winReplay => 'Replay';

  @override
  String get loseRetry => 'Prøv igjen · 1 hjerte';

  @override
  String get loseExtraMoves => '+3 trekk · Se annonse';

  @override
  String get loseExtraMovesSemantics =>
      'Få tre ekstra trekk med en belønnet annonse';

  @override
  String get buttonWatchAdPlusOne => 'Se annonse · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Kjøp · $coins mynter';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Neste hjerte i $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Refill · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Neste hjerte i 12:00';

  @override
  String get rejectLocked => 'Den terningen er låst';

  @override
  String get rejectNoDice => 'Ingen terninger med den verdien igjen';

  @override
  String get rejectNoMoves => 'Ingen trekk igjen';

  @override
  String get rejectNothingToUndo => 'Ingenting å angre';

  @override
  String get rejectNoDecoys => 'Ingen lokkefugler å fjerne';

  @override
  String get rejectAllCluesVisible => 'Alle ledetråder er synlige';

  @override
  String get rejectNoHint => 'Ingen hint tilgjengelig';

  @override
  String get rejectHintDie => 'En antydning forblir der den er';

  @override
  String get toastAdNotConnected => 'Annonseflyt er ikke tilkoblet ennå';

  @override
  String get toastShopNotConnected => 'Butikken er ikke tilkoblet ennå';

  @override
  String get toastStoreNotConnected => 'Butikken er ikke tilkoblet ennå';

  @override
  String get toastPurchaseNotConnected => 'Kjøpsflyt er ikke tilkoblet ennå';

  @override
  String get toastRatingNotConnected =>
      'Butikkvurdering er ikke tilkoblet ennå';

  @override
  String get toastMockReset => 'Mock fremdrift tilbakestilt';

  @override
  String dieNormal(int value) {
    return 'Die $value';
  }

  @override
  String dieLocked(int value) {
    return 'Die $value, låst';
  }

  @override
  String dieDecoy(int value) {
    return 'Lokkeform $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Die $value, brukt opp';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Die $value, $count venstre';
  }

  @override
  String trayDieReusable(int value) {
    return 'Die $value, gjenbrukbar';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Rad $row, kolonne $column, tom';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Rad $row, kolonne $column, form $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Rad $row, kolonne $column, form $value, låst';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Rad $row, mål $target, gjeldende $current, samsvarer ikke';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Rad $row, mål $target, gjeldende $current, matchet';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Rad $row, mål $target, nåværende $current, over mål';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Rad $row, mål $target, nåværende $current, under mål';
  }

  @override
  String clueRowHidden(int row) {
    return 'Rad $row, skjult ledetråd';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Kolonne $column, mål $target, gjeldende $current, samsvarer ikke';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Kolonne $column, mål $target, gjeldende $current, matchet';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Kolonne $column, mål $target, gjeldende $current, over mål';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Kolonne $column, mål $target, gjeldende $current, under mål';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Kolonne $column, skjult ledetråd';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value av $max stjerner';
  }

  @override
  String coinsSemantics(int value) {
    return '$value mynter';
  }

  @override
  String get addCoins => 'Legg til mynter';

  @override
  String get closeDialog => 'Lukk dialog';

  @override
  String get featureNew => 'NEW';

  @override
  String get featureLimitedMoves => 'Limited moves';

  @override
  String get featureDecoys => 'Decoys';

  @override
  String get featureChest => 'Chest';

  @override
  String get featureClearDecoys => 'Clear Decoys';

  @override
  String get featureReveal => 'Reveal';

  @override
  String get gameClearDecoysTutorial =>
      'Clear Decoys removes the wrong dice. Try it now, it is free.';

  @override
  String get levelCompleteWord => 'Completed';

  @override
  String get levelContinue => 'Continue';

  @override
  String get allLevelsCompleted => 'All levels completed';

  @override
  String get chestEveryTen => 'A chest every 10 levels';

  @override
  String chestLocked(int level) {
    return 'Chest unlocks at level $level';
  }

  @override
  String chestLevelsToChest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count levels to the chest',
      one: '1 level to the chest',
    );
    return '$_temp0';
  }

  @override
  String get chestTapToOpen => 'Tap to open';

  @override
  String get chestTitle => 'Chest reward';

  @override
  String get toastProgressReset => 'Progress reset';

  @override
  String get toastNotEnoughCoins => 'Not enough coins';

  @override
  String get noHeartsReady => 'A heart is back';

  @override
  String get shopCoins1500PackSub => 'A big pouch';

  @override
  String get shopCoins4000PackSub => 'A huge pouch';

  @override
  String get shopBoosterBundleTitle => 'Booster bundle';

  @override
  String get shopBoosterBundleSub => 'Undo, Clear Decoys and Reveal';

  @override
  String get shopHearts24hSub => '24 hours of retries';

  @override
  String shopRewardCoins(String amount) {
    return '+$amount coins';
  }

  @override
  String shopRewardBoosters(String undo, String clear, String reveal) {
    return '+$undo Undo, +$clear Clear Decoys, +$reveal Reveal';
  }

  @override
  String get shopRewardNoAds => 'No banner or full-screen ads';

  @override
  String shopRewardHearts(String hours) {
    return '$hours hours of unlimited hearts';
  }

  @override
  String get shopRewardTitle => 'Purchase complete';

  @override
  String get shopRewardClaim => 'Claim';

  @override
  String shopBoosterRewardAmount(String undo, String clear, String reveal) {
    return '+$undo / +$clear / +$reveal';
  }

  @override
  String get shopNoAdsActive => 'Ads removed';

  @override
  String get shopUnlimitedHeartsActive => 'Unlimited hearts for 24 hours';

  @override
  String get shopPurchaseFailed => 'Purchase failed. Try again.';

  @override
  String get shopPurchaseSaveFailed =>
      'Could not save the purchase. Try again.';

  @override
  String get shopPurchaseVerifyFailed => 'Could not verify the purchase.';

  @override
  String get shopStoreUnavailable => 'Store not available';

  @override
  String get shopStoreUnavailableBody => 'Check your connection and try again.';

  @override
  String get shopLoading => 'Loading products...';

  @override
  String get shopWaitingForPayment => 'Waiting for payment';

  @override
  String get shopOwned => 'Owned';

  @override
  String get shopNotAvailable => 'Not available';

  @override
  String get shopRestoring => 'Restoring...';

  @override
  String shopRestoreDone(String count) {
    return 'Restored $count items';
  }

  @override
  String get shopRestoreNothing => 'Nothing to restore';

  @override
  String get shopRestoreFailed => 'Could not restore purchases';

  @override
  String get shopBuying => 'Buying...';

  @override
  String get homeMap => 'Map';

  @override
  String mapSectionTitle(int n) {
    return 'Section $n';
  }

  @override
  String mapProgress(int done) {
    return '$done/100';
  }

  @override
  String mapLuckyProgress(int found) {
    return '$found/3';
  }

  @override
  String get mapLuckySpot => 'Lucky spot';

  @override
  String get mapLuckyAllFound => 'All lucky spots found!';

  @override
  String mapCompleteFirst(int n) {
    return 'Complete level $n first';
  }

  @override
  String get mapPlay => 'Play';

  @override
  String get mapLeaveProgressTitle => 'Leave your current level progress?';

  @override
  String mapLeaveProgressBody(int level) {
    return 'Your saved progress on level $level will be lost.';
  }

  @override
  String get mapGoToCurrent => 'Go to current level';

  @override
  String mapNodeLevel(int level) {
    return 'Level $level';
  }

  @override
  String mapNodeLocked(int level) {
    return 'Level $level, locked';
  }

  @override
  String mapNodeCurrent(int level) {
    return 'Level $level, current level';
  }

  @override
  String mapNodeCompleted(int level, int stars) {
    return 'Level $level, $stars stars';
  }

  @override
  String get mapThemeSunnyMeadow => 'Sunny Meadow';

  @override
  String get mapThemeSandyShore => 'Sandy Shore';

  @override
  String get mapThemePineForest => 'Pine Forest';

  @override
  String get mapThemeSnowyPeaks => 'Snowy Peaks';

  @override
  String get mapThemeDesertDunes => 'Desert Dunes';

  @override
  String get mapThemeCherryGarden => 'Cherry Garden';

  @override
  String get mapThemeCloudKingdom => 'Cloud Kingdom';

  @override
  String get mapThemeCrystalCaves => 'Crystal Caves';

  @override
  String get mapThemeAutumnHills => 'Autumn Hills';

  @override
  String get mapThemeNightSky => 'Night Sky';
}
