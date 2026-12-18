// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'DiceDoku';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonReset => 'Reset';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonBack => 'Back';

  @override
  String get commonHome => 'Home';

  @override
  String get commonNext => 'Next';

  @override
  String get commonGotIt => 'Got it';

  @override
  String get commonLoading => 'Loading';

  @override
  String get commonWatchAd => 'Watch ad';

  @override
  String get commonAdPlaying => 'Ad is not connected in this build';

  @override
  String get commonNotNow => 'Not now';

  @override
  String commonLevelTitle(int level) {
    return 'Level $level';
  }

  @override
  String get homePlay => 'PLAY';

  @override
  String get homeReward => 'Reward';

  @override
  String get homeShop => 'Shop';

  @override
  String get homeNoAds => 'No ads';

  @override
  String get homeSettings => 'Settings';

  @override
  String homeNextHeartIn(String time) {
    return 'Next heart in $time';
  }

  @override
  String get homeExitHint => 'Press back again to exit';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsMusic => 'Music';

  @override
  String get settingsSfx => 'Sound effects';

  @override
  String get settingsHaptics => 'Haptics';

  @override
  String get settingsHapticsSub => 'Vibrate on taps and matches';

  @override
  String get settingsReduceMotion => 'Reduce motion';

  @override
  String get settingsReduceMotionSub => 'Skip page entrance animations';

  @override
  String get settingsRestore => 'Restore purchases';

  @override
  String get settingsPrivacy => 'Privacy policy';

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
      'Mock policy text. The real policy page is added in a later step.';

  @override
  String get settingsTerms => 'Terms of service';

  @override
  String get settingsTermsTitle => 'Terms';

  @override
  String get settingsTermsBody =>
      'Mock terms text. The real terms page is added in a later step.';

  @override
  String get settingsRate => 'Rate the game';

  @override
  String get settingsResetProgress => 'Reset progress';

  @override
  String get settingsResetTitle => 'Reset progress?';

  @override
  String get settingsResetBody =>
      'Mock reset. All mock coins, hearts and stars return to the starting values.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageTitle => 'Choose your language';

  @override
  String get settingsLanguageSystem => 'Device language';

  @override
  String get settingsLanguageChanged => 'Language changed';

  @override
  String get hintFreeUsedTitle => 'Free hint used';

  @override
  String get hintFreeUsedBody =>
      'Watch a short ad to get one more hint on this level.';

  @override
  String get hintUnlocked => 'Hint placed';

  @override
  String get boosterFreeUse => 'Free use';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (mock)';

  @override
  String get creditsTitle => 'Credits';

  @override
  String get creditsErrorTitle => 'Could not load credits';

  @override
  String get creditsErrorBody => 'The credits file is missing or unreadable.';

  @override
  String get shopTitle => 'Shop';

  @override
  String get shopTabCoins => 'Coins';

  @override
  String get shopTabBoosters => 'Boosters';

  @override
  String get shopTabSpecial => 'Special';

  @override
  String get shopRestore => 'Restore purchases';

  @override
  String get shopBadgeBest => 'BEST VALUE';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => '500 coins';

  @override
  String get shopCoins500Sub => 'A small pouch';

  @override
  String get shopCoins1500Title => '1,500 coins';

  @override
  String get shopCoins1500Sub => 'Plus 200 bonus';

  @override
  String get shopCoins4000Title => '4,000 coins';

  @override
  String get shopCoins4000Sub => 'Plus 800 bonus';

  @override
  String get shopHintsTitle => '5 hints';

  @override
  String get shopHintsSub => 'Reveal a die';

  @override
  String get shopClearTitle => '3 clear decoys';

  @override
  String get shopClearSub => 'Remove wrong dice';

  @override
  String get shopNoAdsTitle => 'Remove ads';

  @override
  String get shopNoAdsSub => 'Play without breaks';

  @override
  String get shopHeartsTitle => 'Unlimited hearts';

  @override
  String get shopHeartsSub => '7 days of retries';

  @override
  String shopPriceCoins(int coins) {
    return '$coins coins';
  }

  @override
  String get rewardDailyTitle => 'Daily reward';

  @override
  String get rewardDailyIntro => 'Come back every day for a bigger reward.';

  @override
  String rewardDayTitle(int day) {
    return 'Day $day reward';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Claim $amount';
  }

  @override
  String get rewardComeBack => 'Come back tomorrow';

  @override
  String rewardDay(int day) {
    return 'Day $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Day $day, claimed';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Day $day, today, $amount coins';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Day $day, locked';
  }

  @override
  String get gameLeaveTitle => 'Leave level?';

  @override
  String get gameLeaveBody => 'Your progress in this level will be lost.';

  @override
  String get gameLeaveConfirm => 'Leave';

  @override
  String get gameRestartTitle => 'Restart level?';

  @override
  String get gameRestartBody =>
      'You will lose a heart. (Mock: no heart is spent.)';

  @override
  String get gameRestartConfirm => 'Restart';

  @override
  String get gameRestartTooltip => 'Restart level';

  @override
  String get gameMovesCaption => 'MOVES';

  @override
  String gameMovesLeft(int count) {
    return '$count moves left';
  }

  @override
  String get gameUnlimitedMoves => 'Unlimited moves';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count of $max hearts left';
  }

  @override
  String get gameUnlimitedHearts => 'Unlimited hearts';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Unlocks at level $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster used';
  }

  @override
  String get gameHintTakeBack => 'Take this die back';

  @override
  String get gameTutorialPlace => 'Tap a die, then an empty cell to place it.';

  @override
  String get gameTutorialBoosters =>
      'Stuck? Boosters help you out of a corner.';

  @override
  String get boosterHint => 'Hint';

  @override
  String get boosterUndo => 'Undo';

  @override
  String get boosterClearDecoys => 'Clear Decoys';

  @override
  String get boosterReveal => 'Reveal';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Level complete!';

  @override
  String get dialogLoseTitle => 'Out of moves';

  @override
  String get dialogNoHeartsTitle => 'Out of hearts';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'No $booster left';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'You have no $booster left.';
  }

  @override
  String get winMoves => 'MOVES';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Next level';

  @override
  String winNextLevelSemantics(int level) {
    return 'Next level, level $level';
  }

  @override
  String get winDoubleCoins => 'x2 coins · Ad';

  @override
  String get winDoubleCoinsSemantics => 'Double coins with a rewarded ad';

  @override
  String get winReplay => 'Replay';

  @override
  String get loseRetry => 'Retry · 1 heart';

  @override
  String get loseExtraMoves => '+3 moves · Watch ad';

  @override
  String get loseExtraMovesSemantics =>
      'Get three extra moves with a rewarded ad';

  @override
  String get buttonWatchAdPlusOne => 'Watch ad · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Buy · $coins coins';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Next heart in $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Refill · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Next heart in 12:00';

  @override
  String get rejectLocked => 'That die is locked';

  @override
  String get rejectNoDice => 'No dice of that value left';

  @override
  String get rejectNoMoves => 'No moves left';

  @override
  String get rejectNothingToUndo => 'Nothing to undo';

  @override
  String get rejectNoDecoys => 'No decoys to clear';

  @override
  String get rejectAllCluesVisible => 'All clues are visible';

  @override
  String get rejectNoHint => 'No hint available';

  @override
  String get rejectHintDie => 'A hint die stays where it is';

  @override
  String get toastAdNotConnected => 'Ad flow not connected yet';

  @override
  String get toastShopNotConnected => 'Shop not connected yet';

  @override
  String get toastStoreNotConnected => 'Store not connected yet';

  @override
  String get toastPurchaseNotConnected => 'Purchase flow not connected yet';

  @override
  String get toastRatingNotConnected => 'Store rating is not connected yet';

  @override
  String get toastMockReset => 'Mock progress reset';

  @override
  String dieNormal(int value) {
    return 'Die $value';
  }

  @override
  String dieLocked(int value) {
    return 'Die $value, locked';
  }

  @override
  String dieDecoy(int value) {
    return 'Decoy die $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Die $value, used up';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Die $value, $count left';
  }

  @override
  String trayDieReusable(int value) {
    return 'Die $value, reusable';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Row $row, column $column, empty';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Row $row, column $column, die $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Row $row, column $column, die $value, locked';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Row $row, target $target, current $current, not matched';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Row $row, target $target, current $current, matched';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Row $row, target $target, current $current, over target';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Row $row, target $target, current $current, under target';
  }

  @override
  String clueRowHidden(int row) {
    return 'Row $row, hidden clue';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Column $column, target $target, current $current, not matched';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Column $column, target $target, current $current, matched';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Column $column, target $target, current $current, over target';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Column $column, target $target, current $current, under target';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Column $column, hidden clue';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value of $max stars';
  }

  @override
  String coinsSemantics(int value) {
    return '$value coins';
  }

  @override
  String get addCoins => 'Add coins';

  @override
  String get closeDialog => 'Close dialog';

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
