// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Catalan Valencian (`ca`).
class AppLocalizationsCa extends AppLocalizations {
  AppLocalizationsCa([String locale = 'ca']) : super(locale);

  @override
  String get appTitle => 'DiceDoku';

  @override
  String get commonCancel => 'Cancel·la';

  @override
  String get commonClose => 'Tancar';

  @override
  String get commonYes => 'Sí';

  @override
  String get commonReset => 'Restableix';

  @override
  String get commonRetry => 'Torna-ho a provar';

  @override
  String get commonBack => 'Enrere';

  @override
  String get commonHome => 'Casa';

  @override
  String get commonNext => 'A continuació';

  @override
  String get commonGotIt => 'Ho entenc';

  @override
  String get commonLoading => 'Carregant';

  @override
  String get commonWatchAd => 'Mira l\'anunci';

  @override
  String get commonAdPlaying =>
      'L\'anunci no està connectat en aquesta compilació';

  @override
  String get commonNotNow => 'Ara no';

  @override
  String commonLevelTitle(int level) {
    return 'Nivell $level';
  }

  @override
  String get homePlay => 'JUGAR';

  @override
  String get homeReward => 'Recompensa';

  @override
  String get homeShop => 'Botiga';

  @override
  String get homeNoAds => 'Sense anuncis';

  @override
  String get homeSettings => 'Configuració';

  @override
  String homeNextHeartIn(String time) {
    return 'El següent cor a $time';
  }

  @override
  String get homeExitHint => 'Premeu enrere de nou per sortir';

  @override
  String get settingsTitle => 'Configuració';

  @override
  String get settingsMusic => 'Música';

  @override
  String get settingsSfx => 'Efectes de so';

  @override
  String get settingsHaptics => 'Hàptics';

  @override
  String get settingsHapticsSub => 'Vibrar amb tocs i llumins';

  @override
  String get settingsReduceMotion => 'Reduir el moviment';

  @override
  String get settingsReduceMotionSub =>
      'Omet les animacions d\'entrada a la pàgina';

  @override
  String get settingsRestore => 'Restaurar les compres';

  @override
  String get settingsPrivacy => 'Política de privadesa';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Privadesa';

  @override
  String get settingsPrivacyBody =>
      'Text de política simulat. La pàgina de política real s\'afegeix en un pas posterior.';

  @override
  String get settingsTerms => 'Condicions del servei';

  @override
  String get settingsTermsTitle => 'Termes';

  @override
  String get settingsTermsBody =>
      'Text de termes simulats. La pàgina de termes reals s\'afegeix en un pas posterior.';

  @override
  String get settingsRate => 'Valora el joc';

  @override
  String get settingsResetProgress => 'Restableix el progrés';

  @override
  String get settingsResetTitle => 'Restablir el progrés?';

  @override
  String get settingsResetBody =>
      'Restabliment simulat. Totes les monedes, cors i estrelles simulats tornen als valors inicials.';

  @override
  String get settingsLanguage => 'Llengua';

  @override
  String get settingsLanguageTitle => 'Trieu el vostre idioma';

  @override
  String get settingsLanguageSystem => 'Idioma del dispositiu';

  @override
  String get settingsLanguageChanged => 'El llenguatge ha canviat';

  @override
  String get hintFreeUsedTitle => 'S\'utilitza una pista gratuïta';

  @override
  String get hintFreeUsedBody =>
      'Mireu un anunci breu per obtenir una pista més sobre aquest nivell.';

  @override
  String get hintUnlocked => 'S\'ha posat una pista';

  @override
  String get boosterFreeUse => 'Ús gratuït';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (simulat)';

  @override
  String get creditsTitle => 'Crèdits';

  @override
  String get creditsErrorTitle => 'No s\'han pogut carregar els crèdits';

  @override
  String get creditsErrorBody =>
      'Falta el fitxer de crèdits o no es pot llegir.';

  @override
  String get shopTitle => 'Botiga';

  @override
  String get shopTabCoins => 'Monedes';

  @override
  String get shopTabBoosters => 'Potenciadors';

  @override
  String get shopTabSpecial => 'Especial';

  @override
  String get shopRestore => 'Restaurar les compres';

  @override
  String get shopBadgeBest => 'MILLOR VALOR';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => 'Monedes 500';

  @override
  String get shopCoins500Sub => 'Una bossa petita';

  @override
  String get shopCoins1500Title => 'Monedes 1,500';

  @override
  String get shopCoins1500Sub => 'A més de bonificació 200';

  @override
  String get shopCoins4000Title => 'Monedes 4, 000';

  @override
  String get shopCoins4000Sub => 'A més de bonificació 800';

  @override
  String get shopHintsTitle => 'Consells de 5';

  @override
  String get shopHintsSub => 'Revelar un dau';

  @override
  String get shopClearTitle => '3 señus clars';

  @override
  String get shopClearSub => 'Traieu els daus incorrectes';

  @override
  String get shopNoAdsTitle => 'Elimina els anuncis';

  @override
  String get shopNoAdsSub => 'Juga sense descansos';

  @override
  String get shopHeartsTitle => 'Cors il·limitats';

  @override
  String get shopHeartsSub => '7 dies de reintents';

  @override
  String shopPriceCoins(int coins) {
    return 'Monedes $coins';
  }

  @override
  String get rewardDailyTitle => 'Recompensa diària';

  @override
  String get rewardDailyIntro =>
      'Torna cada dia per obtenir una recompensa més gran.';

  @override
  String rewardDayTitle(int day) {
    return 'Recompensa del dia $day';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Reclama $amount';
  }

  @override
  String get rewardComeBack => 'Torna demà';

  @override
  String rewardDay(int day) {
    return 'Dia $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Dia $day, reclamat';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Dia $day, avui, monedes $amount';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Dia $day, tancat';
  }

  @override
  String get gameLeaveTitle => 'Deixar el nivell?';

  @override
  String get gameLeaveBody => 'El vostre progrés en aquest nivell es perdrà.';

  @override
  String get gameLeaveConfirm => 'marxar';

  @override
  String get gameRestartTitle => 'Nivell de reinici?';

  @override
  String get gameRestartBody => 'Perdràs un cor. (Bufa: no es gasta cap cor.)';

  @override
  String get gameRestartConfirm => 'Reinicieu';

  @override
  String get gameRestartTooltip => 'Nivell de reinici';

  @override
  String get gameMovesCaption => 'MOVIMENTS';

  @override
  String gameMovesLeft(int count) {
    return '$count es mou cap a l\'esquerra';
  }

  @override
  String get gameUnlimitedMoves => 'Moviments il·limitats';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count de $max cors queden';
  }

  @override
  String get gameUnlimitedHearts => 'Cors il·limitats';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Es desbloqueja al nivell $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster utilitzat';
  }

  @override
  String get gameHintTakeBack => 'Torna aquest dau';

  @override
  String get gameTutorialPlace =>
      'Toqueu un dau i, a continuació, una cel·la buida per col·locar-lo.';

  @override
  String get gameTutorialBoosters =>
      'Enganxat? Els impulsors us ajuden a sortir d\'un racó.';

  @override
  String get boosterHint => 'Pista';

  @override
  String get boosterUndo => 'Desfer';

  @override
  String get boosterClearDecoys => 'Esborrats clars';

  @override
  String get boosterReveal => 'Revelar';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Nivell complet!';

  @override
  String get dialogLoseTitle => 'Fora de moviments';

  @override
  String get dialogNoHeartsTitle => 'Fora dels cors';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'No queda $booster';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'No us queda cap $booster.';
  }

  @override
  String get winMoves => 'MOVIMENTS';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Següent nivell';

  @override
  String winNextLevelSemantics(int level) {
    return 'Següent nivell, nivell $level';
  }

  @override
  String get winDoubleCoins => 'monedes x2 · Ad';

  @override
  String get winDoubleCoinsSemantics =>
      'Monedes dobles amb un anunci recompensat';

  @override
  String get winReplay => 'Repetició';

  @override
  String get loseRetry => 'Torna-ho a provar · 1 cor';

  @override
  String get loseExtraMoves => '+3 moviments · Mira l\'anunci';

  @override
  String get loseExtraMovesSemantics =>
      'Aconsegueix tres moviments addicionals amb un anunci recompensat';

  @override
  String get buttonWatchAdPlusOne => 'Mira l\'anunci · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Compra · monedes $coins';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'El següent cor a $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Omplir · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'El següent cor a 12:00';

  @override
  String get rejectLocked => 'Aquest dau està tancat';

  @override
  String get rejectNoDice => 'No queda cap dau d\'aquest valor';

  @override
  String get rejectNoMoves => 'No queden moviments';

  @override
  String get rejectNothingToUndo => 'Res a desfer';

  @override
  String get rejectNoDecoys => 'No hi ha cap truc per netejar';

  @override
  String get rejectAllCluesVisible => 'Totes les pistes són visibles';

  @override
  String get rejectNoHint => 'No hi ha cap pista disponible';

  @override
  String get rejectHintDie => 'Una pista de dau es queda on és';

  @override
  String get toastAdNotConnected =>
      'El flux d\'anuncis encara no està connectat';

  @override
  String get toastShopNotConnected => 'La botiga encara no està connectada';

  @override
  String get toastStoreNotConnected => 'La botiga encara no està connectada';

  @override
  String get toastPurchaseNotConnected =>
      'El flux de compres encara no està connectat';

  @override
  String get toastRatingNotConnected =>
      'La puntuació de la botiga encara no està connectada';

  @override
  String get toastMockReset => 'Restabliment del progrés simulat';

  @override
  String dieNormal(int value) {
    return 'Die $value';
  }

  @override
  String dieLocked(int value) {
    return 'Die $value, bloquejat';
  }

  @override
  String dieDecoy(int value) {
    return 'Dau d\'enganxament $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Die $value, esgotat';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Die $value, $count esquerre';
  }

  @override
  String trayDieReusable(int value) {
    return 'Troquel $value, reutilitzable';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Fila $row, columna $column, buida';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Fila $row, columna $column, matriu $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Fila $row, columna $column, matriu $value, bloquejat';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Fila $row, objectiu $target, actual $current, no coincideix';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Fila $row, objectiu $target, $current actual, coincident';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Fila $row, objectiu $target, $current actual, per sobre de l\'objectiu';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Fila $row, objectiu $target, actual $current, sota l\'objectiu';
  }

  @override
  String clueRowHidden(int row) {
    return 'Fila $row, pista oculta';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Columna $column, objectiu $target, $current actual, no coincideix';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Columna $column, objectiu $target, $current actual, coincident';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Columna $column, objectiu $target, $current actual, per sobre de l\'objectiu';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Columna $column, objectiu $target, actual $current, sota objectiu';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Columna $column, pista oculta';
  }

  @override
  String starsSemantics(int value, int max) {
    return 'estrelles $value de $max';
  }

  @override
  String coinsSemantics(int value) {
    return 'Monedes $value';
  }

  @override
  String get addCoins => 'Afegeix monedes';

  @override
  String get closeDialog => 'Tanca el diàleg';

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
