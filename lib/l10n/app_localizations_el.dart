// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Modern Greek (`el`).
class AppLocalizationsEl extends AppLocalizations {
  AppLocalizationsEl([String locale = 'el']) : super(locale);

  @override
  String get appTitle => 'DiceDoku';

  @override
  String get commonCancel => 'Ακύρωση';

  @override
  String get commonClose => 'Κλείσιμο';

  @override
  String get commonYes => 'Ναι';

  @override
  String get commonReset => 'Επαναφορά';

  @override
  String get commonRetry => 'Επανάληψη';

  @override
  String get commonBack => 'Πίσω';

  @override
  String get commonHome => 'Σπίτι';

  @override
  String get commonNext => 'Επόμενο';

  @override
  String get commonGotIt => 'Κατάλαβα';

  @override
  String get commonLoading => 'Φόρτωση';

  @override
  String get commonWatchAd => 'Παρακολουθήστε τη διαφήμιση';

  @override
  String get commonAdPlaying =>
      'Η διαφήμιση δεν είναι συνδεδεμένη σε αυτήν την έκδοση';

  @override
  String get commonNotNow => 'Όχι τώρα';

  @override
  String commonLevelTitle(int level) {
    return 'Επίπεδο $level';
  }

  @override
  String get homePlay => 'ΠΑΙΞΤΕ';

  @override
  String get homeReward => 'Επιβράβευση';

  @override
  String get homeShop => 'Κατάστημα';

  @override
  String get homeNoAds => 'Χωρίς διαφημίσεις';

  @override
  String get homeSettings => 'Ρυθμίσεις';

  @override
  String homeNextHeartIn(String time) {
    return 'Επόμενη καρδιά στο $time';
  }

  @override
  String get homeExitHint => 'Πατήστε ξανά πίσω για έξοδο';

  @override
  String get settingsTitle => 'Ρυθμίσεις';

  @override
  String get settingsMusic => 'Μουσική';

  @override
  String get settingsSfx => 'Ηχητικά εφέ';

  @override
  String get settingsHaptics => 'Απτικά';

  @override
  String get settingsHapticsSub => 'Δόνηση σε βρύσες και σπίρτα';

  @override
  String get settingsReduceMotion => 'Μειώστε την κίνηση';

  @override
  String get settingsReduceMotionSub =>
      'Παράλειψη κινούμενων εικόνων εισόδου σελίδας';

  @override
  String get settingsRestore => 'Επαναφορά αγορών';

  @override
  String get settingsPrivacy => 'Πολιτική απορρήτου';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Απόρρητο';

  @override
  String get settingsPrivacyBody =>
      'Κείμενο ψευδούς πολιτικής. Η σελίδα πραγματικής πολιτικής προστίθεται σε επόμενο βήμα.';

  @override
  String get settingsTerms => 'Όροι παροχής υπηρεσιών';

  @override
  String get settingsTermsTitle => 'Όροι';

  @override
  String get settingsTermsBody =>
      'Κείμενο εικονικών όρων. Η σελίδα πραγματικών όρων προστίθεται σε επόμενο βήμα.';

  @override
  String get settingsRate => 'Βαθμολογήστε το παιχνίδι';

  @override
  String get settingsResetProgress => 'Επαναφορά προόδου';

  @override
  String get settingsResetTitle => 'Επαναφορά προόδου;';

  @override
  String get settingsResetBody =>
      'Κλειστή επαναφορά. Όλα τα εικονικά νομίσματα, οι καρδιές και τα αστέρια επιστρέφουν στις αρχικές τιμές.';

  @override
  String get settingsLanguage => 'Γλώσσα';

  @override
  String get settingsLanguageTitle => 'Επιλέξτε τη γλώσσα σας';

  @override
  String get settingsLanguageSystem => 'Γλώσσα συσκευής';

  @override
  String get settingsLanguageChanged => 'Η γλώσσα άλλαξε';

  @override
  String get hintFreeUsedTitle => 'Χρησιμοποιείται δωρεάν υπόδειξη';

  @override
  String get hintFreeUsedBody =>
      'Παρακολουθήστε μια σύντομη διαφήμιση για να λάβετε μια ακόμη υπόδειξη σε αυτό το επίπεδο.';

  @override
  String get hintUnlocked => 'Τοποθετήθηκε υπόδειξη';

  @override
  String get boosterFreeUse => 'Δωρεάν χρήση';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (ψευδή)';

  @override
  String get creditsTitle => 'Πιστώσεις';

  @override
  String get creditsErrorTitle => 'Δεν ήταν δυνατή η φόρτωση των πιστώσεων';

  @override
  String get creditsErrorBody =>
      'Το αρχείο πιστώσεων λείπει ή δεν είναι αναγνώσιμο.';

  @override
  String get shopTitle => 'Κατάστημα';

  @override
  String get shopTabCoins => 'Νομίσματα';

  @override
  String get shopTabBoosters => 'Ενισχυτές';

  @override
  String get shopTabSpecial => 'Ειδική';

  @override
  String get shopRestore => 'Επαναφορά αγορών';

  @override
  String get shopBadgeBest => 'ΚΑΛΥΤΕΡΗ ΑΞΙΑ';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => 'νομίσματα 500';

  @override
  String get shopCoins500Sub => 'Ένα μικρό πουγκί';

  @override
  String get shopCoins1500Title => 'νομίσματα 1,500';

  @override
  String get shopCoins1500Sub => 'Συν το μπόνους 200';

  @override
  String get shopCoins4000Title => 'νομίσματα 4,000';

  @override
  String get shopCoins4000Sub => 'Συν το μπόνους 800';

  @override
  String get shopHintsTitle => '5 υποδείξεις';

  @override
  String get shopHintsSub => 'Αποκαλύψτε ένα ζάρι';

  @override
  String get shopClearTitle => '3 καθαρά δολώματα';

  @override
  String get shopClearSub => 'Αφαιρέστε λάθος ζάρια';

  @override
  String get shopNoAdsTitle => 'Κατάργηση διαφημίσεων';

  @override
  String get shopNoAdsSub => 'Παίξτε χωρίς διαλείμματα';

  @override
  String get shopHeartsTitle => 'Απεριόριστες καρδιές';

  @override
  String get shopHeartsSub => '7 ημέρες επαναλήψεων';

  @override
  String shopPriceCoins(int coins) {
    return 'νομίσματα $coins';
  }

  @override
  String get rewardDailyTitle => 'Καθημερινή επιβράβευση';

  @override
  String get rewardDailyIntro =>
      'Επιστρέφετε κάθε μέρα για μεγαλύτερη ανταμοιβή.';

  @override
  String rewardDayTitle(int day) {
    return 'Ημέρα $day επιβράβευση';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Αξίωση $amount';
  }

  @override
  String get rewardComeBack => 'Ελάτε πίσω αύριο';

  @override
  String rewardDay(int day) {
    return 'Ημέρα $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Ημέρα $day, αξιώθηκε';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Ημέρα $day, σήμερα, νομίσματα $amount';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Ημέρα $day, κλειδωμένο';
  }

  @override
  String get gameLeaveTitle => 'Αποχώρηση επιπέδου;';

  @override
  String get gameLeaveBody => 'Η πρόοδός σας σε αυτό το επίπεδο θα χαθεί.';

  @override
  String get gameLeaveConfirm => 'Φύγε';

  @override
  String get gameRestartTitle => 'Επίπεδο επανεκκίνησης;';

  @override
  String get gameRestartBody =>
      'Θα χάσεις μια καρδιά. (Mock: καμία καρδιά δεν ξοδεύεται.)';

  @override
  String get gameRestartConfirm => 'Επανεκκίνηση';

  @override
  String get gameRestartTooltip => 'Επίπεδο επανεκκίνησης';

  @override
  String get gameMovesCaption => 'ΚΙΝΗΣΕΙ';

  @override
  String gameMovesLeft(int count) {
    return 'Το $count μετακινείται αριστερά';
  }

  @override
  String get gameUnlimitedMoves => 'Απεριόριστες κινήσεις';

  @override
  String gameHeartsLeft(int count, int max) {
    return 'Απομένουν $count από $max καρδιές';
  }

  @override
  String get gameUnlimitedHearts => 'Απεριόριστες καρδιές';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Ξεκλειδώνει στο επίπεδο $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return 'Χρησιμοποιείται $booster';
  }

  @override
  String get gameHintTakeBack => 'Πάρτε αυτό το ζάρι πίσω';

  @override
  String get gameTutorialPlace =>
      'Πατήστε ένα ζάρι και μετά ένα άδειο κελί για να το τοποθετήσετε.';

  @override
  String get gameTutorialBoosters =>
      'Κολλήθηκε; Οι ενισχυτές σας βοηθούν να βγείτε από τη γωνία.';

  @override
  String get boosterHint => 'Υπόδειξη';

  @override
  String get boosterUndo => 'Αναίρεση';

  @override
  String get boosterClearDecoys => 'Clear Decoys';

  @override
  String get boosterReveal => 'Αποκάλυψη';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Το επίπεδο ολοκληρώθηκε!';

  @override
  String get dialogLoseTitle => 'Εκτός κινήσεων';

  @override
  String get dialogNoHeartsTitle => 'Έξω από την καρδιά';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Δεν έχει απομείνει $booster';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Δεν σας έχει απομείνει $booster.';
  }

  @override
  String get winMoves => 'ΚΙΝΗΣΕΙ';

  @override
  String get winPar => 'ΠΑΡ';

  @override
  String get winNextLevel => 'Επόμενο επίπεδο';

  @override
  String winNextLevelSemantics(int level) {
    return 'Επόμενο επίπεδο, επίπεδο $level';
  }

  @override
  String get winDoubleCoins => 'κέρματα x2 · Διαφήμιση';

  @override
  String get winDoubleCoinsSemantics =>
      'Διπλά νομίσματα με διαφήμιση με ανταμοιβή';

  @override
  String get winReplay => 'Επανάληψη';

  @override
  String get loseRetry => 'Επανάληψη · 1 καρδιά';

  @override
  String get loseExtraMoves => '+3 κινήσεις · Παρακολούθηση διαφήμισης';

  @override
  String get loseExtraMovesSemantics =>
      'Λάβετε τρεις επιπλέον κινήσεις με μια διαφήμιση με ανταμοιβή';

  @override
  String get buttonWatchAdPlusOne => 'Παρακολούθηση διαφήμισης · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Αγορά · νομίσματα $coins';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Επόμενη καρδιά στο $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Ανταλλακτικό · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Επόμενη καρδιά σε 12:00';

  @override
  String get rejectLocked => 'Αυτό το ζάρι είναι κλειδωμένο';

  @override
  String get rejectNoDice => 'Δεν έχει μείνει κανένα ζάρι αυτής της αξίας';

  @override
  String get rejectNoMoves => 'Δεν έμεινε καμία κίνηση';

  @override
  String get rejectNothingToUndo => 'Δεν υπάρχει τίποτα για αναίρεση';

  @override
  String get rejectNoDecoys => 'Χωρίς δόλωμα για να καθαρίσετε';

  @override
  String get rejectAllCluesVisible => 'Όλες οι ενδείξεις είναι ορατές';

  @override
  String get rejectNoHint => 'Δεν υπάρχει διαθέσιμη υπόδειξη';

  @override
  String get rejectHintDie => 'Μια υπόδειξη μένει εκεί που είναι';

  @override
  String get toastAdNotConnected => 'Η ροή διαφημίσεων δεν έχει συνδεθεί ακόμα';

  @override
  String get toastShopNotConnected => 'Το κατάστημα δεν έχει συνδεθεί ακόμα';

  @override
  String get toastStoreNotConnected => 'Το κατάστημα δεν έχει συνδεθεί ακόμα';

  @override
  String get toastPurchaseNotConnected =>
      'Η ροή αγορών δεν έχει συνδεθεί ακόμα';

  @override
  String get toastRatingNotConnected =>
      'Η αξιολόγηση καταστήματος δεν έχει συνδεθεί ακόμα';

  @override
  String get toastMockReset => 'Κλειστή επαναφορά προόδου';

  @override
  String dieNormal(int value) {
    return 'Die $value';
  }

  @override
  String dieLocked(int value) {
    return 'Die $value, κλειδωμένο';
  }

  @override
  String dieDecoy(int value) {
    return 'Δόλωμα μήτρα $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Ζάρι $value, εξαντλημένο';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Die $value, $count αριστερά';
  }

  @override
  String trayDieReusable(int value) {
    return 'Ζήτα $value, επαναχρησιμοποιήσιμη';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Σειρά $row, στήλη $column, κενή';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Σειρά $row, στήλη $column, μήτρα $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Σειρά $row, στήλη $column, μήτρα $value, κλειδωμένη';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Σειρά $row, στόχος $target, τρέχον $current, δεν αντιστοιχεί';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Σειρά $row, στόχος $target, τρέχον $current, αντιστοιχισμένο';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Σειρά $row, στόχος $target, τρέχον $current, πάνω από τον στόχο';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Σειρά $row, στόχος $target, τρέχον $current, κάτω από τον στόχο';
  }

  @override
  String clueRowHidden(int row) {
    return 'Σειρά $row, κρυφή ένδειξη';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Στήλη $column, στόχος $target, τρέχον $current, δεν αντιστοιχεί';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Στήλη $column, στόχος $target, τρέχον $current, αντιστοιχισμένο';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Στήλη $column, στόχος $target, τρέχον $current, πάνω από τον στόχο';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Στήλη $column, στόχος $target, τρέχον $current, κάτω από τον στόχο';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Στήλη $column, κρυφή ένδειξη';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value από $max αστέρια';
  }

  @override
  String coinsSemantics(int value) {
    return 'νομίσματα $value';
  }

  @override
  String get addCoins => 'Προσθέστε νομίσματα';

  @override
  String get closeDialog => 'Κλείσιμο διαλόγου';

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
