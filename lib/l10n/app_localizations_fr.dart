// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'DésDoku';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonYes => 'Oui';

  @override
  String get commonReset => 'Réinitialiser';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonHome => 'Accueil';

  @override
  String get commonNext => 'Suivant';

  @override
  String get commonGotIt => 'Je l\'ai compris';

  @override
  String get commonLoading => 'Chargement';

  @override
  String get commonWatchAd => 'Regarder l\'annonce';

  @override
  String get commonAdPlaying =>
      'L\'annonce n\'est pas connectée dans cette version';

  @override
  String get commonNotNow => 'Pas maintenant';

  @override
  String commonLevelTitle(int level) {
    return 'Niveau $level';
  }

  @override
  String get homePlay => 'JOUER';

  @override
  String get homeReward => 'Récompense';

  @override
  String get homeShop => 'Boutique';

  @override
  String get homeNoAds => 'Aucune publicité';

  @override
  String get homeSettings => 'Paramètres';

  @override
  String homeNextHeartIn(String time) {
    return 'Coeur suivant dans $time';
  }

  @override
  String get homeExitHint => 'Appuyez à nouveau pour quitter';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsMusic => 'Musique';

  @override
  String get settingsSfx => 'Effets sonores';

  @override
  String get settingsHaptics => 'Haptique';

  @override
  String get settingsHapticsSub => 'Vibrez sur les robinets et les allumettes';

  @override
  String get settingsReduceMotion => 'Réduire les mouvements';

  @override
  String get settingsReduceMotionSub => 'Animations d\'entrée de page sautée';

  @override
  String get settingsRestore => 'Restaurer les achats';

  @override
  String get settingsPrivacy => 'Politique de confidentialité';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Confidentialité';

  @override
  String get settingsPrivacyBody =>
      'Texte de politique simulé. La véritable page de politique est ajoutée ultérieurement.';

  @override
  String get settingsTerms => 'Conditions d\'utilisation';

  @override
  String get settingsTermsTitle => 'Conditions';

  @override
  String get settingsTermsBody =>
      'Texte de termes simulés. La page des conditions réelles est ajoutée ultérieurement.';

  @override
  String get settingsRate => 'Notez le jeu';

  @override
  String get settingsResetProgress => 'Réinitialiser la progression';

  @override
  String get settingsResetTitle => 'Réinitialiser la progression ?';

  @override
  String get settingsResetBody =>
      'Réinitialisation simulée. Toutes les fausses pièces, cœurs et étoiles reviennent aux valeurs de départ.';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageTitle => 'Choisissez votre langue';

  @override
  String get settingsLanguageSystem => 'Langue de l\'appareil';

  @override
  String get settingsLanguageChanged => 'Langue modifiée';

  @override
  String get hintFreeUsedTitle => 'Indice gratuit utilisé';

  @override
  String get hintFreeUsedBody =>
      'Regardez une courte publicité pour obtenir un indice supplémentaire à ce niveau.';

  @override
  String get hintUnlocked => 'Indice placé';

  @override
  String get boosterFreeUse => 'Utilisation gratuite';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (simulé)';

  @override
  String get creditsTitle => 'Crédits';

  @override
  String get creditsErrorTitle => 'Impossible de charger les crédits';

  @override
  String get creditsErrorBody =>
      'Le fichier des crédits est manquant ou illisible.';

  @override
  String get shopTitle => 'Boutique';

  @override
  String get shopTabCoins => 'Pièces de monnaie';

  @override
  String get shopTabBoosters => 'Boosters';

  @override
  String get shopTabSpecial => 'Spécial';

  @override
  String get shopRestore => 'Restaurer les achats';

  @override
  String get shopBadgeBest => 'MEILLEURE VALEUR';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => 'Pièces 500';

  @override
  String get shopCoins500Sub => 'Une petite pochette';

  @override
  String get shopCoins1500Title => 'Pièces 1,500';

  @override
  String get shopCoins1500Sub => 'Plus le bonus 200';

  @override
  String get shopCoins4000Title => 'Pièces 4,000';

  @override
  String get shopCoins4000Sub => 'Plus le bonus 800';

  @override
  String get shopHintsTitle => 'Indices 5';

  @override
  String get shopHintsSub => 'Révéler un dé';

  @override
  String get shopClearTitle => 'Leurres transparents 3';

  @override
  String get shopClearSub => 'Supprimer les mauvais dés';

  @override
  String get shopNoAdsTitle => 'Supprimer les publicités';

  @override
  String get shopNoAdsSub => 'Jouez sans pause';

  @override
  String get shopHeartsTitle => 'Coeurs illimités';

  @override
  String get shopHeartsSub => '7 jours de tentatives';

  @override
  String shopPriceCoins(int coins) {
    return 'Pièces $coins';
  }

  @override
  String get rewardDailyTitle => 'Récompense quotidienne';

  @override
  String get rewardDailyIntro =>
      'Revenez chaque jour pour une plus grande récompense.';

  @override
  String rewardDayTitle(int day) {
    return 'Récompense du jour $day';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Réclamation $amount';
  }

  @override
  String get rewardComeBack => 'Reviens demain';

  @override
  String rewardDay(int day) {
    return 'Jour $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Jour $day, revendiqué';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Jour $day, aujourd\'hui, pièces $amount';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Jour $day, verrouillé';
  }

  @override
  String get gameLeaveTitle => 'Quitter le niveau ?';

  @override
  String get gameLeaveBody => 'Votre progression dans ce niveau sera perdue.';

  @override
  String get gameLeaveConfirm => 'Partir';

  @override
  String get gameRestartTitle => 'Niveau de redémarrage ?';

  @override
  String get gameRestartBody =>
      'Vous perdrez un cœur. (Mock : aucun cœur n’est dépensé.)';

  @override
  String get gameRestartConfirm => 'Redémarrer';

  @override
  String get gameRestartTooltip => 'Niveau de redémarrage';

  @override
  String get gameMovesCaption => 'DÉPLACEMENTS';

  @override
  String gameMovesLeft(int count) {
    return '$count se déplace vers la gauche';
  }

  @override
  String get gameUnlimitedMoves => 'Déplacements illimités';

  @override
  String gameHeartsLeft(int count, int max) {
    return 'Coeurs $count des $max restants';
  }

  @override
  String get gameUnlimitedHearts => 'Coeurs illimités';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Se débloque au niveau $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster d\'occasion';
  }

  @override
  String get gameHintTakeBack => 'Reprends ce dé';

  @override
  String get gameTutorialPlace =>
      'Appuyez sur un dé, puis sur une cellule vide pour le placer.';

  @override
  String get gameTutorialBoosters =>
      'Bloqué? Les boosters vous aident à sortir d\'un coin.';

  @override
  String get boosterHint => 'Indice';

  @override
  String get boosterUndo => 'Annuler';

  @override
  String get boosterClearDecoys => 'Leurres clairs';

  @override
  String get boosterReveal => 'Révéler';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Niveau terminé !';

  @override
  String get dialogLoseTitle => 'Hors de mouvements';

  @override
  String get dialogNoHeartsTitle => 'Hors de coeur';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Il ne reste plus de $booster';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Il ne vous reste plus de $booster.';
  }

  @override
  String get winMoves => 'DÉPLACEMENTS';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Niveau suivant';

  @override
  String winNextLevelSemantics(int level) {
    return 'Niveau suivant, niveau $level';
  }

  @override
  String get winDoubleCoins => 'Pièces x2 · Annonce';

  @override
  String get winDoubleCoinsSemantics =>
      'Doublez les pièces avec une annonce récompensée';

  @override
  String get winReplay => 'Rejouer';

  @override
  String get loseRetry => 'Réessayer · Coeur 1';

  @override
  String get loseExtraMoves => '+3 se déplace · Regarder l\'annonce';

  @override
  String get loseExtraMovesSemantics =>
      'Obtenez trois mouvements supplémentaires avec une annonce récompensée';

  @override
  String get buttonWatchAdPlusOne => 'Regarder l\'annonce · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Acheter · Pièces $coins';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Coeur suivant dans $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Recharge · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Coeur suivant dans 12 : 00';

  @override
  String get rejectLocked => 'Ce dé est verrouillé';

  @override
  String get rejectNoDice => 'Il ne reste plus aucun dé de cette valeur';

  @override
  String get rejectNoMoves => 'Il ne reste plus aucun mouvement';

  @override
  String get rejectNothingToUndo => 'Rien à défaire';

  @override
  String get rejectNoDecoys => 'Aucun leurre à éliminer';

  @override
  String get rejectAllCluesVisible => 'Tous les indices sont visibles';

  @override
  String get rejectNoHint => 'Aucun indice disponible';

  @override
  String get rejectHintDie => 'Un dé d\'indice reste là où il est';

  @override
  String get toastAdNotConnected => 'Flux publicitaire pas encore connecté';

  @override
  String get toastShopNotConnected => 'Boutique pas encore connectée';

  @override
  String get toastStoreNotConnected => 'Magasin pas encore connecté';

  @override
  String get toastPurchaseNotConnected => 'Flux d\'achat pas encore connecté';

  @override
  String get toastRatingNotConnected =>
      'L\'évaluation du magasin n\'est pas encore connectée';

  @override
  String get toastMockReset => 'Réinitialisation de la progression simulée';

  @override
  String dieNormal(int value) {
    return 'Matrice $value';
  }

  @override
  String dieLocked(int value) {
    return 'Matrice $value, verrouillée';
  }

  @override
  String dieDecoy(int value) {
    return 'Matrice de leurre $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Matrice $value, épuisée';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Matrice $value, $count gauche';
  }

  @override
  String trayDieReusable(int value) {
    return 'Matrice $value, réutilisable';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Ligne $row, colonne $column, vide';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Ligne $row, colonne $column, matrice $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Rangée $row, colonne $column, filière $value, verrouillée';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Ligne $row, cible $target, $current actuelle, sans correspondance';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Rangée $row, cible $target, $current actuelle, correspondante';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Rangée $row, cible $target, $current actuelle, au-dessus de la cible';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Rangée $row, cible $target, $current actuelle, sous la cible';
  }

  @override
  String clueRowHidden(int row) {
    return 'Rangée $row, indice caché';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Colonne $column, cible $target, $current actuelle, sans correspondance';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Colonne $column, cible $target, $current actuelle, correspondante';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Colonne $column, cible $target, $current actuelle, au-dessus de la cible';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Colonne $column, cible $target, $current actuelle, sous la cible';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Colonne $column, indice caché';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value des étoiles $max';
  }

  @override
  String coinsSemantics(int value) {
    return 'Pièces $value';
  }

  @override
  String get addCoins => 'Ajouter des pièces';

  @override
  String get closeDialog => 'Fermer la boîte de dialogue';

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
