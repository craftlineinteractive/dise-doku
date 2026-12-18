// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'डाइसडोकू';

  @override
  String get commonCancel => 'रद्द करें';

  @override
  String get commonClose => 'बंद करें';

  @override
  String get commonYes => 'हाँ';

  @override
  String get commonReset => 'रीसेट करें';

  @override
  String get commonRetry => 'पुनः प्रयास करें';

  @override
  String get commonBack => 'वापस';

  @override
  String get commonHome => 'घर';

  @override
  String get commonNext => 'अगला';

  @override
  String get commonGotIt => 'समझ गया';

  @override
  String get commonLoading => 'लोड हो रहा है';

  @override
  String get commonWatchAd => 'विज्ञापन देखें';

  @override
  String get commonAdPlaying => 'इस बिल्ड में विज्ञापन कनेक्ट नहीं है';

  @override
  String get commonNotNow => 'अभी नहीं';

  @override
  String commonLevelTitle(int level) {
    return 'स्तर $level';
  }

  @override
  String get homePlay => 'खेलें';

  @override
  String get homeReward => 'इनाम';

  @override
  String get homeShop => 'दुकान';

  @override
  String get homeNoAds => 'कोई विज्ञापन नहीं';

  @override
  String get homeSettings => 'सेटिंग्स';

  @override
  String homeNextHeartIn(String time) {
    return '$time में अगला दिल';
  }

  @override
  String get homeExitHint => 'बाहर निकलने के लिए फिर से वापस दबाएँ';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get settingsMusic => 'संगीत';

  @override
  String get settingsSfx => 'ध्वनि प्रभाव';

  @override
  String get settingsHaptics => 'हैप्टिक्स';

  @override
  String get settingsHapticsSub => 'नल और माचिस पर कंपन करें';

  @override
  String get settingsReduceMotion => 'गति कम करें';

  @override
  String get settingsReduceMotionSub => 'पृष्ठ प्रवेश एनिमेशन छोड़ें';

  @override
  String get settingsRestore => 'खरीदारी बहाल करें';

  @override
  String get settingsPrivacy => 'गोपनीयता नीति';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'गोपनीयता';

  @override
  String get settingsPrivacyBody =>
      'नकली नीति पाठ. वास्तविक नीति पृष्ठ बाद के चरण में जोड़ा जाता है।';

  @override
  String get settingsTerms => 'सेवा की शर्तें';

  @override
  String get settingsTermsTitle => 'शर्तें';

  @override
  String get settingsTermsBody =>
      'नकली शब्द पाठ. वास्तविक शब्द पृष्ठ बाद के चरण में जोड़ा जाता है।';

  @override
  String get settingsRate => 'गेम को रेट करें';

  @override
  String get settingsResetProgress => 'प्रगति रीसेट करें';

  @override
  String get settingsResetTitle => 'प्रगति रीसेट करें?';

  @override
  String get settingsResetBody =>
      'मॉक रीसेट. सभी नकली सिक्के, दिल और सितारे शुरुआती मूल्यों पर लौट आते हैं।';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get settingsLanguageTitle => 'अपनी भाषा चुनें';

  @override
  String get settingsLanguageSystem => 'डिवाइस भाषा';

  @override
  String get settingsLanguageChanged => 'भाषा बदल गई';

  @override
  String get hintFreeUsedTitle => 'नि:शुल्क संकेत का उपयोग किया गया';

  @override
  String get hintFreeUsedBody =>
      'इस स्तर पर एक और संकेत पाने के लिए एक संक्षिप्त विज्ञापन देखें।';

  @override
  String get hintUnlocked => 'संकेत दिया गया';

  @override
  String get boosterFreeUse => 'निःशुल्क उपयोग';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (नकली)';

  @override
  String get creditsTitle => 'श्रेय';

  @override
  String get creditsErrorTitle => 'क्रेडिट लोड नहीं हो सका';

  @override
  String get creditsErrorBody => 'क्रेडिट फ़ाइल गुम है या अपठनीय है.';

  @override
  String get shopTitle => 'दुकान';

  @override
  String get shopTabCoins => 'सिक्के';

  @override
  String get shopTabBoosters => 'बूस्टर';

  @override
  String get shopTabSpecial => 'विशेष';

  @override
  String get shopRestore => 'खरीदारी बहाल करें';

  @override
  String get shopBadgeBest => 'सर्वोत्तम मूल्य';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => '500 सिक्के';

  @override
  String get shopCoins500Sub => 'एक छोटी थैली';

  @override
  String get shopCoins1500Title => '1,500 सिक्के';

  @override
  String get shopCoins1500Sub => 'प्लस 200 बोनस';

  @override
  String get shopCoins4000Title => '4,000 सिक्के';

  @override
  String get shopCoins4000Sub => 'प्लस 800 बोनस';

  @override
  String get shopHintsTitle => '5 संकेत';

  @override
  String get shopHintsSub => 'एक पासा प्रकट करें';

  @override
  String get shopClearTitle => '3 स्पष्ट प्रलोभन';

  @override
  String get shopClearSub => 'ग़लत पासा निकालें';

  @override
  String get shopNoAdsTitle => 'विज्ञापन हटाएँ';

  @override
  String get shopNoAdsSub => 'बिना ब्रेक के खेलें';

  @override
  String get shopHeartsTitle => 'असीमित हृदय';

  @override
  String get shopHeartsSub => '7 पुनः प्रयास के दिन';

  @override
  String shopPriceCoins(int coins) {
    return '$coins सिक्के';
  }

  @override
  String get rewardDailyTitle => 'दैनिक इनाम';

  @override
  String get rewardDailyIntro => 'बड़े इनाम के लिए हर दिन वापस आएँ।';

  @override
  String rewardDayTitle(int day) {
    return 'दिन $day इनाम';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'दावा $amount';
  }

  @override
  String get rewardComeBack => 'कल वापस आना';

  @override
  String rewardDay(int day) {
    return 'दिन $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'दिन $day, दावा किया गया';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'दिन $day, आज, $amount सिक्के';
  }

  @override
  String rewardDayLocked(int day) {
    return 'दिन $day, लॉक किया गया';
  }

  @override
  String get gameLeaveTitle => 'स्तर छोड़ें?';

  @override
  String get gameLeaveBody => 'इस स्तर पर आपकी प्रगति नष्ट हो जायेगी।';

  @override
  String get gameLeaveConfirm => 'छोड़ो';

  @override
  String get gameRestartTitle => 'पुनरारंभ स्तर?';

  @override
  String get gameRestartBody =>
      'आप एक दिल खो देंगे. (नकली: कोई दिल खर्च नहीं होता.)';

  @override
  String get gameRestartConfirm => 'पुनः प्रारंभ करें';

  @override
  String get gameRestartTooltip => 'पुनरारंभ स्तर';

  @override
  String get gameMovesCaption => 'चलता है';

  @override
  String gameMovesLeft(int count) {
    return '$count बाईं ओर चलता है';
  }

  @override
  String get gameUnlimitedMoves => 'असीमित चालें';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$max के $count दिल बचे';
  }

  @override
  String get gameUnlimitedHearts => 'असीमित हृदय';

  @override
  String gameUnlocksAtLevel(int level) {
    return '$level स्तर पर अनलॉक होता है';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster का उपयोग किया गया';
  }

  @override
  String get gameHintTakeBack => 'इस पासे को वापस ले लो';

  @override
  String get gameTutorialPlace =>
      'इसे रखने के लिए पासे पर टैप करें, फिर खाली सेल पर टैप करें।';

  @override
  String get gameTutorialBoosters =>
      'अटक गया? बूस्टर आपको एक कोने से बाहर निकलने में मदद करते हैं।';

  @override
  String get boosterHint => 'संकेत';

  @override
  String get boosterUndo => 'पूर्ववत करें';

  @override
  String get boosterClearDecoys => 'स्पष्ट प्रलोभन';

  @override
  String get boosterReveal => 'खुलासा';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'स्तर पूरा!';

  @override
  String get dialogLoseTitle => 'चाल से बाहर';

  @override
  String get dialogNoHeartsTitle => 'दिलों से बाहर';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'कोई $booster नहीं बचा';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'आपके पास कोई $booster नहीं बचा है।';
  }

  @override
  String get winMoves => 'चलता है';

  @override
  String get winPar => 'बराबर';

  @override
  String get winNextLevel => 'अगला स्तर';

  @override
  String winNextLevelSemantics(int level) {
    return 'अगला स्तर, स्तर $level';
  }

  @override
  String get winDoubleCoins => 'x2 सिक्के · विज्ञापन';

  @override
  String get winDoubleCoinsSemantics => 'पुरस्कृत विज्ञापन के साथ दोहरे सिक्के';

  @override
  String get winReplay => 'पुनः चलाएँ';

  @override
  String get loseRetry => 'पुनः प्रयास करें · 1 हृदय';

  @override
  String get loseExtraMoves => '+3 चालें · विज्ञापन देखें';

  @override
  String get loseExtraMovesSemantics =>
      'पुरस्कृत विज्ञापन के साथ तीन अतिरिक्त चालें प्राप्त करें';

  @override
  String get buttonWatchAdPlusOne => 'विज्ञापन देखें · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'खरीदें · $coins सिक्के';
  }

  @override
  String noHeartsNextIn(String time) {
    return '$time में अगला दिल';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'फिर से भरना · $cost';
  }

  @override
  String get noHeartsDefaultTimer => '12 में अगला दिल:00';

  @override
  String get rejectLocked => 'वह पासा बंद है';

  @override
  String get rejectNoDice => 'उस मूल्य का कोई पासा नहीं बचा';

  @override
  String get rejectNoMoves => 'कोई चाल नहीं बची';

  @override
  String get rejectNothingToUndo => 'पूर्ववत करने के लिए कुछ भी नहीं';

  @override
  String get rejectNoDecoys => 'साफ़ करने के लिए कोई प्रलोभन नहीं';

  @override
  String get rejectAllCluesVisible => 'सारे सुराग दिख रहे हैं';

  @override
  String get rejectNoHint => 'कोई संकेत उपलब्ध नहीं है';

  @override
  String get rejectHintDie => 'एक संकेत पासा वहीं रहता है जहां वह है';

  @override
  String get toastAdNotConnected => 'विज्ञापन प्रवाह अभी तक कनेक्ट नहीं हुआ है';

  @override
  String get toastShopNotConnected => 'दुकान अभी तक कनेक्ट नहीं है';

  @override
  String get toastStoreNotConnected => 'स्टोर अभी तक कनेक्ट नहीं हुआ है';

  @override
  String get toastPurchaseNotConnected =>
      'खरीदारी प्रवाह अभी तक कनेक्ट नहीं हुआ है';

  @override
  String get toastRatingNotConnected =>
      'स्टोर रेटिंग अभी तक कनेक्ट नहीं हुई है';

  @override
  String get toastMockReset => 'मॉक प्रगति रीसेट';

  @override
  String dieNormal(int value) {
    return 'डाई $value';
  }

  @override
  String dieLocked(int value) {
    return 'डाई $value, लॉक किया गया';
  }

  @override
  String dieDecoy(int value) {
    return 'धोखा मरो $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'डाई $value, उपयोग किया गया';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'डाई $value, $count बाएँ';
  }

  @override
  String trayDieReusable(int value) {
    return 'डाई $value, पुन: प्रयोज्य';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'पंक्ति $row, स्तंभ $column, खाली';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'पंक्ति $row, स्तंभ $column, डाई $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'पंक्ति $row, स्तंभ $column, डाई $value, लॉक किया गया';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'पंक्ति $row, लक्ष्य $target, वर्तमान $current, मेल नहीं खाता';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'पंक्ति $row, लक्ष्य $target, वर्तमान $current, मिलान हुआ';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'पंक्ति $row, लक्ष्य $target, वर्तमान $current, लक्ष्य से अधिक';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'पंक्ति $row, लक्ष्य $target, वर्तमान $current, लक्ष्य के अंतर्गत';
  }

  @override
  String clueRowHidden(int row) {
    return 'पंक्ति $row, छिपा हुआ सुराग';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'कॉलम $column, लक्ष्य $target, वर्तमान $current, मेल नहीं खाता';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'कॉलम $column, लक्ष्य $target, वर्तमान $current, मिलान हुआ';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'कॉलम $column, लक्ष्य $target, वर्तमान $current, लक्ष्य से अधिक';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'कॉलम $column, लक्ष्य $target, वर्तमान $current, लक्ष्य के अंतर्गत';
  }

  @override
  String clueColumnHidden(int column) {
    return 'कॉलम $column, छिपा हुआ सुराग';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$max सितारों में से $value';
  }

  @override
  String coinsSemantics(int value) {
    return '$value सिक्के';
  }

  @override
  String get addCoins => 'सिक्के जोड़ें';

  @override
  String get closeDialog => 'संवाद बंद करें';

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
