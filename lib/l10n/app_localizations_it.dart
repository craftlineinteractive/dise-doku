// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'DiceDoku';

  @override
  String get commonCancel => 'Annulla';

  @override
  String get commonClose => 'Chiudi';

  @override
  String get commonYes => 'Sì';

  @override
  String get commonReset => 'Ripristina';

  @override
  String get commonRetry => 'Riprova';

  @override
  String get commonBack => 'Indietro';

  @override
  String get commonHome => 'Casa';

  @override
  String get commonNext => 'Avanti';

  @override
  String get commonGotIt => 'Capito';

  @override
  String get commonLoading => 'Caricamento in corso';

  @override
  String get commonWatchAd => 'Guarda l\'annuncio';

  @override
  String get commonAdPlaying => 'L\'annuncio non è collegato in questa build';

  @override
  String get commonNotNow => 'Non ora';

  @override
  String commonLevelTitle(int level) {
    return 'Livello $level';
  }

  @override
  String get homePlay => 'GIOCA';

  @override
  String get homeReward => 'Ricompensa';

  @override
  String get homeShop => 'Negozio';

  @override
  String get homeNoAds => 'Nessuna pubblicità';

  @override
  String get homeSettings => 'Impostazioni';

  @override
  String homeNextHeartIn(String time) {
    return 'Il prossimo cuore in $time';
  }

  @override
  String get homeExitHint => 'Premi nuovamente indietro per uscire';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsMusic => 'Musica';

  @override
  String get settingsSfx => 'Effetti sonori';

  @override
  String get settingsHaptics => 'Aptica';

  @override
  String get settingsHapticsSub => 'Vibra su rubinetti e fiammiferi';

  @override
  String get settingsReduceMotion => 'Ridurre il movimento';

  @override
  String get settingsReduceMotionSub =>
      'Salta le animazioni di ingresso della pagina';

  @override
  String get settingsRestore => 'Ripristina gli acquisti';

  @override
  String get settingsPrivacy => 'Informativa sulla privacy';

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
      'Testo politico finto. La pagina della politica reale viene aggiunta in un passaggio successivo.';

  @override
  String get settingsTerms => 'Termini di servizio';

  @override
  String get settingsTermsTitle => 'Termini';

  @override
  String get settingsTermsBody =>
      'Testo dei termini fittizi. La pagina dei termini reali viene aggiunta in un passaggio successivo.';

  @override
  String get settingsRate => 'Valuta il gioco';

  @override
  String get settingsResetProgress => 'Reimposta i progressi';

  @override
  String get settingsResetTitle => 'Reimpostare i progressi?';

  @override
  String get settingsResetBody =>
      'Ripristino simulato. Tutte le monete, i cuori e le stelle finte ritornano ai valori iniziali.';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsLanguageTitle => 'Scegli la tua lingua';

  @override
  String get settingsLanguageSystem => 'Lingua del dispositivo';

  @override
  String get settingsLanguageChanged => 'La lingua è cambiata';

  @override
  String get hintFreeUsedTitle => 'Suggerimento gratuito utilizzato';

  @override
  String get hintFreeUsedBody =>
      'Guarda un breve annuncio per avere un ulteriore suggerimento su questo livello.';

  @override
  String get hintUnlocked => 'Suggerimento inserito';

  @override
  String get boosterFreeUse => 'Utilizzo gratuito';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (finto)';

  @override
  String get creditsTitle => 'Crediti';

  @override
  String get creditsErrorTitle => 'Impossibile caricare i crediti';

  @override
  String get creditsErrorBody =>
      'Il file dei crediti è mancante o illeggibile.';

  @override
  String get shopTitle => 'Negozio';

  @override
  String get shopTabCoins => 'Monete';

  @override
  String get shopTabBoosters => 'Booster';

  @override
  String get shopTabSpecial => 'Speciale';

  @override
  String get shopRestore => 'Ripristina gli acquisti';

  @override
  String get shopBadgeBest => 'MIGLIOR VALORE';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => 'Monete 500';

  @override
  String get shopCoins500Sub => 'Una piccola custodia';

  @override
  String get shopCoins1500Title => 'Monete 1,500';

  @override
  String get shopCoins1500Sub => 'In più bonus 200';

  @override
  String get shopCoins4000Title => 'Monete 4,000';

  @override
  String get shopCoins4000Sub => 'Inoltre bonus 800';

  @override
  String get shopHintsTitle => 'Suggerimenti 5';

  @override
  String get shopHintsSub => 'Rivela un dado';

  @override
  String get shopClearTitle => 'Esche trasparenti 3';

  @override
  String get shopClearSub => 'Rimuovi i dadi sbagliati';

  @override
  String get shopNoAdsTitle => 'Rimuovi gli annunci';

  @override
  String get shopNoAdsSub => 'Gioca senza pause';

  @override
  String get shopHeartsTitle => 'Cuori illimitati';

  @override
  String get shopHeartsSub => '7 giorni di tentativi';

  @override
  String shopPriceCoins(int coins) {
    return 'Monete $coins';
  }

  @override
  String get rewardDailyTitle => 'Ricompensa giornaliera';

  @override
  String get rewardDailyIntro =>
      'Torna ogni giorno per una ricompensa più grande.';

  @override
  String rewardDayTitle(int day) {
    return 'Ricompensa del giorno $day';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Rivendica $amount';
  }

  @override
  String get rewardComeBack => 'Torna domani';

  @override
  String rewardDay(int day) {
    return 'Giorno $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Giorno $day, dichiarato';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Giorno $day, oggi, monete $amount';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Giorno $day, bloccato';
  }

  @override
  String get gameLeaveTitle => 'Lasciare il livello?';

  @override
  String get gameLeaveBody =>
      'I tuoi progressi in questo livello andranno persi.';

  @override
  String get gameLeaveConfirm => 'Lascia';

  @override
  String get gameRestartTitle => 'Livello di riavvio?';

  @override
  String get gameRestartBody =>
      'Perderai un cuore. (Finzione: nessun cuore è speso.)';

  @override
  String get gameRestartConfirm => 'Ricominciare';

  @override
  String get gameRestartTooltip => 'Livello di riavvio';

  @override
  String get gameMovesCaption => 'MUOVE';

  @override
  String gameMovesLeft(int count) {
    return '$count si sposta a sinistra';
  }

  @override
  String get gameUnlimitedMoves => 'Movimenti illimitati';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count di $max cuori rimasti';
  }

  @override
  String get gameUnlimitedHearts => 'Cuori illimitati';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Si sblocca al livello $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster usato';
  }

  @override
  String get gameHintTakeBack => 'Riprenditi questo dado';

  @override
  String get gameTutorialPlace =>
      'Tocca un dado, quindi una cella vuota per posizionarlo.';

  @override
  String get gameTutorialBoosters =>
      'Incollato? I booster ti aiutano a uscire dall\'angolo.';

  @override
  String get boosterHint => 'Suggerimento';

  @override
  String get boosterUndo => 'Annulla';

  @override
  String get boosterClearDecoys => 'Esche trasparenti';

  @override
  String get boosterReveal => 'Rivela';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Livello completato!';

  @override
  String get dialogLoseTitle => 'Senza mosse';

  @override
  String get dialogNoHeartsTitle => 'Senza cuore';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Nessun $booster rimasto';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Non hai più $booster.';
  }

  @override
  String get winMoves => 'MUOVE';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Livello successivo';

  @override
  String winNextLevelSemantics(int level) {
    return 'Livello successivo, livello $level';
  }

  @override
  String get winDoubleCoins => 'Monete x2 · Ad';

  @override
  String get winDoubleCoinsSemantics =>
      'Monete doppie con un annuncio premiato';

  @override
  String get winReplay => 'Riproduci';

  @override
  String get loseRetry => 'Riprova · 1 cuore';

  @override
  String get loseExtraMoves => '+3 mosse · Guarda l\'annuncio';

  @override
  String get loseExtraMovesSemantics =>
      'Ottieni tre mosse extra con un annuncio con premio';

  @override
  String get buttonWatchAdPlusOne => 'Guarda l\'annuncio · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Acquista · Monete $coins';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Il prossimo cuore in $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Ricarica · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Il prossimo cuore in 12:00';

  @override
  String get rejectLocked => 'Quel dado è chiuso a chiave';

  @override
  String get rejectNoDice => 'Non sono rimasti dadi di quel valore';

  @override
  String get rejectNoMoves => 'Nessuna mossa rimasta';

  @override
  String get rejectNothingToUndo => 'Niente da annullare';

  @override
  String get rejectNoDecoys => 'Nessuna esca da eliminare';

  @override
  String get rejectAllCluesVisible => 'Tutti gli indizi sono visibili';

  @override
  String get rejectNoHint => 'Nessun suggerimento disponibile';

  @override
  String get rejectHintDie => 'Un dado suggerimento rimane dov\'è';

  @override
  String get toastAdNotConnected => 'Flusso di annunci non ancora connesso';

  @override
  String get toastShopNotConnected => 'Negozio non ancora connesso';

  @override
  String get toastStoreNotConnected => 'Negozio non ancora connesso';

  @override
  String get toastPurchaseNotConnected =>
      'Flusso di acquisto non ancora connesso';

  @override
  String get toastRatingNotConnected =>
      'La valutazione del negozio non è ancora connessa';

  @override
  String get toastMockReset => 'Ripristino simulato dei progressi';

  @override
  String dieNormal(int value) {
    return 'Muore $value';
  }

  @override
  String dieLocked(int value) {
    return 'Die $value, bloccato';
  }

  @override
  String dieDecoy(int value) {
    return 'Stampo esca $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Die $value, esaurito';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Matrice $value, $count sinistra';
  }

  @override
  String trayDieReusable(int value) {
    return 'Stampo $value, riutilizzabile';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Riga $row, colonna $column, vuota';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Riga $row, colonna $column, matrice $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Riga $row, colonna $column, matrice $value, bloccata';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Riga $row, destinazione $target, corrente $current, non corrispondente';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Riga $row, destinazione $target, corrente $current, abbinato';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Riga $row, target $target, corrente $current, oltre il target';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Riga $row, target $target, corrente $current, sotto target';
  }

  @override
  String clueRowHidden(int row) {
    return 'Riga $row, indizio nascosto';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Colonna $column, destinazione $target, corrente $current, non corrispondente';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Colonna $column, destinazione $target, corrente $current, abbinato';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Colonna $column, destinazione $target, corrente $current, oltre destinazione';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Colonna $column, target $target, corrente $current, sotto target';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Colonna $column, indizio nascosto';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value delle stelle $max';
  }

  @override
  String coinsSemantics(int value) {
    return 'Monete $value';
  }

  @override
  String get addCoins => 'Aggiungi monete';

  @override
  String get closeDialog => 'Chiudi la finestra di dialogo';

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
