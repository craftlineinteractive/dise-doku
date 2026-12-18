// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovak (`sk`).
class AppLocalizationsSk extends AppLocalizations {
  AppLocalizationsSk([String locale = 'sk']) : super(locale);

  @override
  String get appTitle => 'DiceDoku';

  @override
  String get commonCancel => 'Zrušiť';

  @override
  String get commonClose => 'Zavrieť';

  @override
  String get commonYes => 'áno';

  @override
  String get commonReset => 'Resetovať';

  @override
  String get commonRetry => 'Skúste to znova';

  @override
  String get commonBack => 'Späť';

  @override
  String get commonHome => 'Domov';

  @override
  String get commonNext => 'Ďalej';

  @override
  String get commonGotIt => 'Dobre';

  @override
  String get commonLoading => 'Načítava sa';

  @override
  String get commonWatchAd => 'Pozrite si reklamu';

  @override
  String get commonAdPlaying => 'Reklama v tejto zostave nie je pripojená';

  @override
  String get commonNotNow => 'Teraz nie';

  @override
  String commonLevelTitle(int level) {
    return 'Úroveň $level';
  }

  @override
  String get homePlay => 'HRAŤ';

  @override
  String get homeReward => 'Odmena';

  @override
  String get homeShop => 'Obchod';

  @override
  String get homeNoAds => 'Žiadne reklamy';

  @override
  String get homeSettings => 'Nastavenia';

  @override
  String homeNextHeartIn(String time) {
    return 'Ďalšie srdce v $time';
  }

  @override
  String get homeExitHint => 'Opätovným stlačením späť ukončíte';

  @override
  String get settingsTitle => 'Nastavenia';

  @override
  String get settingsMusic => 'Hudba';

  @override
  String get settingsSfx => 'Zvukové efekty';

  @override
  String get settingsHaptics => 'Haptika';

  @override
  String get settingsHapticsSub => 'Vibrujte na kohútiku a zápalkách';

  @override
  String get settingsReduceMotion => 'Znížte pohyb';

  @override
  String get settingsReduceMotionSub => 'Preskočiť animácie vstupu na stránku';

  @override
  String get settingsRestore => 'Obnoviť nákupy';

  @override
  String get settingsPrivacy => 'Zásady ochrany osobných údajov';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Ochrana osobných údajov';

  @override
  String get settingsPrivacyBody =>
      'Falošný text zásad. Stránka skutočnej politiky sa pridá v neskoršom kroku.';

  @override
  String get settingsTerms => 'Zmluvné podmienky';

  @override
  String get settingsTermsTitle => 'Podmienky';

  @override
  String get settingsTermsBody =>
      'Posmešný text výrazov. Stránka skutočných podmienok sa pridá v neskoršom kroku.';

  @override
  String get settingsRate => 'Ohodnoťte hru';

  @override
  String get settingsResetProgress => 'Resetovať priebeh';

  @override
  String get settingsResetTitle => 'Resetovať priebeh?';

  @override
  String get settingsResetBody =>
      'Falošný reset. Všetky falošné mince, srdcia a hviezdy sa vrátia na východiskové hodnoty.';

  @override
  String get settingsLanguage => 'Jazyk';

  @override
  String get settingsLanguageTitle => 'Vyberte si jazyk';

  @override
  String get settingsLanguageSystem => 'Jazyk zariadenia';

  @override
  String get settingsLanguageChanged => 'Jazyk zmenený';

  @override
  String get hintFreeUsedTitle => 'Použitá voľná nápoveda';

  @override
  String get hintFreeUsedBody =>
      'Pozrite si krátku reklamu a získajte ďalšiu nápovedu na tejto úrovni.';

  @override
  String get hintUnlocked => 'Nápoveda umiestnená';

  @override
  String get boosterFreeUse => 'Bezplatné použitie';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (napodobenina)';

  @override
  String get creditsTitle => 'Kredity';

  @override
  String get creditsErrorTitle => 'Nepodarilo sa načítať kredity';

  @override
  String get creditsErrorBody => 'Súbor kreditov chýba alebo je nečitateľný.';

  @override
  String get shopTitle => 'Obchod';

  @override
  String get shopTabCoins => 'Mince';

  @override
  String get shopTabBoosters => 'Posilňovače';

  @override
  String get shopTabSpecial => 'Špeciálne';

  @override
  String get shopRestore => 'Obnoviť nákupy';

  @override
  String get shopBadgeBest => 'NAJLEPŠIA HODNOTA';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => 'Mince 500';

  @override
  String get shopCoins500Sub => 'Malé vrecko';

  @override
  String get shopCoins1500Title => 'Mince 1,500';

  @override
  String get shopCoins1500Sub => 'Plus bonus 200';

  @override
  String get shopCoins4000Title => 'Mince 4,000';

  @override
  String get shopCoins4000Sub => 'Plus bonus 800';

  @override
  String get shopHintsTitle => '5 rady';

  @override
  String get shopHintsSub => 'Odhaliť kocku';

  @override
  String get shopClearTitle => '3 jasné návnady';

  @override
  String get shopClearSub => 'Odstráňte nesprávne kocky';

  @override
  String get shopNoAdsTitle => 'Odstráňte reklamy';

  @override
  String get shopNoAdsSub => 'Hrajte bez prestávok';

  @override
  String get shopHeartsTitle => 'Neobmedzené srdcia';

  @override
  String get shopHeartsSub => '7 dní opakovaní';

  @override
  String shopPriceCoins(int coins) {
    return 'Mince $coins';
  }

  @override
  String get rewardDailyTitle => 'Denná odmena';

  @override
  String get rewardDailyIntro => 'Vráťte sa každý deň pre väčšiu odmenu.';

  @override
  String rewardDayTitle(int day) {
    return 'Deň $day odmena';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Nárokujte si $amount';
  }

  @override
  String get rewardComeBack => 'Vráťte sa zajtra';

  @override
  String rewardDay(int day) {
    return 'Deň $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Deň $day, nárokované';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Deň $day, dnes, mince $amount';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Deň $day, zamknuté';
  }

  @override
  String get gameLeaveTitle => 'Opustiť úroveň?';

  @override
  String get gameLeaveBody => 'Váš postup v tejto úrovni bude stratený.';

  @override
  String get gameLeaveConfirm => 'Odísť';

  @override
  String get gameRestartTitle => 'Reštartovať úroveň?';

  @override
  String get gameRestartBody =>
      'Prídeš o srdce. (Smiešne: žiadne srdce nie je vyčerpané.)';

  @override
  String get gameRestartConfirm => 'Reštartujte';

  @override
  String get gameRestartTooltip => 'Reštartujte úroveň';

  @override
  String get gameMovesCaption => 'POHYBUJE SA';

  @override
  String gameMovesLeft(int count) {
    return '$count sa presunie doľava';
  }

  @override
  String get gameUnlimitedMoves => 'Neobmedzené pohyby';

  @override
  String gameHeartsLeft(int count, int max) {
    return 'Zostáva $count zo sŕdc $max';
  }

  @override
  String get gameUnlimitedHearts => 'Neobmedzené srdcia';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Odomyká sa na úrovni $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return 'Použité $booster';
  }

  @override
  String get gameHintTakeBack => 'Vezmite túto kocku späť';

  @override
  String get gameTutorialPlace =>
      'Klepnutím na kocku a potom na prázdnu bunku ju umiestnite.';

  @override
  String get gameTutorialBoosters =>
      'Zaseknutý? Posilňovače vám pomôžu dostať sa z rohu.';

  @override
  String get boosterHint => 'Nápoveda';

  @override
  String get boosterUndo => 'Vrátiť späť';

  @override
  String get boosterClearDecoys => 'Clear Decoys';

  @override
  String get boosterReveal => 'Odhaliť';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Úroveň dokončená!';

  @override
  String get dialogLoseTitle => 'Bez ťahov';

  @override
  String get dialogNoHeartsTitle => 'Bez sŕdc';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Nezostáva žiadny $booster';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Nezostali vám žiadne $booster.';
  }

  @override
  String get winMoves => 'POHYBUJE SA';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Ďalšia úroveň';

  @override
  String winNextLevelSemantics(int level) {
    return 'Ďalšia úroveň, úroveň $level';
  }

  @override
  String get winDoubleCoins => 'x2 mince · Ad';

  @override
  String get winDoubleCoinsSemantics => 'Dvojité mince s reklamou s odmenou';

  @override
  String get winReplay => 'Prehrať znova';

  @override
  String get loseRetry => 'Opakovať · Srdce 1';

  @override
  String get loseExtraMoves => '+3 sa pohybuje · Sledujte reklamu';

  @override
  String get loseExtraMovesSemantics =>
      'Získajte tri ďalšie ťahy s reklamou s odmenou';

  @override
  String get buttonWatchAdPlusOne => 'Pozrieť reklamu · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Kúpiť · mince $coins';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Ďalšie srdce v $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Náplň · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Ďalšie srdce v 12:00';

  @override
  String get rejectLocked => 'Tá kocka je zamknutá';

  @override
  String get rejectNoDice => 'Nezostala žiadna kocka tejto hodnoty';

  @override
  String get rejectNoMoves => 'Nezostali žiadne pohyby';

  @override
  String get rejectNothingToUndo => 'Niet čo vrátiť späť';

  @override
  String get rejectNoDecoys => 'Žiadne návnady na čistenie';

  @override
  String get rejectAllCluesVisible => 'Všetky stopy sú viditeľné';

  @override
  String get rejectNoHint => 'Nie je k dispozícii žiadna nápoveda';

  @override
  String get rejectHintDie => 'Nápovedná kocka zostane tam, kde je';

  @override
  String get toastAdNotConnected => 'Tok reklám ešte nie je pripojený';

  @override
  String get toastShopNotConnected => 'Obchod ešte nie je pripojený';

  @override
  String get toastStoreNotConnected => 'Obchod ešte nie je pripojený';

  @override
  String get toastPurchaseNotConnected => 'Nákupný tok ešte nie je pripojený';

  @override
  String get toastRatingNotConnected =>
      'Hodnotenie obchodu ešte nie je pripojené';

  @override
  String get toastMockReset => 'Falošný priebeh resetovania';

  @override
  String dieNormal(int value) {
    return 'Matica $value';
  }

  @override
  String dieLocked(int value) {
    return 'Matica $value, uzamknutá';
  }

  @override
  String dieDecoy(int value) {
    return 'Nástražník $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Matrica $value, spotrebovaná';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Matica $value, $count vľavo';
  }

  @override
  String trayDieReusable(int value) {
    return 'Matrica $value, opakovane použiteľná';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Riadok $row, stĺpec $column, prázdny';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Riadok $row, stĺpec $column, matrica $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Rad $row, stĺpec $column, matrica $value, uzamknuté';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Riadok $row, cieľ $target, aktuálny $current, nezhoduje sa';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Riadok $row, cieľ $target, aktuálny $current, spárované';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Riadok $row, cieľ $target, aktuálny $current, nad cieľom';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Riadok $row, cieľ $target, aktuálny $current, pod cieľom';
  }

  @override
  String clueRowHidden(int row) {
    return 'Rad $row, skrytá stopa';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Stĺpec $column, cieľ $target, aktuálny $current, nezhoduje sa';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Stĺpec $column, cieľ $target, aktuálny $current, spárované';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Stĺpec $column, cieľ $target, aktuálny $current, nad cieľom';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Stĺpec $column, cieľ $target, aktuálny $current, pod cieľom';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Stĺpec $column, skrytá stopa';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value z hviezd $max';
  }

  @override
  String coinsSemantics(int value) {
    return 'Mince $value';
  }

  @override
  String get addCoins => 'Pridajte mince';

  @override
  String get closeDialog => 'Zavrieť dialógové okno';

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
