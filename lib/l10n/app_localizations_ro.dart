// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get appTitle => 'DiceDoku';

  @override
  String get commonCancel => 'Anulează';

  @override
  String get commonClose => 'Închide';

  @override
  String get commonYes => 'Da';

  @override
  String get commonReset => 'Resetați';

  @override
  String get commonRetry => 'Reîncercați';

  @override
  String get commonBack => 'Înapoi';

  @override
  String get commonHome => 'Acasă';

  @override
  String get commonNext => 'În continuare';

  @override
  String get commonGotIt => 'Am înțeles';

  @override
  String get commonLoading => 'Încărcare';

  @override
  String get commonWatchAd => 'Urmăriți anunțul';

  @override
  String get commonAdPlaying => 'Anunțul nu este conectat în această versiune';

  @override
  String get commonNotNow => 'Nu acum';

  @override
  String commonLevelTitle(int level) {
    return 'Nivelul $level';
  }

  @override
  String get homePlay => 'JOACĂ';

  @override
  String get homeReward => 'Recompensa';

  @override
  String get homeShop => 'Magazin';

  @override
  String get homeNoAds => 'Fără reclame';

  @override
  String get homeSettings => 'Setări';

  @override
  String homeNextHeartIn(String time) {
    return 'Următoarea inimă în $time';
  }

  @override
  String get homeExitHint => 'Apăsați înapoi din nou pentru a ieși';

  @override
  String get settingsTitle => 'Setări';

  @override
  String get settingsMusic => 'Muzica';

  @override
  String get settingsSfx => 'Efecte sonore';

  @override
  String get settingsHaptics => 'Haptică';

  @override
  String get settingsHapticsSub => 'Vibrați la robinete și chibrituri';

  @override
  String get settingsReduceMotion => 'Reduceți mișcarea';

  @override
  String get settingsReduceMotionSub => 'Sariți animații de intrare în pagină';

  @override
  String get settingsRestore => 'Restabiliți achizițiile';

  @override
  String get settingsPrivacy => 'Politica de confidențialitate';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Confidențialitate';

  @override
  String get settingsPrivacyBody =>
      'Text de politică simulat. Pagina de politică reală este adăugată într-un pas ulterior.';

  @override
  String get settingsTerms => 'Termeni și condiții';

  @override
  String get settingsTermsTitle => 'Termeni';

  @override
  String get settingsTermsBody =>
      'Text cu termeni simulați. Pagina cu termeni reali este adăugată într-un pas ulterior.';

  @override
  String get settingsRate => 'Evaluează jocul';

  @override
  String get settingsResetProgress => 'Resetați progresul';

  @override
  String get settingsResetTitle => 'Resetarea progresului?';

  @override
  String get settingsResetBody =>
      'Resetare simulată. Toate monedele simulate, inimile și stelele revin la valorile inițiale.';

  @override
  String get settingsLanguage => 'Limba';

  @override
  String get settingsLanguageTitle => 'Alegeți limba dvs';

  @override
  String get settingsLanguageSystem => 'Limba dispozitivului';

  @override
  String get settingsLanguageChanged => 'Limba sa schimbat';

  @override
  String get hintFreeUsedTitle => 'Sugestie gratuită folosită';

  @override
  String get hintFreeUsedBody =>
      'Urmăriți un scurt anunț pentru a obține încă un indiciu la acest nivel.';

  @override
  String get hintUnlocked => 'Sugestie plasată';

  @override
  String get boosterFreeUse => 'Utilizare gratuită';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (simulat)';

  @override
  String get creditsTitle => 'Credite';

  @override
  String get creditsErrorTitle => 'Nu s-au putut încărca creditele';

  @override
  String get creditsErrorBody =>
      'Fișierul creditelor lipsește sau nu poate fi citit.';

  @override
  String get shopTitle => 'Magazin';

  @override
  String get shopTabCoins => 'Monede';

  @override
  String get shopTabBoosters => 'Boosters';

  @override
  String get shopTabSpecial => 'Special';

  @override
  String get shopRestore => 'Restabiliți achizițiile';

  @override
  String get shopBadgeBest => 'CEL MAI BUN VALOARE';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => 'Monede 500';

  @override
  String get shopCoins500Sub => 'O pungă mică';

  @override
  String get shopCoins1500Title => 'Monede 1,500';

  @override
  String get shopCoins1500Sub => 'Plus 200 bonus';

  @override
  String get shopCoins4000Title => 'Monede 4,000';

  @override
  String get shopCoins4000Sub => 'Plus 800 bonus';

  @override
  String get shopHintsTitle => 'Sugestii 5';

  @override
  String get shopHintsSub => 'Dezvăluie un zar';

  @override
  String get shopClearTitle => '3 momeli clare';

  @override
  String get shopClearSub => 'Scoateți zarurile greșite';

  @override
  String get shopNoAdsTitle => 'Eliminați reclamele';

  @override
  String get shopNoAdsSub => 'Joacă fără pauze';

  @override
  String get shopHeartsTitle => 'Inimi nelimitate';

  @override
  String get shopHeartsSub => '7 zile de reîncercări';

  @override
  String shopPriceCoins(int coins) {
    return 'Monede $coins';
  }

  @override
  String get rewardDailyTitle => 'Recompensa zilnică';

  @override
  String get rewardDailyIntro =>
      'Întoarce-te în fiecare zi pentru o recompensă mai mare.';

  @override
  String rewardDayTitle(int day) {
    return 'Ziua $day recompensă';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Revendicați $amount';
  }

  @override
  String get rewardComeBack => 'Întoarce-te mâine';

  @override
  String rewardDay(int day) {
    return 'Ziua $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Ziua $day, revendicată';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Ziua $day, astăzi, monede $amount';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Ziua $day, blocată';
  }

  @override
  String get gameLeaveTitle => 'Lasă nivelul?';

  @override
  String get gameLeaveBody => 'Progresul tău la acest nivel va fi pierdut.';

  @override
  String get gameLeaveConfirm => 'Pleacă';

  @override
  String get gameRestartTitle => 'Nivel de repornire?';

  @override
  String get gameRestartBody =>
      'Îți vei pierde o inimă. (Mock: nicio inimă nu este cheltuită.)';

  @override
  String get gameRestartConfirm => 'Reporniți';

  @override
  String get gameRestartTooltip => 'Nivel de repornire';

  @override
  String get gameMovesCaption => 'MISCĂRI';

  @override
  String gameMovesLeft(int count) {
    return '$count se deplasează spre stânga';
  }

  @override
  String get gameUnlimitedMoves => 'Mișcări nelimitate';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count din $max inimi rămase';
  }

  @override
  String get gameUnlimitedHearts => 'Inimi nelimitate';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Se deblochează la nivelul $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster folosit';
  }

  @override
  String get gameHintTakeBack => 'Luați această matriță înapoi';

  @override
  String get gameTutorialPlace =>
      'Atingeți o matriță, apoi o celulă goală pentru a o plasa.';

  @override
  String get gameTutorialBoosters =>
      'Blocat? Booster-urile te ajută să ieși dintr-un colț.';

  @override
  String get boosterHint => 'Sugestie';

  @override
  String get boosterUndo => 'Anulați';

  @override
  String get boosterClearDecoys => 'Momeli clare';

  @override
  String get boosterReveal => 'Dezvăluie';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Nivel complet!';

  @override
  String get dialogLoseTitle => 'Din mișcări';

  @override
  String get dialogNoHeartsTitle => 'Din inimi';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Nu a mai rămas $booster';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Nu mai aveți $booster.';
  }

  @override
  String get winMoves => 'MISCĂRI';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Următorul nivel';

  @override
  String winNextLevelSemantics(int level) {
    return 'Următorul nivel, nivelul $level';
  }

  @override
  String get winDoubleCoins => 'monede x2 · Ad';

  @override
  String get winDoubleCoinsSemantics => 'Monede duble cu un anunț recompensat';

  @override
  String get winReplay => 'Reluare';

  @override
  String get loseRetry => 'Reîncercați · 1 inimă';

  @override
  String get loseExtraMoves => '+3 mișcări · Vizionați anunțul';

  @override
  String get loseExtraMovesSemantics =>
      'Obțineți trei mișcări suplimentare cu un anunț cu recompensă';

  @override
  String get buttonWatchAdPlusOne => 'Urmăriți anunțul · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Cumpărați · monede $coins';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Următoarea inimă în $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Umplere · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Următoarea inimă în 12:00';

  @override
  String get rejectLocked => 'Moarul este blocat';

  @override
  String get rejectNoDice => 'Nu a mai rămas niciun zar cu acea valoare';

  @override
  String get rejectNoMoves => 'Nicio mișcare rămasă';

  @override
  String get rejectNothingToUndo => 'Nimic de anulat';

  @override
  String get rejectNoDecoys => 'Fără momeli de curățat';

  @override
  String get rejectAllCluesVisible => 'Toate indiciile sunt vizibile';

  @override
  String get rejectNoHint => 'Nu există indicii disponibile';

  @override
  String get rejectHintDie => 'Un indiciu moarul rămâne acolo unde este';

  @override
  String get toastAdNotConnected => 'Fluxul de anunțuri nu este încă conectat';

  @override
  String get toastShopNotConnected => 'Magazinul nu este conectat încă';

  @override
  String get toastStoreNotConnected => 'Magazinul nu este încă conectat';

  @override
  String get toastPurchaseNotConnected =>
      'Fluxul de achiziții nu este încă conectat';

  @override
  String get toastRatingNotConnected =>
      'Evaluarea magazinului nu este conectată încă';

  @override
  String get toastMockReset => 'Resetare simulare a progresului';

  @override
  String dieNormal(int value) {
    return 'Die $value';
  }

  @override
  String dieLocked(int value) {
    return 'Die $value, blocat';
  }

  @override
  String dieDecoy(int value) {
    return 'Mola de momeală $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Die $value, epuizat';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Die $value, $count stânga';
  }

  @override
  String trayDieReusable(int value) {
    return 'Die $value, reutilizabil';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Rândul $row, coloana $column, goală';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Rând $row, coloană $column, matriță $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Rând $row, coloană $column, matriță $value, blocată';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Rând $row, țintă $target, actual $current, nepotrivit';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Rândul $row, țintă $target, actual $current, potrivit';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Rând $row, țintă $target, actual $current, peste țintă';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Rândul $row, țintă $target, actual $current, sub țintă';
  }

  @override
  String clueRowHidden(int row) {
    return 'Rândul $row, indiciu ascuns';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Coloana $column, țintă $target, $current actuală, nu se potrivește';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Coloana $column, țintă $target, actuală $current, potrivită';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Coloana $column, țintă $target, actual $current, peste țintă';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Coloana $column, țintă $target, actual $current, sub țintă';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Coloana $column, indiciu ascuns';
  }

  @override
  String starsSemantics(int value, int max) {
    return 'Stele $value din $max';
  }

  @override
  String coinsSemantics(int value) {
    return 'Monede $value';
  }

  @override
  String get addCoins => 'Adăugați monede';

  @override
  String get closeDialog => 'Închide caseta de dialog';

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
