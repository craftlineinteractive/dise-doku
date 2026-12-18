// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'DobbelstenenDoku';

  @override
  String get commonCancel => 'Annuleer';

  @override
  String get commonClose => 'Sluiten';

  @override
  String get commonYes => 'Ja';

  @override
  String get commonReset => 'Opnieuw instellen';

  @override
  String get commonRetry => 'Opnieuw proberen';

  @override
  String get commonBack => 'Terug';

  @override
  String get commonHome => 'Thuis';

  @override
  String get commonNext => 'Volgende';

  @override
  String get commonGotIt => 'Ik heb het';

  @override
  String get commonLoading => 'Laden';

  @override
  String get commonWatchAd => 'Advertentie bekijken';

  @override
  String get commonAdPlaying => 'Advertentie is niet verbonden in deze build';

  @override
  String get commonNotNow => 'Niet nu';

  @override
  String commonLevelTitle(int level) {
    return 'Niveau $level';
  }

  @override
  String get homePlay => 'SPEEL';

  @override
  String get homeReward => 'Beloning';

  @override
  String get homeShop => 'Winkel';

  @override
  String get homeNoAds => 'Geen advertenties';

  @override
  String get homeSettings => 'Instellingen';

  @override
  String homeNextHeartIn(String time) {
    return 'Volgende hart in $time';
  }

  @override
  String get homeExitHint => 'Druk nogmaals op Terug om af te sluiten';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String get settingsMusic => 'Muziek';

  @override
  String get settingsSfx => 'Geluidseffecten';

  @override
  String get settingsHaptics => 'Haptiek';

  @override
  String get settingsHapticsSub => 'Trillen bij tikken en wedstrijden';

  @override
  String get settingsReduceMotion => 'Verminder beweging';

  @override
  String get settingsReduceMotionSub => 'Sla pagina-ingangsanimaties over';

  @override
  String get settingsRestore => 'Aankopen herstellen';

  @override
  String get settingsPrivacy => 'Privacybeleid';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Privacy';

  @override
  String get settingsPrivacyBody =>
      'Mock-beleidstekst. De echte beleidspagina wordt in een latere stap toegevoegd.';

  @override
  String get settingsTerms => 'Servicevoorwaarden';

  @override
  String get settingsTermsTitle => 'Voorwaarden';

  @override
  String get settingsTermsBody =>
      'Mock termen tekst. De echte voorwaardenpagina wordt in een latere stap toegevoegd.';

  @override
  String get settingsRate => 'Beoordeel het spel';

  @override
  String get settingsResetProgress => 'Voortgang resetten';

  @override
  String get settingsResetTitle => 'Voortgang resetten?';

  @override
  String get settingsResetBody =>
      'Mock-reset. Alle nepmunten, harten en sterren keren terug naar de startwaarden.';

  @override
  String get settingsLanguage => 'Taal';

  @override
  String get settingsLanguageTitle => 'Kies uw taal';

  @override
  String get settingsLanguageSystem => 'Apparaattaal';

  @override
  String get settingsLanguageChanged => 'Taal veranderd';

  @override
  String get hintFreeUsedTitle => 'Gratis hint gebruikt';

  @override
  String get hintFreeUsedBody =>
      'Bekijk een korte advertentie voor nog een hint op dit niveau.';

  @override
  String get hintUnlocked => 'Tip geplaatst';

  @override
  String get boosterFreeUse => 'Gratis gebruik';

  @override
  String get settingsVersion => 'DobbelsteenDoku v1.0.0 (nep)';

  @override
  String get creditsTitle => 'Kredieten';

  @override
  String get creditsErrorTitle => 'Kan tegoed niet laden';

  @override
  String get creditsErrorBody =>
      'Het creditsbestand ontbreekt of is onleesbaar.';

  @override
  String get shopTitle => 'Winkel';

  @override
  String get shopTabCoins => 'Munten';

  @override
  String get shopTabBoosters => 'Boosters';

  @override
  String get shopTabSpecial => 'Speciaal';

  @override
  String get shopRestore => 'Aankopen herstellen';

  @override
  String get shopBadgeBest => 'BESTE WAARDE';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => '500-munten';

  @override
  String get shopCoins500Sub => 'Een klein zakje';

  @override
  String get shopCoins1500Title => '1,500-munten';

  @override
  String get shopCoins1500Sub => 'Plus 200-bonus';

  @override
  String get shopCoins4000Title => '4,000-munten';

  @override
  String get shopCoins4000Sub => 'Plus 800-bonus';

  @override
  String get shopHintsTitle => '5-tips';

  @override
  String get shopHintsSub => 'Onthul een dobbelsteen';

  @override
  String get shopClearTitle => '3 duidelijke lokvogels';

  @override
  String get shopClearSub => 'Verwijder de verkeerde dobbelstenen';

  @override
  String get shopNoAdsTitle => 'Verwijder advertenties';

  @override
  String get shopNoAdsSub => 'Speel zonder pauzes';

  @override
  String get shopHeartsTitle => 'Onbeperkte harten';

  @override
  String get shopHeartsSub => '7 dagen aan nieuwe pogingen';

  @override
  String shopPriceCoins(int coins) {
    return '$coins-munten';
  }

  @override
  String get rewardDailyTitle => 'Dagelijkse beloning';

  @override
  String get rewardDailyIntro =>
      'Kom elke dag terug voor een grotere beloning.';

  @override
  String rewardDayTitle(int day) {
    return 'Dag $day-beloning';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Claim $amount';
  }

  @override
  String get rewardComeBack => 'Kom morgen terug';

  @override
  String rewardDay(int day) {
    return 'Dag $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Dag $day, geclaimd';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Dag $day, vandaag $amount-munten';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Dag $day, vergrendeld';
  }

  @override
  String get gameLeaveTitle => 'Niveau verlaten?';

  @override
  String get gameLeaveBody => 'Je voortgang op dit niveau gaat verloren.';

  @override
  String get gameLeaveConfirm => 'Vertrekken';

  @override
  String get gameRestartTitle => 'Niveau opnieuw starten?';

  @override
  String get gameRestartBody =>
      'Je zult een hart verliezen. (Mock: er wordt geen hart uitgegeven.)';

  @override
  String get gameRestartConfirm => 'Opnieuw opstarten';

  @override
  String get gameRestartTooltip => 'Niveau opnieuw starten';

  @override
  String get gameMovesCaption => 'BEWEGINGEN';

  @override
  String gameMovesLeft(int count) {
    return '$count beweegt naar links';
  }

  @override
  String get gameUnlimitedMoves => 'Onbeperkte bewegingen';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count van $max harten over';
  }

  @override
  String get gameUnlimitedHearts => 'Onbeperkte harten';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Ontgrendelt op niveau $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster gebruikt';
  }

  @override
  String get gameHintTakeBack => 'Neem deze dobbelsteen terug';

  @override
  String get gameTutorialPlace =>
      'Tik op een dobbelsteen en vervolgens op een lege cel om deze te plaatsen.';

  @override
  String get gameTutorialBoosters => 'Vast? Boosters helpen je uit een hoek.';

  @override
  String get boosterHint => 'Tip';

  @override
  String get boosterUndo => 'Ongedaan maken';

  @override
  String get boosterClearDecoys => 'Duidelijke lokvogels';

  @override
  String get boosterReveal => 'Onthullen';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Niveau voltooid!';

  @override
  String get dialogLoseTitle => 'Geen zetten meer';

  @override
  String get dialogNoHeartsTitle => 'Uit harten';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Geen $booster meer';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Je hebt geen $booster meer.';
  }

  @override
  String get winMoves => 'BEWEGINGEN';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Volgende niveau';

  @override
  String winNextLevelSemantics(int level) {
    return 'Volgende niveau, niveau $level';
  }

  @override
  String get winDoubleCoins => 'x2 munten · Ad';

  @override
  String get winDoubleCoinsSemantics =>
      'Dubbele munten met een beloonde advertentie';

  @override
  String get winReplay => 'Opnieuw afspelen';

  @override
  String get loseRetry => 'Opnieuw proberen · 1 hart';

  @override
  String get loseExtraMoves => '+3 bewegingen · Bekijk advertentie';

  @override
  String get loseExtraMovesSemantics =>
      'Krijg drie extra zetten met een beloonde advertentie';

  @override
  String get buttonWatchAdPlusOne => 'Advertentie bekijken · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Koop · $coins-munten';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Volgende hart in $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Navulling · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Volgende hart in 12:00';

  @override
  String get rejectLocked => 'Die dobbelsteen is op slot';

  @override
  String get rejectNoDice =>
      'Er zijn geen dobbelstenen van die waarde meer over';

  @override
  String get rejectNoMoves => 'Er zijn geen zetten meer over';

  @override
  String get rejectNothingToUndo => 'Niets om ongedaan te maken';

  @override
  String get rejectNoDecoys => 'Geen lokvogels om te verwijderen';

  @override
  String get rejectAllCluesVisible => 'Alle aanwijzingen zijn zichtbaar';

  @override
  String get rejectNoHint => 'Geen hint beschikbaar';

  @override
  String get rejectHintDie => 'Een hintdobbelsteen blijft waar hij ligt';

  @override
  String get toastAdNotConnected => 'Advertentiestroom nog niet gekoppeld';

  @override
  String get toastShopNotConnected => 'Winkel nog niet aangesloten';

  @override
  String get toastStoreNotConnected => 'Winkel nog niet aangesloten';

  @override
  String get toastPurchaseNotConnected => 'Aankoopstroom nog niet gekoppeld';

  @override
  String get toastRatingNotConnected =>
      'Winkelbeoordeling is nog niet gekoppeld';

  @override
  String get toastMockReset => 'Mock-voortgangsreset';

  @override
  String dieNormal(int value) {
    return 'De $value';
  }

  @override
  String dieLocked(int value) {
    return 'Matrijs $value, vergrendeld';
  }

  @override
  String dieDecoy(int value) {
    return 'Lokdobbelsteen $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Matrijs $value, opgebruikt';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'De $value, $count links';
  }

  @override
  String trayDieReusable(int value) {
    return 'Matrijs $value, herbruikbaar';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Rij $row, kolom $column, leeg';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Rij $row, kolom $column, matrijs $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Rij $row, kolom $column, matrijs $value, vergrendeld';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Rij $row, doel $target, huidige $current, niet gematcht';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Rij $row, doel $target, huidige $current, gematcht';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Rij $row, doel $target, huidige $current, boven doel';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Rij $row, doel $target, huidige $current, onder doel';
  }

  @override
  String clueRowHidden(int row) {
    return 'Rij $row, verborgen aanwijzing';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Kolom $column, doel $target, huidige $current, niet gematcht';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Kolom $column, doel $target, huidige $current, gematcht';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Kolom $column, doel $target, huidige $current, boven doel';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Kolom $column, doel $target, huidige $current, onder doel';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Kolom $column, verborgen aanwijzing';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value van $max-sterren';
  }

  @override
  String coinsSemantics(int value) {
    return '$value-munten';
  }

  @override
  String get addCoins => 'Munten toevoegen';

  @override
  String get closeDialog => 'Dialoogvenster sluiten';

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
