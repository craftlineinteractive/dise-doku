// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Croatian (`hr`).
class AppLocalizationsHr extends AppLocalizations {
  AppLocalizationsHr([String locale = 'hr']) : super(locale);

  @override
  String get appTitle => 'DiceDoku';

  @override
  String get commonCancel => 'Odustani';

  @override
  String get commonClose => 'Zatvori';

  @override
  String get commonYes => 'da';

  @override
  String get commonReset => 'Resetiraj';

  @override
  String get commonRetry => 'Pokušaj ponovo';

  @override
  String get commonBack => 'natrag';

  @override
  String get commonHome => 'Dom';

  @override
  String get commonNext => 'Dalje';

  @override
  String get commonGotIt => 'shvaćam';

  @override
  String get commonLoading => 'Učitavanje';

  @override
  String get commonWatchAd => 'Pogledajte reklamu';

  @override
  String get commonAdPlaying => 'Oglas nije povezan u ovoj verziji';

  @override
  String get commonNotNow => 'Ne sad';

  @override
  String commonLevelTitle(int level) {
    return 'Razina $level';
  }

  @override
  String get homePlay => 'IGRAJ';

  @override
  String get homeReward => 'Nagrada';

  @override
  String get homeShop => 'Trgovina';

  @override
  String get homeNoAds => 'Nema reklama';

  @override
  String get homeSettings => 'postavke';

  @override
  String homeNextHeartIn(String time) {
    return 'Sljedeće srce u $time';
  }

  @override
  String get homeExitHint => 'Ponovno pritisnite natrag za izlaz';

  @override
  String get settingsTitle => 'postavke';

  @override
  String get settingsMusic => 'Glazba';

  @override
  String get settingsSfx => 'Zvučni efekti';

  @override
  String get settingsHaptics => 'Opipljivost';

  @override
  String get settingsHapticsSub => 'Vibracija na slavinama i šibicama';

  @override
  String get settingsReduceMotion => 'Smanjite kretanje';

  @override
  String get settingsReduceMotionSub => 'Preskoči ulazne animacije na stranicu';

  @override
  String get settingsRestore => 'Vratite kupnje';

  @override
  String get settingsPrivacy => 'Politika privatnosti';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Privatnost';

  @override
  String get settingsPrivacyBody =>
      'Lažni tekst pravila. Stranica pravih pravila dodaje se u kasnijem koraku.';

  @override
  String get settingsTerms => 'Uvjeti usluge';

  @override
  String get settingsTermsTitle => 'Uvjeti';

  @override
  String get settingsTermsBody =>
      'Tekst lažnih uvjeta. Stranica pravih uvjeta dodaje se u kasnijem koraku.';

  @override
  String get settingsRate => 'Ocijenite igru';

  @override
  String get settingsResetProgress => 'Poništi napredak';

  @override
  String get settingsResetTitle => 'Poništiti napredak?';

  @override
  String get settingsResetBody =>
      'Lažno resetiranje. Svi lažni novčići, srca i zvjezdice vraćaju se na početne vrijednosti.';

  @override
  String get settingsLanguage => 'Jezik';

  @override
  String get settingsLanguageTitle => 'Odaberite svoj jezik';

  @override
  String get settingsLanguageSystem => 'Jezik uređaja';

  @override
  String get settingsLanguageChanged => 'Jezik promijenjen';

  @override
  String get hintFreeUsedTitle => 'Korišten besplatni savjet';

  @override
  String get hintFreeUsedBody =>
      'Pogledajte kratki oglas kako biste dobili još jedan savjet na ovoj razini.';

  @override
  String get hintUnlocked => 'Savjet je postavljen';

  @override
  String get boosterFreeUse => 'Besplatno korištenje';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (ismijavanje)';

  @override
  String get creditsTitle => 'Zasluge';

  @override
  String get creditsErrorTitle => 'Nije moguće učitati kredite';

  @override
  String get creditsErrorBody =>
      'Datoteka sa zaslugama nedostaje ili je nečitljiva.';

  @override
  String get shopTitle => 'Trgovina';

  @override
  String get shopTabCoins => 'Kovanice';

  @override
  String get shopTabBoosters => 'Pojačivači';

  @override
  String get shopTabSpecial => 'Posebna';

  @override
  String get shopRestore => 'Vratite kupnje';

  @override
  String get shopBadgeBest => 'NAJBOLJA VRIJEDNOST';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => '500 kovanice';

  @override
  String get shopCoins500Sub => 'Mala torbica';

  @override
  String get shopCoins1500Title => '1,500 kovanice';

  @override
  String get shopCoins1500Sub => 'Plus 200 bonus';

  @override
  String get shopCoins4000Title => 'Kovanice 4,000';

  @override
  String get shopCoins4000Sub => 'Plus 800 bonus';

  @override
  String get shopHintsTitle => '5 savjeti';

  @override
  String get shopHintsSub => 'Otkrijte kockicu';

  @override
  String get shopClearTitle => '3 čisti mamci';

  @override
  String get shopClearSub => 'Ukloni pogrešne kockice';

  @override
  String get shopNoAdsTitle => 'Ukloni oglase';

  @override
  String get shopNoAdsSub => 'Igrajte bez pauze';

  @override
  String get shopHeartsTitle => 'Neograničena srca';

  @override
  String get shopHeartsSub => '7 dana ponovnih pokušaja';

  @override
  String shopPriceCoins(int coins) {
    return '$coins kovanice';
  }

  @override
  String get rewardDailyTitle => 'Dnevna nagrada';

  @override
  String get rewardDailyIntro => 'Vraćajte se svaki dan za veću nagradu.';

  @override
  String rewardDayTitle(int day) {
    return 'Dan $day nagrada';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Potražite $amount';
  }

  @override
  String get rewardComeBack => 'Vrati se sutra';

  @override
  String rewardDay(int day) {
    return 'Dan $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Dan $day, potraživan';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Dan $day, danas, $amount kovanice';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Dan $day, zaključano';
  }

  @override
  String get gameLeaveTitle => 'Napustiti razinu?';

  @override
  String get gameLeaveBody => 'Vaš napredak na ovoj razini bit će izgubljen.';

  @override
  String get gameLeaveConfirm => 'Otiđi';

  @override
  String get gameRestartTitle => 'Ponovo pokrenuti razinu?';

  @override
  String get gameRestartBody =>
      'Izgubit ćeš srce. (Ismijavanje: srce nije potrošeno.)';

  @override
  String get gameRestartConfirm => 'Ponovno pokretanje';

  @override
  String get gameRestartTooltip => 'Razina ponovnog pokretanja';

  @override
  String get gameMovesCaption => 'POTEZE';

  @override
  String gameMovesLeft(int count) {
    return '$count se pomiče lijevo';
  }

  @override
  String get gameUnlimitedMoves => 'Neograničeni potezi';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count od $max srca lijevo';
  }

  @override
  String get gameUnlimitedHearts => 'Neograničena srca';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Otključava se na razini $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return 'Koristi se $booster';
  }

  @override
  String get gameHintTakeBack => 'Uzmi ovu kockicu natrag';

  @override
  String get gameTutorialPlace =>
      'Dodirnite kockicu, a zatim praznu ćeliju da je postavite.';

  @override
  String get gameTutorialBoosters =>
      'Zapelo? Pojačala vam pomažu da izađete iz kuta.';

  @override
  String get boosterHint => 'Savjet';

  @override
  String get boosterUndo => 'Poništi';

  @override
  String get boosterClearDecoys => 'Čisti mamci';

  @override
  String get boosterReveal => 'otkriti';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Razina završena!';

  @override
  String get dialogLoseTitle => 'Bez poteza';

  @override
  String get dialogNoHeartsTitle => 'Izvan srca';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Nema više $booster';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Nemate više $booster.';
  }

  @override
  String get winMoves => 'POTEZE';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Sljedeća razina';

  @override
  String winNextLevelSemantics(int level) {
    return 'Sljedeća razina, razina $level';
  }

  @override
  String get winDoubleCoins => 'x2 novčići · Oglas';

  @override
  String get winDoubleCoinsSemantics => 'Dupli novčići s nagrađenim oglasom';

  @override
  String get winReplay => 'Replay';

  @override
  String get loseRetry => 'Pokušaj ponovo · 1 srce';

  @override
  String get loseExtraMoves => '+3 potezi · Pogledajte oglas';

  @override
  String get loseExtraMovesSemantics =>
      'Dobijte tri dodatna poteza s nagrađenim oglasom';

  @override
  String get buttonWatchAdPlusOne => 'Pogledajte oglas · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Kupite · $coins novčiće';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Sljedeće srce u $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Ponovno punjenje · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Sljedeće srce u 12:00';

  @override
  String get rejectLocked => 'Ta kocka je zaključana';

  @override
  String get rejectNoDice => 'Nema više kocki te vrijednosti';

  @override
  String get rejectNoMoves => 'Nema preostalih poteza';

  @override
  String get rejectNothingToUndo => 'Ništa za poništiti';

  @override
  String get rejectNoDecoys => 'Nema mamaca za čišćenje';

  @override
  String get rejectAllCluesVisible => 'Svi tragovi su vidljivi';

  @override
  String get rejectNoHint => 'Nema dostupnih savjeta';

  @override
  String get rejectHintDie => 'Kocka za naznake ostaje gdje jest';

  @override
  String get toastAdNotConnected => 'Tijek oglasa još nije povezan';

  @override
  String get toastShopNotConnected => 'Trgovina još nije povezana';

  @override
  String get toastStoreNotConnected => 'Trgovina još nije povezana';

  @override
  String get toastPurchaseNotConnected => 'Tijek kupnje još nije povezan';

  @override
  String get toastRatingNotConnected => 'Ocjena trgovine još nije povezana';

  @override
  String get toastMockReset => 'Poništavanje lažnog napretka';

  @override
  String dieNormal(int value) {
    return 'Umri $value';
  }

  @override
  String dieLocked(int value) {
    return 'Die $value, zaključano';
  }

  @override
  String dieDecoy(int value) {
    return 'Mamac $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Matrica $value, iskorištena';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Die $value, $count lijevo';
  }

  @override
  String trayDieReusable(int value) {
    return 'Matrica $value, za višekratnu upotrebu';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Red $row, stupac $column, prazno';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Red $row, stupac $column, matrica $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Redak $row, stupac $column, matrica $value, zaključano';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Redak $row, cilj $target, trenutni $current, ne podudara se';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Redak $row, cilj $target, trenutni $current, podudaranje';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Redak $row, cilj $target, trenutni $current, iznad cilja';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Redak $row, cilj $target, trenutni $current, ispod cilja';
  }

  @override
  String clueRowHidden(int row) {
    return 'Red $row, skriveni trag';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Stupac $column, cilj $target, trenutni $current, ne podudara se';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Stupac $column, cilj $target, trenutni $current, podudaranje';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Stupac $column, cilj $target, trenutni $current, preko cilja';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Stupac $column, cilj $target, trenutni $current, ispod cilja';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Stupac $column, skriveni trag';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value od $max zvijezda';
  }

  @override
  String coinsSemantics(int value) {
    return '$value kovanice';
  }

  @override
  String get addCoins => 'Dodajte novčiće';

  @override
  String get closeDialog => 'Zatvori dijalog';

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
