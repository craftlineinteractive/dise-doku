// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'КостиДоку';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonClose => 'Закрыть';

  @override
  String get commonYes => 'Да';

  @override
  String get commonReset => 'Сброс';

  @override
  String get commonRetry => 'Повторить попытку';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonHome => 'Главная';

  @override
  String get commonNext => 'Далее';

  @override
  String get commonGotIt => 'понял';

  @override
  String get commonLoading => 'Загрузка';

  @override
  String get commonWatchAd => 'Посмотреть рекламу';

  @override
  String get commonAdPlaying => 'Объявление не подключено в этой сборке';

  @override
  String get commonNotNow => 'Не сейчас';

  @override
  String commonLevelTitle(int level) {
    return 'Уровень $level';
  }

  @override
  String get homePlay => 'ИГРАТЬ';

  @override
  String get homeReward => 'Награда';

  @override
  String get homeShop => 'Магазин';

  @override
  String get homeNoAds => 'Нет рекламы';

  @override
  String get homeSettings => 'Настройки';

  @override
  String homeNextHeartIn(String time) {
    return 'Следующее сердце в $time';
  }

  @override
  String get homeExitHint => 'Нажмите назад еще раз, чтобы выйти';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsMusic => 'Музыка';

  @override
  String get settingsSfx => 'Звуковые эффекты';

  @override
  String get settingsHaptics => 'Гаптика';

  @override
  String get settingsHapticsSub => 'Вибрация от кранов и спичек';

  @override
  String get settingsReduceMotion => 'Уменьшите движение';

  @override
  String get settingsReduceMotionSub => 'Пропустить анимацию входа на страницу';

  @override
  String get settingsRestore => 'Восстановление покупок';

  @override
  String get settingsPrivacy => 'Политика конфиденциальности';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Конфиденциальность';

  @override
  String get settingsPrivacyBody =>
      'Текст ложной политики. Реальная страница политики добавляется на более позднем этапе.';

  @override
  String get settingsTerms => 'Условия обслуживания';

  @override
  String get settingsTermsTitle => 'Условия';

  @override
  String get settingsTermsBody =>
      'Текст ложных условий. Страница реальных условий будет добавлена ​​на более позднем этапе.';

  @override
  String get settingsRate => 'Оцените игру';

  @override
  String get settingsResetProgress => 'Сбросить прогресс';

  @override
  String get settingsResetTitle => 'Сбросить прогресс?';

  @override
  String get settingsResetBody =>
      'Имитационный сброс. Все ложные монеты, сердца и звезды возвращаются к исходным значениям.';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsLanguageTitle => 'Выберите свой язык';

  @override
  String get settingsLanguageSystem => 'Язык устройства';

  @override
  String get settingsLanguageChanged => 'Язык изменен';

  @override
  String get hintFreeUsedTitle => 'Бесплатная подсказка использована';

  @override
  String get hintFreeUsedBody =>
      'Посмотрите короткую рекламу, чтобы получить еще одну подсказку об этом уровне.';

  @override
  String get hintUnlocked => 'Подсказка размещена';

  @override
  String get boosterFreeUse => 'Бесплатное использование';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (макет)';

  @override
  String get creditsTitle => 'Кредиты';

  @override
  String get creditsErrorTitle => 'Не удалось загрузить кредиты';

  @override
  String get creditsErrorBody => 'Файл кредитов отсутствует или не читается.';

  @override
  String get shopTitle => 'Магазин';

  @override
  String get shopTabCoins => 'Монеты';

  @override
  String get shopTabBoosters => 'Бустеры';

  @override
  String get shopTabSpecial => 'Специальный';

  @override
  String get shopRestore => 'Восстановление покупок';

  @override
  String get shopBadgeBest => 'ЛУЧШАЯ ЦЕНА';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => 'Монеты 500';

  @override
  String get shopCoins500Sub => 'Небольшой мешочек';

  @override
  String get shopCoins1500Title => 'Монеты 1, 500';

  @override
  String get shopCoins1500Sub => 'Плюс бонус 200';

  @override
  String get shopCoins4000Title => 'Монеты 4, 000';

  @override
  String get shopCoins4000Sub => 'Плюс бонус 800';

  @override
  String get shopHintsTitle => '5 подсказки';

  @override
  String get shopHintsSub => 'Раскрыть кубик';

  @override
  String get shopClearTitle => '3 очищает приманки';

  @override
  String get shopClearSub => 'Удалить неправильный кубик';

  @override
  String get shopNoAdsTitle => 'Удалить рекламу';

  @override
  String get shopNoAdsSub => 'Играйте без перерывов';

  @override
  String get shopHeartsTitle => 'Неограниченное количество сердец';

  @override
  String get shopHeartsSub => '7 дн. повторных попыток';

  @override
  String shopPriceCoins(int coins) {
    return 'Монеты $coins';
  }

  @override
  String get rewardDailyTitle => 'Ежедневная награда';

  @override
  String get rewardDailyIntro =>
      'Возвращайтесь каждый день за большей наградой.';

  @override
  String rewardDayTitle(int day) {
    return 'Награда за день $day';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Заявить $amount';
  }

  @override
  String get rewardComeBack => 'Вернись завтра';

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
    return 'День $day, сегодня, монеты $amount';
  }

  @override
  String rewardDayLocked(int day) {
    return 'День $day, заблокировано';
  }

  @override
  String get gameLeaveTitle => 'Покинуть уровень?';

  @override
  String get gameLeaveBody => 'Ваш прогресс на этом уровне будет потерян.';

  @override
  String get gameLeaveConfirm => 'Уйти';

  @override
  String get gameRestartTitle => 'Перезапустить уровень?';

  @override
  String get gameRestartBody =>
      'Ты потеряешь сердце. (Издевательство: сердце не тратится.)';

  @override
  String get gameRestartConfirm => 'Перезапустить';

  @override
  String get gameRestartTooltip => 'Уровень перезапуска';

  @override
  String get gameMovesCaption => 'ДВИЖЕНИЯ';

  @override
  String gameMovesLeft(int count) {
    return '$count движется влево';
  }

  @override
  String get gameUnlimitedMoves => 'Неограниченное количество ходов';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count из $max осталось червов';
  }

  @override
  String get gameUnlimitedHearts => 'Неограниченное количество сердец';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Разблокируется на уровне $level.';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster б/у';
  }

  @override
  String get gameHintTakeBack => 'Возьмите этот кубик обратно';

  @override
  String get gameTutorialPlace =>
      'Нажмите кубик, затем пустую ячейку, чтобы разместить его.';

  @override
  String get gameTutorialBoosters =>
      'Застрявший? Бустеры помогут вам выбраться из угла.';

  @override
  String get boosterHint => 'Подсказка';

  @override
  String get boosterUndo => 'Отменить';

  @override
  String get boosterClearDecoys => 'Очистить приманки';

  @override
  String get boosterReveal => 'Раскрыть';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Уровень пройден!';

  @override
  String get dialogLoseTitle => 'Нет ходов';

  @override
  String get dialogNoHeartsTitle => 'Из сердца';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return '$booster не осталось';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'У вас не осталось $booster.';
  }

  @override
  String get winMoves => 'ДВИЖЕНИЯ';

  @override
  String get winPar => 'номинальная стоимость';

  @override
  String get winNextLevel => 'Следующий уровень';

  @override
  String winNextLevelSemantics(int level) {
    return 'Следующий уровень, уровень $level';
  }

  @override
  String get winDoubleCoins => 'монеты x2 · Объявление';

  @override
  String get winDoubleCoinsSemantics =>
      'Двойные монеты с вознагражденной рекламой';

  @override
  String get winReplay => 'Повтор';

  @override
  String get loseRetry => 'Повторить попытку · Сердце 1';

  @override
  String get loseExtraMoves => '+3 переезжает · Посмотреть объявление';

  @override
  String get loseExtraMovesSemantics =>
      'Получите три дополнительных хода с рекламой с вознаграждением';

  @override
  String get buttonWatchAdPlusOne => 'Посмотреть объявление · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Купить · монеты $coins';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Следующее сердце в $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Заправка · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Следующее сердце в 12:00';

  @override
  String get rejectLocked => 'Этот кубик заперт';

  @override
  String get rejectNoDice => 'Не осталось кубиков такого значения';

  @override
  String get rejectNoMoves => 'Не осталось ходов';

  @override
  String get rejectNothingToUndo => 'Ничего нельзя отменить';

  @override
  String get rejectNoDecoys => 'Нет приманок, которые нужно очистить';

  @override
  String get rejectAllCluesVisible => 'Все подсказки видны';

  @override
  String get rejectNoHint => 'Нет подсказки';

  @override
  String get rejectHintDie => 'Кубик подсказки остается на месте';

  @override
  String get toastAdNotConnected => 'Рекламный поток еще не подключен';

  @override
  String get toastShopNotConnected => 'Магазин еще не подключен';

  @override
  String get toastStoreNotConnected => 'Магазин еще не подключен';

  @override
  String get toastPurchaseNotConnected => 'Поток покупок еще не подключен';

  @override
  String get toastRatingNotConnected => 'Рейтинг магазина еще не подключен';

  @override
  String get toastMockReset => 'Сброс ложного прогресса';

  @override
  String dieNormal(int value) {
    return 'Матрица $value';
  }

  @override
  String dieLocked(int value) {
    return 'Матрица $value, заблокирована';
  }

  @override
  String dieDecoy(int value) {
    return 'Приманка $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Матрица $value, изношенная';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Матрица $value, $count левая';
  }

  @override
  String trayDieReusable(int value) {
    return 'Матрица $value, многоразовая';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Строка $row, столбец $column, пусто';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Строка $row, столбец $column, штамп $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Строка $row, столбец $column, штамп $value, заблокирован';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Строка $row, целевой $target, текущий $current, не сопоставлено';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Строка $row, целевой $target, текущий $current, соответствует';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Строка $row, цель $target, текущая $current, превышение цели';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Строка $row, цель $target, текущий $current, ниже цели';
  }

  @override
  String clueRowHidden(int row) {
    return 'Строка $row, скрытая подсказка.';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Столбец $column, целевой $target, текущий $current, не сопоставлено';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Столбец $column, целевой $target, текущий $current, соответствует';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Столбец $column, целевой $target, текущий $current, выше целевого значения';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Столбец $column, целевой $target, текущий $current, ниже целевого';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Столбец $column, скрытая подсказка.';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value из звезд $max';
  }

  @override
  String coinsSemantics(int value) {
    return 'Монеты $value';
  }

  @override
  String get addCoins => 'Добавить монеты';

  @override
  String get closeDialog => 'Закрыть диалог';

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
