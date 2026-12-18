// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hungarian (`hu`).
class AppLocalizationsHu extends AppLocalizations {
  AppLocalizationsHu([String locale = 'hu']) : super(locale);

  @override
  String get appTitle => 'DiceDoku';

  @override
  String get commonCancel => 'Mégsem';

  @override
  String get commonClose => 'Bezárás';

  @override
  String get commonYes => 'Igen';

  @override
  String get commonReset => 'Reset';

  @override
  String get commonRetry => 'Próbálja újra';

  @override
  String get commonBack => 'Vissza';

  @override
  String get commonHome => 'Otthon';

  @override
  String get commonNext => 'Következő';

  @override
  String get commonGotIt => 'Értem';

  @override
  String get commonLoading => 'Betöltés';

  @override
  String get commonWatchAd => 'Nézze meg a hirdetést';

  @override
  String get commonAdPlaying =>
      'A hirdetés nincs összekapcsolva ebben a buildben';

  @override
  String get commonNotNow => 'Most nem';

  @override
  String commonLevelTitle(int level) {
    return '$level szint';
  }

  @override
  String get homePlay => 'JÁTÉK';

  @override
  String get homeReward => 'Jutalom';

  @override
  String get homeShop => 'Bolt';

  @override
  String get homeNoAds => 'Nincsenek hirdetések';

  @override
  String get homeSettings => 'Beállítások elemre';

  @override
  String homeNextHeartIn(String time) {
    return 'Következő szív a $time-ben';
  }

  @override
  String get homeExitHint => 'Nyomja meg ismét a vissza gombot a kilépéshez';

  @override
  String get settingsTitle => 'Beállítások elemre';

  @override
  String get settingsMusic => 'Zene';

  @override
  String get settingsSfx => 'Hangeffektusok';

  @override
  String get settingsHaptics => 'Haptics';

  @override
  String get settingsHapticsSub => 'Rezgés a csapokon és a gyufán';

  @override
  String get settingsReduceMotion => 'Csökkentse a mozgást';

  @override
  String get settingsReduceMotionSub => 'Az oldalbelépő animációk kihagyása';

  @override
  String get settingsRestore => 'Vásárlások visszaállítása';

  @override
  String get settingsPrivacy => 'Adatvédelmi szabályzat';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Adatvédelem';

  @override
  String get settingsPrivacyBody =>
      'Hamis politika szövege. A valódi irányelv oldalt egy későbbi lépésben adjuk hozzá.';

  @override
  String get settingsTerms => 'Szolgáltatási feltételek';

  @override
  String get settingsTermsTitle => 'Feltételek';

  @override
  String get settingsTermsBody =>
      'Hamis kifejezések szövege. A valódi feltételek oldala egy későbbi lépésben kerül hozzáadásra.';

  @override
  String get settingsRate => 'Értékeld a játékot';

  @override
  String get settingsResetProgress => 'Állítsa vissza a folyamatot';

  @override
  String get settingsResetTitle => 'Visszaállítja a folyamatot?';

  @override
  String get settingsResetBody =>
      'Mock reset. Minden álérme, szív és csillag visszatér a kiindulási értékre.';

  @override
  String get settingsLanguage => 'Nyelv';

  @override
  String get settingsLanguageTitle => 'Válassza ki a nyelvet';

  @override
  String get settingsLanguageSystem => 'Az eszköz nyelve';

  @override
  String get settingsLanguageChanged => 'A nyelv megváltozott';

  @override
  String get hintFreeUsedTitle => 'Ingyenes tipp használt';

  @override
  String get hintFreeUsedBody =>
      'Nézzen meg egy rövid hirdetést, hogy még egy tippet kapjon ezen a szinten.';

  @override
  String get hintUnlocked => 'Tipp elhelyezve';

  @override
  String get boosterFreeUse => 'Ingyenes használat';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (ál)';

  @override
  String get creditsTitle => 'Kredit';

  @override
  String get creditsErrorTitle => 'Nem sikerült betölteni a krediteket';

  @override
  String get creditsErrorBody => 'A kreditfájl hiányzik vagy olvashatatlan.';

  @override
  String get shopTitle => 'Bolt';

  @override
  String get shopTabCoins => 'Érmék';

  @override
  String get shopTabBoosters => 'Boosterek';

  @override
  String get shopTabSpecial => 'Különleges';

  @override
  String get shopRestore => 'Vásárlások visszaállítása';

  @override
  String get shopBadgeBest => 'LEGJOBB ÉRTÉK';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => '500 érmék';

  @override
  String get shopCoins500Sub => 'Egy kis tasak';

  @override
  String get shopCoins1500Title => '1,500 érmék';

  @override
  String get shopCoins1500Sub => 'Plusz 200 bónusz';

  @override
  String get shopCoins4000Title => '4,000 érmék';

  @override
  String get shopCoins4000Sub => 'Plusz 800 bónusz';

  @override
  String get shopHintsTitle => '5 tippek';

  @override
  String get shopHintsSub => 'Mutass fel egy kockát';

  @override
  String get shopClearTitle => '3 átlátszó csali';

  @override
  String get shopClearSub => 'Távolítsa el a rossz kockát';

  @override
  String get shopNoAdsTitle => 'Távolítsa el a hirdetéseket';

  @override
  String get shopNoAdsSub => 'Játssz szünetek nélkül';

  @override
  String get shopHeartsTitle => 'Korlátlan szívek';

  @override
  String get shopHeartsSub => '7 napos újrapróbálkozás';

  @override
  String shopPriceCoins(int coins) {
    return '$coins érmék';
  }

  @override
  String get rewardDailyTitle => 'Napi jutalom';

  @override
  String get rewardDailyIntro =>
      'Gyere vissza minden nap egy nagyobb jutalomért.';

  @override
  String rewardDayTitle(int day) {
    return 'Napi $day jutalom';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Igényelje a $amount-et';
  }

  @override
  String get rewardComeBack => 'Gyere vissza holnap';

  @override
  String rewardDay(int day) {
    return '$day nap';
  }

  @override
  String rewardDayClaimed(int day) {
    return '$day nap, azt állította';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Nap $day, ma $amount érmék';
  }

  @override
  String rewardDayLocked(int day) {
    return '$day nap, zárva';
  }

  @override
  String get gameLeaveTitle => 'Elhagyja a szintet?';

  @override
  String get gameLeaveBody => 'Az ezen a szinten elért haladás elveszik.';

  @override
  String get gameLeaveConfirm => 'Hagyja';

  @override
  String get gameRestartTitle => 'Újraindítás szintje?';

  @override
  String get gameRestartBody =>
      'El fogsz veszíteni egy szívet. (Gúny: nem költik el a szívet.)';

  @override
  String get gameRestartConfirm => 'Indítsa újra';

  @override
  String get gameRestartTooltip => 'Újraindítás szintje';

  @override
  String get gameMovesCaption => 'MOZGÁSOK';

  @override
  String gameMovesLeft(int count) {
    return 'A $count balra mozog';
  }

  @override
  String get gameUnlimitedMoves => 'Korlátlan mozgás';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count a $max szívekből maradt';
  }

  @override
  String get gameUnlimitedHearts => 'Korlátlan szívek';

  @override
  String gameUnlocksAtLevel(int level) {
    return '$level szinten oldja fel';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster használt';
  }

  @override
  String get gameHintTakeBack => 'Vedd vissza ezt a kockát';

  @override
  String get gameTutorialPlace =>
      'Koppintson egy kockára, majd egy üres cellára az elhelyezéséhez.';

  @override
  String get gameTutorialBoosters =>
      'Elakadt? A boosterek segítenek kijutni a sarokból.';

  @override
  String get boosterHint => 'Tipp';

  @override
  String get boosterUndo => 'Visszavonás';

  @override
  String get boosterClearDecoys => 'Tiszta csalétek';

  @override
  String get boosterReveal => 'Felfedni';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Szint kész!';

  @override
  String get dialogLoseTitle => 'Elfogyott a mozgás';

  @override
  String get dialogNoHeartsTitle => 'Szívből';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Nem maradt $booster';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Már nem maradt $booster.';
  }

  @override
  String get winMoves => 'MOZGÁSOK';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Következő szint';

  @override
  String winNextLevelSemantics(int level) {
    return 'Következő szint, $level szint';
  }

  @override
  String get winDoubleCoins => 'x2 érmék · Ad';

  @override
  String get winDoubleCoinsSemantics =>
      'Dupla érmék jutalommal járó hirdetéssel';

  @override
  String get winReplay => 'Újrajátszás';

  @override
  String get loseRetry => 'Próbáld újra · 1 szív';

  @override
  String get loseExtraMoves => '+3 mozog · Nézze meg a hirdetést';

  @override
  String get loseExtraMovesSemantics =>
      'Három extra lépést kaphat egy jutalommal járó hirdetéssel';

  @override
  String get buttonWatchAdPlusOne => 'Nézze meg a hirdetést · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Vásároljon · $coins érméket';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Következő szív a $time-ben';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Utántöltés · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Következő szív a 12-ben: 00';

  @override
  String get rejectLocked => 'Az a kocka le van zárva';

  @override
  String get rejectNoDice => 'Nem maradt ilyen értékű kocka';

  @override
  String get rejectNoMoves => 'Nincs hátra mozgás';

  @override
  String get rejectNothingToUndo => 'Nincs mit visszavonni';

  @override
  String get rejectNoDecoys => 'Nincs csali, amit törölni kell';

  @override
  String get rejectAllCluesVisible => 'Minden nyom látható';

  @override
  String get rejectNoHint => 'Nincs tipp';

  @override
  String get rejectHintDie => 'A hint kocka ott marad, ahol van';

  @override
  String get toastAdNotConnected =>
      'A hirdetési folyamat még nincs csatlakoztatva';

  @override
  String get toastShopNotConnected => 'Az üzlet még nem kapcsolódik';

  @override
  String get toastStoreNotConnected => 'Az üzlet még nincs csatlakoztatva';

  @override
  String get toastPurchaseNotConnected =>
      'A vásárlási folyamat még nincs összekapcsolva';

  @override
  String get toastRatingNotConnected =>
      'Az üzlet értékelése még nincs összekapcsolva';

  @override
  String get toastMockReset => 'Hamis folyamat visszaállítása';

  @override
  String dieNormal(int value) {
    return 'Die $value';
  }

  @override
  String dieLocked(int value) {
    return 'Die $value, zárva';
  }

  @override
  String dieDecoy(int value) {
    return '$value csali';
  }

  @override
  String dieUsedUp(int value) {
    return 'Die $value, elhasználódott';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Die $value, $count balra';
  }

  @override
  String trayDieReusable(int value) {
    return 'Die $value, újrafelhasználható';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return '$row sor, $column oszlop, üres';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return '$row sor, $column oszlop, $value matrica';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return '$row sor, $column oszlop, $value matrica, zárva';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return '$row sor, cél $target, jelenlegi $current, nem egyezik';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return '$row sor, cél $target, jelenlegi $current, egyező';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return '$row sor, cél $target, jelenlegi $current, cél felett';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return '$row sor, cél $target, jelenlegi $current, cél alatt';
  }

  @override
  String clueRowHidden(int row) {
    return '$row sor, rejtett nyom';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return '$column oszlop, cél $target, jelenlegi $current, nem egyezik';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Oszlop $column, cél $target, jelenlegi $current, illeszkedik';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return '$column oszlop, cél $target, jelenlegi $current, cél felett';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return '$column oszlop, cél $target, jelenlegi $current, cél alatt';
  }

  @override
  String clueColumnHidden(int column) {
    return '$column oszlop, rejtett nyom';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value a $max csillagokból';
  }

  @override
  String coinsSemantics(int value) {
    return '$value érmék';
  }

  @override
  String get addCoins => 'Adjon hozzá érméket';

  @override
  String get closeDialog => 'Párbeszéd bezárása';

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
