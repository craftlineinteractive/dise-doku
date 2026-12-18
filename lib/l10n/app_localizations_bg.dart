// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bulgarian (`bg`).
class AppLocalizationsBg extends AppLocalizations {
  AppLocalizationsBg([String locale = 'bg']) : super(locale);

  @override
  String get appTitle => 'DiceDoku';

  @override
  String get commonCancel => 'Отказ';

  @override
  String get commonClose => 'затвори';

  @override
  String get commonYes => 'да';

  @override
  String get commonReset => 'Нулиране';

  @override
  String get commonRetry => 'Опитайте отново';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonHome => 'Начало';

  @override
  String get commonNext => 'Следваща';

  @override
  String get commonGotIt => 'разбрах';

  @override
  String get commonLoading => 'Зарежда се';

  @override
  String get commonWatchAd => 'Гледайте реклама';

  @override
  String get commonAdPlaying => 'Рекламата не е свързана в тази компилация';

  @override
  String get commonNotNow => 'Не сега';

  @override
  String commonLevelTitle(int level) {
    return 'Ниво $level';
  }

  @override
  String get homePlay => 'ИГРАЙТЕ';

  @override
  String get homeReward => 'Награда';

  @override
  String get homeShop => 'Магазин';

  @override
  String get homeNoAds => 'Без реклами';

  @override
  String get homeSettings => 'Настройки';

  @override
  String homeNextHeartIn(String time) {
    return 'Следващото сърце в $time';
  }

  @override
  String get homeExitHint => 'Натиснете назад отново, за да излезете';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsMusic => 'Музика';

  @override
  String get settingsSfx => 'Звукови ефекти';

  @override
  String get settingsHaptics => 'Хаптика';

  @override
  String get settingsHapticsSub => 'Вибриране на кранове и кибрит';

  @override
  String get settingsReduceMotion => 'Намалете движението';

  @override
  String get settingsReduceMotionSub =>
      'Пропускане на анимации за влизане в страницата';

  @override
  String get settingsRestore => 'Възстановяване на покупките';

  @override
  String get settingsPrivacy => 'Политика за поверителност';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Поверителност';

  @override
  String get settingsPrivacyBody =>
      'Подигравен текст на правилата. Страницата с реални правила се добавя в по-късна стъпка.';

  @override
  String get settingsTerms => 'Условия за ползване';

  @override
  String get settingsTermsTitle => 'Условия';

  @override
  String get settingsTermsBody =>
      'Текст с макетни условия. Страницата с реални условия се добавя в по-късна стъпка.';

  @override
  String get settingsRate => 'Оценете играта';

  @override
  String get settingsResetProgress => 'Нулиране на прогреса';

  @override
  String get settingsResetTitle => 'Нулиране на прогреса?';

  @override
  String get settingsResetBody =>
      'Фалшиво нулиране. Всички фалшиви монети, сърца и звезди се връщат към началните стойности.';

  @override
  String get settingsLanguage => 'език';

  @override
  String get settingsLanguageTitle => 'Изберете вашия език';

  @override
  String get settingsLanguageSystem => 'Език на устройството';

  @override
  String get settingsLanguageChanged => 'Езикът е променен';

  @override
  String get hintFreeUsedTitle => 'Използван е безплатен съвет';

  @override
  String get hintFreeUsedBody =>
      'Гледайте кратка реклама, за да получите още един съвет на това ниво.';

  @override
  String get hintUnlocked => 'Подсказката е поставена';

  @override
  String get boosterFreeUse => 'Безплатно ползване';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (макет)';

  @override
  String get creditsTitle => 'Кредити';

  @override
  String get creditsErrorTitle => 'Неуспешно зареждане на кредити';

  @override
  String get creditsErrorBody => 'Файлът с кредитите липсва или е нечетлив.';

  @override
  String get shopTitle => 'Магазин';

  @override
  String get shopTabCoins => 'Монети';

  @override
  String get shopTabBoosters => 'Бустери';

  @override
  String get shopTabSpecial => 'Специален';

  @override
  String get shopRestore => 'Възстановяване на покупките';

  @override
  String get shopBadgeBest => 'НАЙ-ДОБРА СТОЙНОСТ';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => '500 монети';

  @override
  String get shopCoins500Sub => 'Малка торбичка';

  @override
  String get shopCoins1500Title => '1, 500 монети';

  @override
  String get shopCoins1500Sub => 'Плюс 200 бонус';

  @override
  String get shopCoins4000Title => '4, 000 монети';

  @override
  String get shopCoins4000Sub => 'Плюс 800 бонус';

  @override
  String get shopHintsTitle => '5 съвети';

  @override
  String get shopHintsSub => 'Разкрийте зар';

  @override
  String get shopClearTitle => '3 ясни примамки';

  @override
  String get shopClearSub => 'Премахнете грешните зарове';

  @override
  String get shopNoAdsTitle => 'Премахнете рекламите';

  @override
  String get shopNoAdsSub => 'Играйте без почивки';

  @override
  String get shopHeartsTitle => 'Неограничени сърца';

  @override
  String get shopHeartsSub => '7 дни повторни опити';

  @override
  String shopPriceCoins(int coins) {
    return '$coins монети';
  }

  @override
  String get rewardDailyTitle => 'Ежедневна награда';

  @override
  String get rewardDailyIntro => 'Връщайте се всеки ден за по-голяма награда.';

  @override
  String rewardDayTitle(int day) {
    return 'Ден $day награда';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Изискайте $amount';
  }

  @override
  String get rewardComeBack => 'Ела пак утре';

  @override
  String rewardDay(int day) {
    return 'Ден $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Ден $day, заявен';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Ден $day, днес, $amount монети';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Ден $day, заключен';
  }

  @override
  String get gameLeaveTitle => 'Напускане на ниво?';

  @override
  String get gameLeaveBody => 'Вашият напредък в това ниво ще бъде загубен.';

  @override
  String get gameLeaveConfirm => 'тръгвай';

  @override
  String get gameRestartTitle => 'Рестартиране на ниво?';

  @override
  String get gameRestartBody =>
      'Ще загубиш сърце. (Подигравка: няма изразходвано сърце.)';

  @override
  String get gameRestartConfirm => 'Рестартирайте';

  @override
  String get gameRestartTooltip => 'Рестартирайте ниво';

  @override
  String get gameMovesCaption => 'ДВИЖИ СЕ';

  @override
  String gameMovesLeft(int count) {
    return '$count се движи наляво';
  }

  @override
  String get gameUnlimitedMoves => 'Неограничени движения';

  @override
  String gameHeartsLeft(int count, int max) {
    return 'Остават $count от $max сърца';
  }

  @override
  String get gameUnlimitedHearts => 'Неограничени сърца';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Отключва се на ниво $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return 'Използван $booster';
  }

  @override
  String get gameHintTakeBack => 'Вземете този зар обратно';

  @override
  String get gameTutorialPlace =>
      'Докоснете зар, след това празна клетка, за да го поставите.';

  @override
  String get gameTutorialBoosters =>
      'Закъсал? Бустерите ви помагат да излезете от ъгъла.';

  @override
  String get boosterHint => 'Подсказка';

  @override
  String get boosterUndo => 'Отмяна';

  @override
  String get boosterClearDecoys => 'Ясни примамки';

  @override
  String get boosterReveal => 'Разкриване';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Нивото е завършено!';

  @override
  String get dialogLoseTitle => 'Без ходове';

  @override
  String get dialogNoHeartsTitle => 'Извън сърцата';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Няма останал $booster';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Не ви е останал $booster.';
  }

  @override
  String get winMoves => 'ДВИЖИ СЕ';

  @override
  String get winPar => 'ПАР';

  @override
  String get winNextLevel => 'Следващо ниво';

  @override
  String winNextLevelSemantics(int level) {
    return 'Следващото ниво, ниво $level';
  }

  @override
  String get winDoubleCoins => 'x2 монети · Реклама';

  @override
  String get winDoubleCoinsSemantics => 'Двойни монети с наградена реклама';

  @override
  String get winReplay => 'Повторение';

  @override
  String get loseRetry => 'Повторен опит · 1 сърце';

  @override
  String get loseExtraMoves => '+3 ходове · Гледайте реклама';

  @override
  String get loseExtraMovesSemantics =>
      'Вземете три допълнителни хода с наградена реклама';

  @override
  String get buttonWatchAdPlusOne => 'Гледайте реклама · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Купете · $coins монети';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Следващото сърце в $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Пълнител · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Следващото сърце в 12:00';

  @override
  String get rejectLocked => 'Тази матрица е заключена';

  @override
  String get rejectNoDice => 'Няма останали зарове с тази стойност';

  @override
  String get rejectNoMoves => 'Няма останали ходове';

  @override
  String get rejectNothingToUndo => 'Няма нищо за отмяна';

  @override
  String get rejectNoDecoys => 'Няма примамки за изчистване';

  @override
  String get rejectAllCluesVisible => 'Всички улики са видими';

  @override
  String get rejectNoHint => 'Няма налична подсказка';

  @override
  String get rejectHintDie => 'Зарчето с подсказки остава там, където е';

  @override
  String get toastAdNotConnected => 'Рекламният поток все още не е свързан';

  @override
  String get toastShopNotConnected => 'Магазинът все още не е свързан';

  @override
  String get toastStoreNotConnected => 'Магазинът все още не е свързан';

  @override
  String get toastPurchaseNotConnected =>
      'Потокът за покупки все още не е свързан';

  @override
  String get toastRatingNotConnected =>
      'Рейтингът на магазина все още не е свързан';

  @override
  String get toastMockReset => 'Фалшиво нулиране на напредъка';

  @override
  String dieNormal(int value) {
    return 'Матрица $value';
  }

  @override
  String dieLocked(int value) {
    return 'Матрица $value, заключена';
  }

  @override
  String dieDecoy(int value) {
    return 'Матрица за примамка $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Матрица $value, използвана';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Матрица $value, $count вляво';
  }

  @override
  String trayDieReusable(int value) {
    return 'Матрица $value, за многократна употреба';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Ред $row, колона $column, празна';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Ред $row, колона $column, матрица $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Ред $row, колона $column, матрица $value, заключен';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Ред $row, цел $target, текущи $current, не съответства';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Ред $row, цел $target, текущи $current, съвпадение';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Ред $row, цел $target, текуща $current, над цел';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Ред $row, цел $target, текущи $current, под цел';
  }

  @override
  String clueRowHidden(int row) {
    return 'Ред $row, скрита следа';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Колона $column, цел $target, текуща $current, не съответства';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Колона $column, целева $target, текуща $current, съвпадение';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Колона $column, цел $target, текуща $current, над цел';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Колона $column, цел $target, текуща $current, под цел';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Колона $column, скрита следа';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value от $max звезди';
  }

  @override
  String coinsSemantics(int value) {
    return '$value монети';
  }

  @override
  String get addCoins => 'Добавете монети';

  @override
  String get closeDialog => 'Затваряне на диалоговия прозорец';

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
