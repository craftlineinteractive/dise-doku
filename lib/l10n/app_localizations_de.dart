// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'WürfelDoku';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonClose => 'Schließen';

  @override
  String get commonYes => 'Ja';

  @override
  String get commonReset => 'Zurücksetzen';

  @override
  String get commonRetry => 'Versuchen Sie es noch einmal';

  @override
  String get commonBack => 'Zurück';

  @override
  String get commonHome => 'Zuhause';

  @override
  String get commonNext => 'Als nächstes';

  @override
  String get commonGotIt => 'Verstanden';

  @override
  String get commonLoading => 'Laden';

  @override
  String get commonWatchAd => 'Anzeige ansehen';

  @override
  String get commonAdPlaying =>
      'Die Anzeige ist in diesem Build nicht verbunden';

  @override
  String get commonNotNow => 'Nicht jetzt';

  @override
  String commonLevelTitle(int level) {
    return 'Ebene $level';
  }

  @override
  String get homePlay => 'SPIELEN';

  @override
  String get homeReward => 'Belohnung';

  @override
  String get homeShop => 'Einkaufen';

  @override
  String get homeNoAds => 'Keine Werbung';

  @override
  String get homeSettings => 'Einstellungen';

  @override
  String homeNextHeartIn(String time) {
    return 'Nächstes Herz in $time';
  }

  @override
  String get homeExitHint =>
      'Drücken Sie erneut die Zurück-Taste, um den Vorgang zu beenden';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsMusic => 'Musik';

  @override
  String get settingsSfx => 'Soundeffekte';

  @override
  String get settingsHaptics => 'Haptik';

  @override
  String get settingsHapticsSub =>
      'Vibrieren Sie bei Berührungen und Streichhölzern';

  @override
  String get settingsReduceMotion => 'Bewegung reduzieren';

  @override
  String get settingsReduceMotionSub =>
      'Überspringen Sie Animationen beim Seiteneingang';

  @override
  String get settingsRestore => 'Einkäufe wiederherstellen';

  @override
  String get settingsPrivacy => 'Datenschutzrichtlinie';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Privatsphäre';

  @override
  String get settingsPrivacyBody =>
      'Falscher Richtlinientext. Die eigentliche Richtlinienseite wird in einem späteren Schritt hinzugefügt.';

  @override
  String get settingsTerms => 'Nutzungsbedingungen';

  @override
  String get settingsTermsTitle => 'Bedingungen';

  @override
  String get settingsTermsBody =>
      'Scheinbegriffstext. Die Seite mit den echten Begriffen wird in einem späteren Schritt hinzugefügt.';

  @override
  String get settingsRate => 'Bewerten Sie das Spiel';

  @override
  String get settingsResetProgress => 'Fortschritt zurücksetzen';

  @override
  String get settingsResetTitle => 'Fortschritt zurücksetzen?';

  @override
  String get settingsResetBody =>
      'Schein-Reset. Alle Scheinmünzen, Herzen und Sterne kehren auf die Anfangswerte zurück.';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLanguageTitle => 'Wählen Sie Ihre Sprache';

  @override
  String get settingsLanguageSystem => 'Gerätesprache';

  @override
  String get settingsLanguageChanged => 'Sprache geändert';

  @override
  String get hintFreeUsedTitle => 'Kostenloser Hinweis verwendet';

  @override
  String get hintFreeUsedBody =>
      'Sehen Sie sich eine kurze Anzeige an, um einen weiteren Hinweis zu diesem Level zu erhalten.';

  @override
  String get hintUnlocked => 'Hinweis platziert';

  @override
  String get boosterFreeUse => 'Kostenlose Nutzung';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (Schein)';

  @override
  String get creditsTitle => 'Credits';

  @override
  String get creditsErrorTitle => 'Credits konnten nicht geladen werden';

  @override
  String get creditsErrorBody =>
      'Die Credits-Datei fehlt oder ist nicht lesbar.';

  @override
  String get shopTitle => 'Einkaufen';

  @override
  String get shopTabCoins => 'Münzen';

  @override
  String get shopTabBoosters => 'Booster';

  @override
  String get shopTabSpecial => 'Speziell';

  @override
  String get shopRestore => 'Einkäufe wiederherstellen';

  @override
  String get shopBadgeBest => 'BESTER PREIS';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => '500-Münzen';

  @override
  String get shopCoins500Sub => 'Ein kleiner Beutel';

  @override
  String get shopCoins1500Title => '1,500 Münzen';

  @override
  String get shopCoins1500Sub => 'Plus 200-Bonus';

  @override
  String get shopCoins4000Title => '4,000-Münzen';

  @override
  String get shopCoins4000Sub => 'Plus 800-Bonus';

  @override
  String get shopHintsTitle => '5-Hinweise';

  @override
  String get shopHintsSub => 'Decke einen Würfel auf';

  @override
  String get shopClearTitle => '3 klare Täuschkörper';

  @override
  String get shopClearSub => 'Entferne falsche Würfel';

  @override
  String get shopNoAdsTitle => 'Werbung entfernen';

  @override
  String get shopNoAdsSub => 'Spielen Sie ohne Pausen';

  @override
  String get shopHeartsTitle => 'Unbegrenzte Herzen';

  @override
  String get shopHeartsSub => '7 Tage der Wiederholungsversuche';

  @override
  String shopPriceCoins(int coins) {
    return '$coins-Münzen';
  }

  @override
  String get rewardDailyTitle => 'Tägliche Belohnung';

  @override
  String get rewardDailyIntro =>
      'Kommen Sie jeden Tag zurück, um eine größere Belohnung zu erhalten.';

  @override
  String rewardDayTitle(int day) {
    return 'Tagesbelohnung $day';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Anspruch $amount';
  }

  @override
  String get rewardComeBack => 'Komm morgen wieder';

  @override
  String rewardDay(int day) {
    return 'Tag $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Tag $day, beansprucht';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Tag $day, heute $amount Münzen';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Tag $day, gesperrt';
  }

  @override
  String get gameLeaveTitle => 'Ebene verlassen?';

  @override
  String get gameLeaveBody => 'Ihr Fortschritt in diesem Level geht verloren.';

  @override
  String get gameLeaveConfirm => 'Geh';

  @override
  String get gameRestartTitle => 'Level neu starten?';

  @override
  String get gameRestartBody =>
      'Du wirst ein Herz verlieren. (Mock: Es wird kein Herz verschwendet.)';

  @override
  String get gameRestartConfirm => 'Neustart';

  @override
  String get gameRestartTooltip => 'Ebene neu starten';

  @override
  String get gameMovesCaption => 'BEWEGT';

  @override
  String gameMovesLeft(int count) {
    return '$count bewegt sich nach links';
  }

  @override
  String get gameUnlimitedMoves => 'Unbegrenzte Bewegungen';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count von $max Herzen übrig';
  }

  @override
  String get gameUnlimitedHearts => 'Unbegrenzte Herzen';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Wird auf Stufe $level freigeschaltet';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster verwendet';
  }

  @override
  String get gameHintTakeBack => 'Nimm diesen Würfel zurück';

  @override
  String get gameTutorialPlace =>
      'Tippen Sie auf einen Würfel und dann auf eine leere Zelle, um ihn zu platzieren.';

  @override
  String get gameTutorialBoosters =>
      'Gesteckt? Booster helfen dir aus der Klemme.';

  @override
  String get boosterHint => 'Hinweis';

  @override
  String get boosterUndo => 'Rückgängig machen';

  @override
  String get boosterClearDecoys => 'Klare Lockvögel';

  @override
  String get boosterReveal => 'Enthüllen';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Level abgeschlossen!';

  @override
  String get dialogLoseTitle => 'Keine Züge mehr';

  @override
  String get dialogNoHeartsTitle => 'Aus Herzen';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Kein $booster übrig';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Sie haben kein $booster mehr.';
  }

  @override
  String get winMoves => 'BEWEGT';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Nächstes Level';

  @override
  String winNextLevelSemantics(int level) {
    return 'Nächste Ebene, Ebene $level';
  }

  @override
  String get winDoubleCoins => 'x2-Münzen · Anzeige';

  @override
  String get winDoubleCoinsSemantics =>
      'Doppelte Münzen mit einer belohnten Anzeige';

  @override
  String get winReplay => 'Wiederholung';

  @override
  String get loseRetry => 'Wiederholen · 1 Herz';

  @override
  String get loseExtraMoves => '+3 bewegt sich · Anzeige ansehen';

  @override
  String get loseExtraMovesSemantics =>
      'Erhalten Sie drei zusätzliche Züge mit einer belohnten Anzeige';

  @override
  String get buttonWatchAdPlusOne => 'Anzeige ansehen · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Kaufen Sie · $coins-Münzen';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Nächstes Herz in $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Nachfüllen · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Nächstes Herz in 12:00';

  @override
  String get rejectLocked => 'Dieser Würfel ist verschlossen';

  @override
  String get rejectNoDice => 'Es sind keine Würfel mit diesem Wert mehr übrig';

  @override
  String get rejectNoMoves => 'Keine Züge mehr übrig';

  @override
  String get rejectNothingToUndo => 'Nichts rückgängig zu machen';

  @override
  String get rejectNoDecoys => 'Es müssen keine Lockvögel beseitigt werden';

  @override
  String get rejectAllCluesVisible => 'Alle Hinweise sind sichtbar';

  @override
  String get rejectNoHint => 'Kein Hinweis verfügbar';

  @override
  String get rejectHintDie => 'Ein Hinweiswürfel bleibt, wo er ist';

  @override
  String get toastAdNotConnected =>
      'Der Anzeigenfluss ist noch nicht verbunden';

  @override
  String get toastShopNotConnected => 'Shop noch nicht verbunden';

  @override
  String get toastStoreNotConnected => 'Shop ist noch nicht verbunden';

  @override
  String get toastPurchaseNotConnected => 'Kauffluss noch nicht verbunden';

  @override
  String get toastRatingNotConnected =>
      'Die Shop-Bewertung ist noch nicht verknüpft';

  @override
  String get toastMockReset => 'Scheinfortschritt zurückgesetzt';

  @override
  String dieNormal(int value) {
    return 'Die $value';
  }

  @override
  String dieLocked(int value) {
    return 'Die $value, gesperrt';
  }

  @override
  String dieDecoy(int value) {
    return 'Lockvogel-Würfel $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Die $value, aufgebraucht';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Die $value, $count links';
  }

  @override
  String trayDieReusable(int value) {
    return 'Die $value, wiederverwendbar';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Zeile $row, Spalte $column, leer';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Zeile $row, Spalte $column, die $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Zeile $row, Spalte $column, die $value, gesperrt';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Zeile $row, Ziel $target, aktueller $current, nicht übereinstimmend';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Zeile $row, Ziel $target, aktueller $current, übereinstimmend';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Zeile $row, Ziel $target, aktuelles $current, über Ziel';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Zeile $row, Ziel $target, aktueller $current, unter Ziel';
  }

  @override
  String clueRowHidden(int row) {
    return 'Zeile $row, versteckter Hinweis';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Spalte $column, Ziel $target, aktueller $current, nicht übereinstimmend';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Spalte $column, Ziel $target, aktueller $current, übereinstimmend';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Spalte $column, Ziel $target, aktueller Wert $current, über dem Ziel';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Spalte $column, Ziel $target, aktueller $current, unter Ziel';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Spalte $column, versteckter Hinweis';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value von $max Sternen';
  }

  @override
  String coinsSemantics(int value) {
    return '$value-Münzen';
  }

  @override
  String get addCoins => 'Münzen hinzufügen';

  @override
  String get closeDialog => 'Dialog schließen';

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
