// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'KościDoku';

  @override
  String get commonCancel => 'Anuluj';

  @override
  String get commonClose => 'Zamknij';

  @override
  String get commonYes => 'Tak';

  @override
  String get commonReset => 'Zresetuj';

  @override
  String get commonRetry => 'Spróbuj ponownie';

  @override
  String get commonBack => 'Powrót';

  @override
  String get commonHome => 'Dom';

  @override
  String get commonNext => 'Następny';

  @override
  String get commonGotIt => 'Rozumiem';

  @override
  String get commonLoading => 'Ładowanie';

  @override
  String get commonWatchAd => 'Obejrzyj reklamę';

  @override
  String get commonAdPlaying => 'W tej kompilacji reklama nie jest podłączona';

  @override
  String get commonNotNow => 'Nie teraz';

  @override
  String commonLevelTitle(int level) {
    return 'Poziom $level';
  }

  @override
  String get homePlay => 'GRAJ';

  @override
  String get homeReward => 'Nagroda';

  @override
  String get homeShop => 'Sklep';

  @override
  String get homeNoAds => 'Brak reklam';

  @override
  String get homeSettings => 'Ustawienia';

  @override
  String homeNextHeartIn(String time) {
    return 'Następne serce w $time';
  }

  @override
  String get homeExitHint => 'Naciśnij ponownie, aby wyjść';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get settingsMusic => 'Muzyka';

  @override
  String get settingsSfx => 'Efekty dźwiękowe';

  @override
  String get settingsHaptics => 'Haptyka';

  @override
  String get settingsHapticsSub => 'Wibracje przy dotknięciu i zapałkach';

  @override
  String get settingsReduceMotion => 'Zmniejsz ruch';

  @override
  String get settingsReduceMotionSub => 'Pomiń animacje wejścia na stronę';

  @override
  String get settingsRestore => 'Przywróć zakupy';

  @override
  String get settingsPrivacy => 'Polityka prywatności';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Prywatność';

  @override
  String get settingsPrivacyBody =>
      'Próbny tekst zasad. Prawdziwa strona zasad zostanie dodana w późniejszym kroku.';

  @override
  String get settingsTerms => 'Warunki usługi';

  @override
  String get settingsTermsTitle => 'Warunki';

  @override
  String get settingsTermsBody =>
      'Próbny tekst warunków. Strona z terminami rzeczywistymi zostanie dodana w późniejszym kroku.';

  @override
  String get settingsRate => 'Oceń grę';

  @override
  String get settingsResetProgress => 'Zresetuj postęp';

  @override
  String get settingsResetTitle => 'Zresetować postęp?';

  @override
  String get settingsResetBody =>
      'Próbny reset. Wszystkie fałszywe monety, serca i gwiazdki powracają do wartości wyjściowych.';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get settingsLanguageTitle => 'Wybierz swój język';

  @override
  String get settingsLanguageSystem => 'Język urządzenia';

  @override
  String get settingsLanguageChanged => 'Język zmieniony';

  @override
  String get hintFreeUsedTitle => 'Wykorzystano bezpłatną wskazówkę';

  @override
  String get hintFreeUsedBody =>
      'Obejrzyj krótką reklamę, aby uzyskać jeszcze jedną podpowiedź na tym poziomie.';

  @override
  String get hintUnlocked => 'Podpowiedź umieszczona';

  @override
  String get boosterFreeUse => 'Bezpłatne korzystanie';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (próba)';

  @override
  String get creditsTitle => 'Kredyty';

  @override
  String get creditsErrorTitle => 'Nie udało się wczytać kredytów';

  @override
  String get creditsErrorBody =>
      'Brakuje pliku napisów końcowych lub jest on nieczytelny.';

  @override
  String get shopTitle => 'Sklep';

  @override
  String get shopTabCoins => 'Monety';

  @override
  String get shopTabBoosters => 'Dopalacze';

  @override
  String get shopTabSpecial => 'Specjalne';

  @override
  String get shopRestore => 'Przywróć zakupy';

  @override
  String get shopBadgeBest => 'NAJLEPSZA WARTOŚĆ';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => 'Monety 500';

  @override
  String get shopCoins500Sub => 'Mała torebka';

  @override
  String get shopCoins1500Title => 'Monety 1, 500';

  @override
  String get shopCoins1500Sub => 'Plus premia 200';

  @override
  String get shopCoins4000Title => 'Monety 4, 000';

  @override
  String get shopCoins4000Sub => 'Plus premia 800';

  @override
  String get shopHintsTitle => 'Wskazówki dotyczące 5';

  @override
  String get shopHintsSub => 'Odkryj kość';

  @override
  String get shopClearTitle => '3 przezroczyste wabiki';

  @override
  String get shopClearSub => 'Usuń niewłaściwe kostki';

  @override
  String get shopNoAdsTitle => 'Usuń reklamy';

  @override
  String get shopNoAdsSub => 'Graj bez przerw';

  @override
  String get shopHeartsTitle => 'Nieograniczone serca';

  @override
  String get shopHeartsSub => '7 dni ponownych prób';

  @override
  String shopPriceCoins(int coins) {
    return 'Monety $coins';
  }

  @override
  String get rewardDailyTitle => 'Codzienna nagroda';

  @override
  String get rewardDailyIntro => 'Wracaj codziennie po większą nagrodę.';

  @override
  String rewardDayTitle(int day) {
    return 'Nagroda za dzień $day';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Zgłoś $amount';
  }

  @override
  String get rewardComeBack => 'Wróć jutro';

  @override
  String rewardDay(int day) {
    return 'Dzień $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Twierdzono, że dzień $day';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Dzień $day, dzisiaj monety $amount';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Dzień $day, zablokowany';
  }

  @override
  String get gameLeaveTitle => 'Opuścić poziom?';

  @override
  String get gameLeaveBody => 'Twoje postępy na tym poziomie zostaną utracone.';

  @override
  String get gameLeaveConfirm => 'Wyjdź';

  @override
  String get gameRestartTitle => 'Uruchom ponownie poziom?';

  @override
  String get gameRestartBody =>
      'Stracisz serce. (Mock: żadne serce nie jest wyczerpane.)';

  @override
  String get gameRestartConfirm => 'Uruchom ponownie';

  @override
  String get gameRestartTooltip => 'Poziom ponownego uruchomienia';

  @override
  String get gameMovesCaption => 'RUSZA SIĘ';

  @override
  String gameMovesLeft(int count) {
    return '$count porusza się w lewo';
  }

  @override
  String get gameUnlimitedMoves => 'Nieograniczone ruchy';

  @override
  String gameHeartsLeft(int count, int max) {
    return 'Pozostało serce $count z $max';
  }

  @override
  String get gameUnlimitedHearts => 'Nieograniczone serca';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Odblokowuje się na poziomie $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return 'Używany $booster';
  }

  @override
  String get gameHintTakeBack => 'Weź tę kostkę z powrotem';

  @override
  String get gameTutorialPlace =>
      'Stuknij kość, a następnie pustą komórkę, aby ją umieścić.';

  @override
  String get gameTutorialBoosters =>
      'Zablokowany? Dopalacze pomogą Ci wyjść z zakrętu.';

  @override
  String get boosterHint => 'Wskazówka';

  @override
  String get boosterUndo => 'Cofnij';

  @override
  String get boosterClearDecoys => 'Wyczyść wabiki';

  @override
  String get boosterReveal => 'Ujawnij';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Poziom ukończony!';

  @override
  String get dialogLoseTitle => 'Brak ruchów';

  @override
  String get dialogNoHeartsTitle => 'Poza sercami';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Nie ma już $booster';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Nie masz już $booster.';
  }

  @override
  String get winMoves => 'RUSZA SIĘ';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Następny poziom';

  @override
  String winNextLevelSemantics(int level) {
    return 'Następny poziom, poziom $level';
  }

  @override
  String get winDoubleCoins => 'Monety x2 · Ad';

  @override
  String get winDoubleCoinsSemantics => 'Podwójne monety z nagrodzoną reklamą';

  @override
  String get winReplay => 'Odtwórz ponownie';

  @override
  String get loseRetry => 'Spróbuj ponownie · Serce 1';

  @override
  String get loseExtraMoves => '+3 porusza · Obejrzyj reklamę';

  @override
  String get loseExtraMovesSemantics =>
      'Zdobądź trzy dodatkowe ruchy dzięki reklamie z nagrodą';

  @override
  String get buttonWatchAdPlusOne => 'Obejrzyj reklamę · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Kup · Monety $coins';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Następne serce w $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Uzupełnij · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Następne serce w 12:00';

  @override
  String get rejectLocked => 'Ta kostka jest zamknięta';

  @override
  String get rejectNoDice => 'Nie ma już kości o tej wartości';

  @override
  String get rejectNoMoves => 'Nie ma już żadnych ruchów';

  @override
  String get rejectNothingToUndo => 'Nic do cofnięcia';

  @override
  String get rejectNoDecoys => 'Żadnych wabików do usunięcia';

  @override
  String get rejectAllCluesVisible => 'Wszystkie wskazówki są widoczne';

  @override
  String get rejectNoHint => 'Brak podpowiedzi';

  @override
  String get rejectHintDie => 'Kość podpowiedzi pozostaje tam, gdzie jest';

  @override
  String get toastAdNotConnected =>
      'Przepływ reklam nie jest jeszcze połączony';

  @override
  String get toastShopNotConnected => 'Sklep nie jest jeszcze podłączony';

  @override
  String get toastStoreNotConnected => 'Sklep nie jest jeszcze podłączony';

  @override
  String get toastPurchaseNotConnected =>
      'Przepływ zakupów nie jest jeszcze połączony';

  @override
  String get toastRatingNotConnected =>
      'Ocena sklepu nie jest jeszcze połączona';

  @override
  String get toastMockReset => 'Próbny reset postępu';

  @override
  String dieNormal(int value) {
    return 'Die $value';
  }

  @override
  String dieLocked(int value) {
    return 'Matryca $value, zamknięta';
  }

  @override
  String dieDecoy(int value) {
    return 'Matryca wabika $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Matryca $value, zużyta';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Die $value, $count po lewej stronie';
  }

  @override
  String trayDieReusable(int value) {
    return 'Matryca $value, wielokrotnego użytku';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Wiersz $row, kolumna $column, pusta';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Rząd $row, kolumna $column, matryca $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Rząd $row, kolumna $column, matryca $value, zablokowana';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Wiersz $row, cel $target, bieżący $current, niedopasowany';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Rząd $row, cel $target, bieżący $current, dopasowany';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Wiersz $row, cel $target, bieżący $current, powyżej celu';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Rząd $row, cel $target, bieżący $current, poniżej celu';
  }

  @override
  String clueRowHidden(int row) {
    return 'Wiersz $row, ukryta wskazówka';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Kolumna $column, docelowa $target, bieżąca $current, niedopasowana';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Kolumna $column, docelowa $target, bieżąca $current, dopasowana';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Kolumna $column, cel $target, aktualny $current, powyżej celu';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Kolumna $column, cel $target, bieżący $current, poniżej celu';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Kolumna $column, ukryta wskazówka';
  }

  @override
  String starsSemantics(int value, int max) {
    return 'Gwiazdy $value z $max';
  }

  @override
  String coinsSemantics(int value) {
    return 'Monety $value';
  }

  @override
  String get addCoins => 'Dodaj monety';

  @override
  String get closeDialog => 'Zamknij okno dialogowe';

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
