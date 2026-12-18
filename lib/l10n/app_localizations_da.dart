// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Danish (`da`).
class AppLocalizationsDa extends AppLocalizations {
  AppLocalizationsDa([String locale = 'da']) : super(locale);

  @override
  String get appTitle => 'DiceDoku';

  @override
  String get commonCancel => 'Annuller';

  @override
  String get commonClose => 'Luk';

  @override
  String get commonYes => 'Ja';

  @override
  String get commonReset => 'Nulstil';

  @override
  String get commonRetry => 'Prøv igen';

  @override
  String get commonBack => 'Tilbage';

  @override
  String get commonHome => 'Hjem';

  @override
  String get commonNext => 'Næste';

  @override
  String get commonGotIt => 'Forstår det';

  @override
  String get commonLoading => 'Indlæser';

  @override
  String get commonWatchAd => 'Se annonce';

  @override
  String get commonAdPlaying => 'Annoncen er ikke forbundet i denne build';

  @override
  String get commonNotNow => 'Ikke nu';

  @override
  String commonLevelTitle(int level) {
    return 'Niveau $level';
  }

  @override
  String get homePlay => 'SPIL';

  @override
  String get homeReward => 'Belønning';

  @override
  String get homeShop => 'Butik';

  @override
  String get homeNoAds => 'Ingen annoncer';

  @override
  String get homeSettings => 'Indstillinger';

  @override
  String homeNextHeartIn(String time) {
    return 'Næste hjerte i $time';
  }

  @override
  String get homeExitHint => 'Tryk tilbage igen for at afslutte';

  @override
  String get settingsTitle => 'Indstillinger';

  @override
  String get settingsMusic => 'Musik';

  @override
  String get settingsSfx => 'Lydeffekter';

  @override
  String get settingsHaptics => 'Haptics';

  @override
  String get settingsHapticsSub => 'Vibrer på haner og tændstikker';

  @override
  String get settingsReduceMotion => 'Reducer bevægelse';

  @override
  String get settingsReduceMotionSub => 'Spring over sideindgangsanimationer';

  @override
  String get settingsRestore => 'Gendan køb';

  @override
  String get settingsPrivacy => 'Privatlivspolitik';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Privatliv';

  @override
  String get settingsPrivacyBody =>
      'Hånlig politiktekst. Den rigtige politikside tilføjes i et senere trin.';

  @override
  String get settingsTerms => 'Servicevilkår';

  @override
  String get settingsTermsTitle => 'Vilkår';

  @override
  String get settingsTermsBody =>
      'Mock term tekst. Siden med rigtige vilkår tilføjes i et senere trin.';

  @override
  String get settingsRate => 'Bedøm spillet';

  @override
  String get settingsResetProgress => 'Nulstil fremskridt';

  @override
  String get settingsResetTitle => 'Nulstille fremskridt?';

  @override
  String get settingsResetBody =>
      'Mock nulstilling. Alle falske mønter, hjerter og stjerner vender tilbage til startværdierne.';

  @override
  String get settingsLanguage => 'Sprog';

  @override
  String get settingsLanguageTitle => 'Vælg dit sprog';

  @override
  String get settingsLanguageSystem => 'Enhedens sprog';

  @override
  String get settingsLanguageChanged => 'Sproget ændret';

  @override
  String get hintFreeUsedTitle => 'Gratis tip brugt';

  @override
  String get hintFreeUsedBody =>
      'Se en kort annonce for at få endnu et tip på dette niveau.';

  @override
  String get hintUnlocked => 'Hint placeret';

  @override
  String get boosterFreeUse => 'Gratis brug';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (mock)';

  @override
  String get creditsTitle => 'Kreditter';

  @override
  String get creditsErrorTitle => 'Kunne ikke indlæse kreditter';

  @override
  String get creditsErrorBody => 'Krediteringsfilen mangler eller er ulæselig.';

  @override
  String get shopTitle => 'Butik';

  @override
  String get shopTabCoins => 'Mønter';

  @override
  String get shopTabBoosters => 'Boostere';

  @override
  String get shopTabSpecial => 'Specielt';

  @override
  String get shopRestore => 'Gendan køb';

  @override
  String get shopBadgeBest => 'BEDSTE VÆRDI';

  @override
  String get shopBadgeDiscount => '-30 %';

  @override
  String get shopCoins500Title => '500 mønter';

  @override
  String get shopCoins500Sub => 'En lille pose';

  @override
  String get shopCoins1500Title => '1, 500 mønter';

  @override
  String get shopCoins1500Sub => 'Plus 200 bonus';

  @override
  String get shopCoins4000Title => '4, 000 mønter';

  @override
  String get shopCoins4000Sub => 'Plus 800 bonus';

  @override
  String get shopHintsTitle => '5 tip';

  @override
  String get shopHintsSub => 'Afslør en terning';

  @override
  String get shopClearTitle => '3 klare lokkefugle';

  @override
  String get shopClearSub => 'Fjern forkerte terninger';

  @override
  String get shopNoAdsTitle => 'Fjern annoncer';

  @override
  String get shopNoAdsSub => 'Spil uden pauser';

  @override
  String get shopHeartsTitle => 'Ubegrænsede hjerter';

  @override
  String get shopHeartsSub => '7 dage med genforsøg';

  @override
  String shopPriceCoins(int coins) {
    return '$coins mønter';
  }

  @override
  String get rewardDailyTitle => 'Daglig belønning';

  @override
  String get rewardDailyIntro =>
      'Kom tilbage hver dag for en større belønning.';

  @override
  String rewardDayTitle(int day) {
    return 'Dag $day belønning';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Gør krav på $amount';
  }

  @override
  String get rewardComeBack => 'Kom tilbage i morgen';

  @override
  String rewardDay(int day) {
    return 'Dag $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Dag $day, hævdet';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Dag $day, i dag, $amount mønter';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Dag $day, låst';
  }

  @override
  String get gameLeaveTitle => 'Forlade niveauet?';

  @override
  String get gameLeaveBody => 'Dine fremskridt på dette niveau vil gå tabt.';

  @override
  String get gameLeaveConfirm => 'Forlad';

  @override
  String get gameRestartTitle => 'Genstart niveau?';

  @override
  String get gameRestartBody =>
      'Du vil miste et hjerte. (Hån: intet hjerte er brugt.)';

  @override
  String get gameRestartConfirm => 'Genstart';

  @override
  String get gameRestartTooltip => 'Genstart niveau';

  @override
  String get gameMovesCaption => 'FLYTTER sig';

  @override
  String gameMovesLeft(int count) {
    return '$count flytter til venstre';
  }

  @override
  String get gameUnlimitedMoves => 'Ubegrænsede bevægelser';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count af $max hjerter tilbage';
  }

  @override
  String get gameUnlimitedHearts => 'Ubegrænsede hjerter';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Låser op på niveau $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster brugt';
  }

  @override
  String get gameHintTakeBack => 'Tag denne die tilbage';

  @override
  String get gameTutorialPlace =>
      'Tryk på en terning og derefter på en tom celle for at placere den.';

  @override
  String get gameTutorialBoosters =>
      'Sidder fast? Boosters hjælper dig ud af et hjørne.';

  @override
  String get boosterHint => 'Tip';

  @override
  String get boosterUndo => 'Fortryd';

  @override
  String get boosterClearDecoys => 'Klare lokkefugle';

  @override
  String get boosterReveal => 'Afsløre';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Niveau fuldført!';

  @override
  String get dialogLoseTitle => 'Ude af bevægelser';

  @override
  String get dialogNoHeartsTitle => 'Ud af hjerter';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Ingen $booster tilbage';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Du har ingen $booster tilbage.';
  }

  @override
  String get winMoves => 'FLYTTER sig';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Næste niveau';

  @override
  String winNextLevelSemantics(int level) {
    return 'Næste niveau, niveau $level';
  }

  @override
  String get winDoubleCoins => 'x2 mønter · Annonce';

  @override
  String get winDoubleCoinsSemantics => 'Dobbeltmønter med en belønnet annonce';

  @override
  String get winReplay => 'Genafspilning';

  @override
  String get loseRetry => 'Prøv igen · 1 hjerte';

  @override
  String get loseExtraMoves => '+3 flytter · Se annonce';

  @override
  String get loseExtraMovesSemantics =>
      'Få tre ekstra træk med en belønnet annonce';

  @override
  String get buttonWatchAdPlusOne => 'Se annonce · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Køb · $coins mønter';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Næste hjerte i $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Refill · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Næste hjerte i 12:00';

  @override
  String get rejectLocked => 'Den terning er låst';

  @override
  String get rejectNoDice => 'Ingen terninger af den værdi tilbage';

  @override
  String get rejectNoMoves => 'Ingen bevægelser tilbage';

  @override
  String get rejectNothingToUndo => 'Intet at fortryde';

  @override
  String get rejectNoDecoys => 'Ingen lokkefugle at rydde';

  @override
  String get rejectAllCluesVisible => 'Alle spor er synlige';

  @override
  String get rejectNoHint => 'Intet tip tilgængeligt';

  @override
  String get rejectHintDie => 'En antydningsdie bliver, hvor den er';

  @override
  String get toastAdNotConnected => 'Annonceflowet er ikke forbundet endnu';

  @override
  String get toastShopNotConnected => 'Butikken er ikke tilsluttet endnu';

  @override
  String get toastStoreNotConnected => 'Butikken er ikke tilsluttet endnu';

  @override
  String get toastPurchaseNotConnected => 'Købsflowet er ikke tilsluttet endnu';

  @override
  String get toastRatingNotConnected =>
      'Butiksbedømmelsen er ikke forbundet endnu';

  @override
  String get toastMockReset => 'Nulstilling af mock fremskridt';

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
    return 'Die $value, brugt op';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Die $value, $count venstre';
  }

  @override
  String trayDieReusable(int value) {
    return 'Die $value, genanvendelig';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Række $row, kolonne $column, tom';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Række $row, kolonne $column, matrice $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Række $row, kolonne $column, matrice $value, låst';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Række $row, mål $target, nuværende $current, matcher ikke';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Række $row, mål $target, nuværende $current, matchet';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Række $row, mål $target, nuværende $current, over mål';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Række $row, mål $target, nuværende $current, under mål';
  }

  @override
  String clueRowHidden(int row) {
    return 'Række $row, skjult ledetråd';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Kolonne $column, mål $target, nuværende $current, matcher ikke';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Kolonne $column, mål $target, aktuel $current, matchet';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Kolonne $column, mål $target, nuværende $current, over mål';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Kolonne $column, mål $target, nuværende $current, under mål';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Kolonne $column, skjult ledetråd';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value af $max stjerner';
  }

  @override
  String coinsSemantics(int value) {
    return '$value mønter';
  }

  @override
  String get addCoins => 'Tilføj mønter';

  @override
  String get closeDialog => 'Luk dialog';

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
