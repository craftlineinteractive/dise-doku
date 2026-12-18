// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'DiceDoku';

  @override
  String get commonCancel => 'Скасувати';

  @override
  String get commonClose => 'Закрити';

  @override
  String get commonYes => 'так';

  @override
  String get commonReset => 'Скинути';

  @override
  String get commonRetry => 'Повторіть спробу';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonHome => 'додому';

  @override
  String get commonNext => 'Далі';

  @override
  String get commonGotIt => 'зрозумів';

  @override
  String get commonLoading => 'Завантаження';

  @override
  String get commonWatchAd => 'Дивитися рекламу';

  @override
  String get commonAdPlaying => 'Оголошення не підключено до цієї збірки';

  @override
  String get commonNotNow => 'Не зараз';

  @override
  String commonLevelTitle(int level) {
    return 'Рівень $level';
  }

  @override
  String get homePlay => 'ГРАТИ';

  @override
  String get homeReward => 'Винагорода';

  @override
  String get homeShop => 'Магазин';

  @override
  String get homeNoAds => 'Без реклами';

  @override
  String get homeSettings => 'Налаштування';

  @override
  String homeNextHeartIn(String time) {
    return 'Наступне серце в $time';
  }

  @override
  String get homeExitHint => 'Натисніть назад ще раз, щоб вийти';

  @override
  String get settingsTitle => 'Налаштування';

  @override
  String get settingsMusic => 'музика';

  @override
  String get settingsSfx => 'звукові ефекти';

  @override
  String get settingsHaptics => 'Тактильні відчуття';

  @override
  String get settingsHapticsSub => 'Вібрувати на кранах і сірниках';

  @override
  String get settingsReduceMotion => 'Зменшити рух';

  @override
  String get settingsReduceMotionSub => 'Пропустити анімацію входу на сторінку';

  @override
  String get settingsRestore => 'Відновити покупки';

  @override
  String get settingsPrivacy => 'Політика конфіденційності';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Конфіденційність';

  @override
  String get settingsPrivacyBody =>
      'Макет тексту політики. Сторінка справжньої політики додається на наступному кроці.';

  @override
  String get settingsTerms => 'Умови обслуговування';

  @override
  String get settingsTermsTitle => 'Терміни';

  @override
  String get settingsTermsBody =>
      'Імітаційний текст термінів. Сторінка справжніх умов буде додана на наступному кроці.';

  @override
  String get settingsRate => 'Оцініть гру';

  @override
  String get settingsResetProgress => 'Скинути прогрес';

  @override
  String get settingsResetTitle => 'Скинути прогрес?';

  @override
  String get settingsResetBody =>
      'Макетне скидання. Усі фіктивні монети, серця та зірочки повертаються до вихідних значень.';

  @override
  String get settingsLanguage => 'Мова';

  @override
  String get settingsLanguageTitle => 'Виберіть свою мову';

  @override
  String get settingsLanguageSystem => 'Мова пристрою';

  @override
  String get settingsLanguageChanged => 'Мова змінена';

  @override
  String get hintFreeUsedTitle => 'Використана безкоштовна підказка';

  @override
  String get hintFreeUsedBody =>
      'Перегляньте коротке оголошення, щоб отримати ще одну підказку на цьому рівні.';

  @override
  String get hintUnlocked => 'Підказка розміщена';

  @override
  String get boosterFreeUse => 'Безкоштовне користування';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (макет)';

  @override
  String get creditsTitle => 'Кредити';

  @override
  String get creditsErrorTitle => 'Не вдалося завантажити кредити';

  @override
  String get creditsErrorBody =>
      'Файл кредитів відсутній або його неможливо прочитати.';

  @override
  String get shopTitle => 'Магазин';

  @override
  String get shopTabCoins => 'Монети';

  @override
  String get shopTabBoosters => 'Бустери';

  @override
  String get shopTabSpecial => 'Особливий';

  @override
  String get shopRestore => 'Відновити покупки';

  @override
  String get shopBadgeBest => 'НАЙКРАЩА ЦІННІСТЬ';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => 'Монети 500';

  @override
  String get shopCoins500Sub => 'Маленький мішечок';

  @override
  String get shopCoins1500Title => 'Монети 1, 500';

  @override
  String get shopCoins1500Sub => 'Плюс бонус 200';

  @override
  String get shopCoins4000Title => 'Монети 4, 000';

  @override
  String get shopCoins4000Sub => 'Плюс бонус 800';

  @override
  String get shopHintsTitle => 'Підказки 5';

  @override
  String get shopHintsSub => 'Розкрийте кубик';

  @override
  String get shopClearTitle => '3 прозорі приманки';

  @override
  String get shopClearSub => 'Видаліть неправильні кубики';

  @override
  String get shopNoAdsTitle => 'Видаліть рекламу';

  @override
  String get shopNoAdsSub => 'Грайте без перерв';

  @override
  String get shopHeartsTitle => 'Необмежена кількість сердець';

  @override
  String get shopHeartsSub => '7 днів повторних спроб';

  @override
  String shopPriceCoins(int coins) {
    return 'Монети $coins';
  }

  @override
  String get rewardDailyTitle => 'Щоденна винагорода';

  @override
  String get rewardDailyIntro =>
      'Повертайтеся щодня, щоб отримати більшу винагороду.';

  @override
  String rewardDayTitle(int day) {
    return 'Нагорода дня $day';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Претензія $amount';
  }

  @override
  String get rewardComeBack => 'Приходь завтра';

  @override
  String rewardDay(int day) {
    return 'День $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'День $day, заявлено';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'День $day, сьогодні монети $amount';
  }

  @override
  String rewardDayLocked(int day) {
    return 'День $day, заблоковано';
  }

  @override
  String get gameLeaveTitle => 'Залишити рівень?';

  @override
  String get gameLeaveBody => 'Ваш прогрес на цьому рівні буде втрачено.';

  @override
  String get gameLeaveConfirm => 'Залиште';

  @override
  String get gameRestartTitle => 'Перезапустити рівень?';

  @override
  String get gameRestartBody =>
      'Ви втратите серце. (Мокет: серце не витрачається.)';

  @override
  String get gameRestartConfirm => 'Перезапустіть';

  @override
  String get gameRestartTooltip => 'Перезапуск рівня';

  @override
  String get gameMovesCaption => 'РУХИ';

  @override
  String gameMovesLeft(int count) {
    return '$count рухається вліво';
  }

  @override
  String get gameUnlimitedMoves => 'Необмежена кількість ходів';

  @override
  String gameHeartsLeft(int count, int max) {
    return 'Залишилося $count із $max червів';
  }

  @override
  String get gameUnlimitedHearts => 'Необмежена кількість сердець';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Розблоковується на рівні $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster використано';
  }

  @override
  String get gameHintTakeBack => 'Забери цей кубик назад';

  @override
  String get gameTutorialPlace =>
      'Торкніться кубика, а потім порожньої клітинки, щоб розмістити його.';

  @override
  String get gameTutorialBoosters =>
      'Застряг? Бустери допомагають вам вийти з кута.';

  @override
  String get boosterHint => 'Підказка';

  @override
  String get boosterUndo => 'Скасувати';

  @override
  String get boosterClearDecoys => 'Очистити приманки';

  @override
  String get boosterReveal => 'Розкрити';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Рівень завершено!';

  @override
  String get dialogLoseTitle => 'Без ходів';

  @override
  String get dialogNoHeartsTitle => 'З серця';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return '$booster не залишилося';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'У вас не залишилося $booster.';
  }

  @override
  String get winMoves => 'РУХИ';

  @override
  String get winPar => 'ПАР';

  @override
  String get winNextLevel => 'Наступний рівень';

  @override
  String winNextLevelSemantics(int level) {
    return 'Наступний рівень, рівень $level';
  }

  @override
  String get winDoubleCoins => 'x2 монети · Реклама';

  @override
  String get winDoubleCoinsSemantics =>
      'Подвійні монети з рекламою з винагородою';

  @override
  String get winReplay => 'Повтор';

  @override
  String get loseRetry => 'Повторити · Серце 1';

  @override
  String get loseExtraMoves => '+3 рухається · Переглянути рекламу';

  @override
  String get loseExtraMovesSemantics =>
      'Отримайте три додаткові ходи з рекламою з винагородою';

  @override
  String get buttonWatchAdPlusOne => 'Переглянути рекламу · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Купити · Монети $coins';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Наступне серце в $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Заправка · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Наступне серце в 12:00';

  @override
  String get rejectLocked => 'Цей кубик заблокований';

  @override
  String get rejectNoDice => 'Не залишилося кубиків такої вартості';

  @override
  String get rejectNoMoves => 'Не залишилося жодного ходу';

  @override
  String get rejectNothingToUndo => 'Нічого не можна скасовувати';

  @override
  String get rejectNoDecoys => 'Немає приманок для очищення';

  @override
  String get rejectAllCluesVisible => 'Всі підказки видно';

  @override
  String get rejectNoHint => 'Немає підказок';

  @override
  String get rejectHintDie => 'Кубик підказки залишається на місці';

  @override
  String get toastAdNotConnected => 'Потік реклами ще не підключено';

  @override
  String get toastShopNotConnected => 'Магазин ще не підключений';

  @override
  String get toastStoreNotConnected => 'Магазин ще не підключений';

  @override
  String get toastPurchaseNotConnected => 'Потік покупки ще не підключено';

  @override
  String get toastRatingNotConnected => 'Рейтинг магазину ще не підключено';

  @override
  String get toastMockReset => 'Скидання фальшивого прогресу';

  @override
  String dieNormal(int value) {
    return 'Померти $value';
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
    return 'Плашка $value, $count ліворуч';
  }

  @override
  String trayDieReusable(int value) {
    return 'Die $value, reusable';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Рядок $row, стовпець $column, пусто';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Рядок $row, стовпець $column, матриця $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Рядок $row, стовпець $column, матриця $value, заблоковано';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Рядок $row, мета $target, поточний $current, не відповідає';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Рядок $row, мета $target, поточний $current, збіг';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Ряд $row, мета $target, поточний $current, понад ціль';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Ряд $row, мета $target, поточний $current, під ціль';
  }

  @override
  String clueRowHidden(int row) {
    return 'Ряд $row, прихована підказка';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Стовпець $column, цільовий $target, поточний $current, не відповідає';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Стовпець $column, цільовий $target, поточний $current, збігається';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Стовпець $column, мета $target, поточний $current, понад ціль';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Стовпець $column, цільовий $target, поточний $current, під цільовим';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Колонка $column, прихована підказка';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value зірок $max';
  }

  @override
  String coinsSemantics(int value) {
    return '$value coins';
  }

  @override
  String get addCoins => 'Додайте монети';

  @override
  String get closeDialog => 'Закрити діалогове вікно';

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
