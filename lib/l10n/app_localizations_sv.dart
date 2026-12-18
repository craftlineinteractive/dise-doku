// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get appTitle => 'DiceDoku';

  @override
  String get commonCancel => 'Avbryt';

  @override
  String get commonClose => 'Stäng';

  @override
  String get commonYes => 'Ja';

  @override
  String get commonReset => 'Återställ';

  @override
  String get commonRetry => 'Försök igen';

  @override
  String get commonBack => 'Tillbaka';

  @override
  String get commonHome => 'Hem';

  @override
  String get commonNext => 'Nästa';

  @override
  String get commonGotIt => 'Jag förstår';

  @override
  String get commonLoading => 'Laddar';

  @override
  String get commonWatchAd => 'Se annons';

  @override
  String get commonAdPlaying => 'Annonsen är inte ansluten i den här versionen';

  @override
  String get commonNotNow => 'Inte nu';

  @override
  String commonLevelTitle(int level) {
    return 'Nivå $level';
  }

  @override
  String get homePlay => 'SPELA';

  @override
  String get homeReward => 'Belöning';

  @override
  String get homeShop => 'Handla';

  @override
  String get homeNoAds => 'Inga annonser';

  @override
  String get homeSettings => 'Inställningar';

  @override
  String homeNextHeartIn(String time) {
    return 'Nästa hjärta i $time';
  }

  @override
  String get homeExitHint => 'Tryck tillbaka igen för att avsluta';

  @override
  String get settingsTitle => 'Inställningar';

  @override
  String get settingsMusic => 'Musik';

  @override
  String get settingsSfx => 'Ljudeffekter';

  @override
  String get settingsHaptics => 'Haptics';

  @override
  String get settingsHapticsSub => 'Vibrera på kranar och tändstickor';

  @override
  String get settingsReduceMotion => 'Minska rörelse';

  @override
  String get settingsReduceMotionSub => 'Hoppa över sidans ingångsanimationer';

  @override
  String get settingsRestore => 'Återställ inköp';

  @override
  String get settingsPrivacy => 'Integritetspolicy';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Sekretess';

  @override
  String get settingsPrivacyBody =>
      'Mock policytext. Den riktiga policysidan läggs till i ett senare steg.';

  @override
  String get settingsTerms => 'Användarvillkor';

  @override
  String get settingsTermsTitle => 'Villkor';

  @override
  String get settingsTermsBody =>
      'Mock termer text. Sidan med verkliga termer läggs till i ett senare steg.';

  @override
  String get settingsRate => 'Betygsätt spelet';

  @override
  String get settingsResetProgress => 'Återställ förloppet';

  @override
  String get settingsResetTitle => 'Återställa förloppet?';

  @override
  String get settingsResetBody =>
      'Mock återställning. Alla skenmynt, hjärtan och stjärnor återgår till startvärdena.';

  @override
  String get settingsLanguage => 'Språk';

  @override
  String get settingsLanguageTitle => 'Välj ditt språk';

  @override
  String get settingsLanguageSystem => 'Enhetens språk';

  @override
  String get settingsLanguageChanged => 'Språket har ändrats';

  @override
  String get hintFreeUsedTitle => 'Gratis tips används';

  @override
  String get hintFreeUsedBody =>
      'Titta på en kort annons för att få ytterligare ett tips om den här nivån.';

  @override
  String get hintUnlocked => 'Tips placerad';

  @override
  String get boosterFreeUse => 'Fri användning';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (låtsas)';

  @override
  String get creditsTitle => 'Krediter';

  @override
  String get creditsErrorTitle => 'Kunde inte ladda krediter';

  @override
  String get creditsErrorBody => 'Kreditfilen saknas eller är oläsbar.';

  @override
  String get shopTitle => 'Handla';

  @override
  String get shopTabCoins => 'Mynt';

  @override
  String get shopTabBoosters => 'Boosters';

  @override
  String get shopTabSpecial => 'Speciellt';

  @override
  String get shopRestore => 'Återställ inköp';

  @override
  String get shopBadgeBest => 'BÄSTA VÄRDE';

  @override
  String get shopBadgeDiscount => '-30 %';

  @override
  String get shopCoins500Title => '500 mynt';

  @override
  String get shopCoins500Sub => 'En liten påse';

  @override
  String get shopCoins1500Title => '1, 500 mynt';

  @override
  String get shopCoins1500Sub => 'Plus 200 bonus';

  @override
  String get shopCoins4000Title => '4, 000 mynt';

  @override
  String get shopCoins4000Sub => 'Plus 800 bonus';

  @override
  String get shopHintsTitle => '5 tips';

  @override
  String get shopHintsSub => 'Avslöja en tärning';

  @override
  String get shopClearTitle => '3 klara lockbeten';

  @override
  String get shopClearSub => 'Ta bort fel tärningar';

  @override
  String get shopNoAdsTitle => 'Ta bort annonser';

  @override
  String get shopNoAdsSub => 'Spela utan pauser';

  @override
  String get shopHeartsTitle => 'Obegränsade hjärtan';

  @override
  String get shopHeartsSub => '7 dagar av försök';

  @override
  String shopPriceCoins(int coins) {
    return '$coins mynt';
  }

  @override
  String get rewardDailyTitle => 'Daglig belöning';

  @override
  String get rewardDailyIntro =>
      'Kom tillbaka varje dag för en större belöning.';

  @override
  String rewardDayTitle(int day) {
    return 'Dag $day belöning';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Gör anspråk på $amount';
  }

  @override
  String get rewardComeBack => 'Kom tillbaka imorgon';

  @override
  String rewardDay(int day) {
    return 'Dag $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Dag $day, hävdade';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Dag $day, idag, $amount mynt';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Dag $day, låst';
  }

  @override
  String get gameLeaveTitle => 'Lämna nivån?';

  @override
  String get gameLeaveBody =>
      'Dina framsteg på denna nivå kommer att gå förlorade.';

  @override
  String get gameLeaveConfirm => 'Lämna';

  @override
  String get gameRestartTitle => 'Starta om nivån?';

  @override
  String get gameRestartBody =>
      'Du kommer att tappa ett hjärta. (Mock: inget hjärta går åt.)';

  @override
  String get gameRestartConfirm => 'Starta om';

  @override
  String get gameRestartTooltip => 'Starta om nivån';

  @override
  String get gameMovesCaption => 'RÖR sig';

  @override
  String gameMovesLeft(int count) {
    return '$count flyttar till vänster';
  }

  @override
  String get gameUnlimitedMoves => 'Obegränsade drag';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count av $max hjärtan kvar';
  }

  @override
  String get gameUnlimitedHearts => 'Obegränsade hjärtan';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Låser upp på nivå $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster används';
  }

  @override
  String get gameHintTakeBack => 'Ta tillbaka den här tärningen';

  @override
  String get gameTutorialPlace =>
      'Tryck på en tärning och sedan på en tom cell för att placera den.';

  @override
  String get gameTutorialBoosters =>
      'Fastnat? Booster hjälper dig ur ett hörn.';

  @override
  String get boosterHint => 'Tips';

  @override
  String get boosterUndo => 'Ångra';

  @override
  String get boosterClearDecoys => 'Rensa lockbeten';

  @override
  String get boosterReveal => 'Avslöja';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Nivå klar!';

  @override
  String get dialogLoseTitle => 'Utan rörelser';

  @override
  String get dialogNoHeartsTitle => 'Utom hjärtan';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Ingen $booster kvar';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Du har ingen $booster kvar.';
  }

  @override
  String get winMoves => 'RÖR sig';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Nästa nivå';

  @override
  String winNextLevelSemantics(int level) {
    return 'Nästa nivå, nivå $level';
  }

  @override
  String get winDoubleCoins => 'x2 mynt · Annons';

  @override
  String get winDoubleCoinsSemantics => 'Dubbla mynt med en belönad annons';

  @override
  String get winReplay => 'Spela om';

  @override
  String get loseRetry => 'Försök igen · 1 hjärta';

  @override
  String get loseExtraMoves => '+3 flyttar · Se annons';

  @override
  String get loseExtraMovesSemantics =>
      'Få tre extra drag med en belönad annons';

  @override
  String get buttonWatchAdPlusOne => 'Se annons · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Köp · $coins mynt';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Nästa hjärta i $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Refill · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Nästa hjärta i 12:00';

  @override
  String get rejectLocked => 'Den tärningen är låst';

  @override
  String get rejectNoDice => 'Inga tärningar kvar med det värdet';

  @override
  String get rejectNoMoves => 'Inga drag kvar';

  @override
  String get rejectNothingToUndo => 'Inget att ångra';

  @override
  String get rejectNoDecoys => 'Inga lockbeten att rensa';

  @override
  String get rejectAllCluesVisible => 'Alla ledtrådar är synliga';

  @override
  String get rejectNoHint => 'Ingen ledtråd tillgänglig';

  @override
  String get rejectHintDie => 'En ledtråd förblir där den är';

  @override
  String get toastAdNotConnected => 'Annonsflödet är inte anslutet ännu';

  @override
  String get toastShopNotConnected => 'Butiken är inte ansluten ännu';

  @override
  String get toastStoreNotConnected => 'Butiken är inte ansluten än';

  @override
  String get toastPurchaseNotConnected => 'Köpflödet är inte anslutet ännu';

  @override
  String get toastRatingNotConnected => 'Butiksbetyget är inte anslutet än';

  @override
  String get toastMockReset => 'Spotförloppsåterställning';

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
    return 'Decoy die $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Die $value, förbrukad';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Die $value, $count vänster';
  }

  @override
  String trayDieReusable(int value) {
    return 'Die $value, återanvändbar';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Rad $row, kolumn $column, tom';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Rad $row, kolumn $column, matris $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Rad $row, kolumn $column, matris $value, låst';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Rad $row, mål $target, nuvarande $current, matchas inte';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Rad $row, mål $target, aktuell $current, matchad';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Rad $row, mål $target, nuvarande $current, över mål';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Rad $row, mål $target, nuvarande $current, under mål';
  }

  @override
  String clueRowHidden(int row) {
    return 'Rad $row, dold ledtråd';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Kolumn $column, mål $target, aktuell $current, matchas inte';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Kolumn $column, mål $target, aktuell $current, matchad';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Kolumn $column, mål $target, nuvarande $current, över målet';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Kolumn $column, mål $target, nuvarande $current, under mål';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Kolumn $column, dold ledtråd';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value av $max stjärnor';
  }

  @override
  String coinsSemantics(int value) {
    return '$value mynt';
  }

  @override
  String get addCoins => 'Lägg till mynt';

  @override
  String get closeDialog => 'Stäng dialogrutan';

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
