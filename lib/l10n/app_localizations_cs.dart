// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get appTitle => 'DiceDoku';

  @override
  String get commonCancel => 'Zrušit';

  @override
  String get commonClose => 'Zavřít';

  @override
  String get commonYes => 'Ano';

  @override
  String get commonReset => 'Resetovat';

  @override
  String get commonRetry => 'Zkuste to znovu';

  @override
  String get commonBack => 'Zpět';

  @override
  String get commonHome => 'Domů';

  @override
  String get commonNext => 'Další';

  @override
  String get commonGotIt => 'Rozumím';

  @override
  String get commonLoading => 'Načítání';

  @override
  String get commonWatchAd => 'Sledujte reklamu';

  @override
  String get commonAdPlaying => 'Reklama v tomto sestavení není připojena';

  @override
  String get commonNotNow => 'Teď ne';

  @override
  String commonLevelTitle(int level) {
    return 'Úroveň $level';
  }

  @override
  String get homePlay => 'PLAY';

  @override
  String get homeReward => 'Odměna';

  @override
  String get homeShop => 'Obchod';

  @override
  String get homeNoAds => 'Žádné reklamy';

  @override
  String get homeSettings => 'Nastavení';

  @override
  String homeNextHeartIn(String time) {
    return 'Další srdce v $time';
  }

  @override
  String get homeExitHint => 'Pro ukončení stiskněte znovu zpět';

  @override
  String get settingsTitle => 'Nastavení';

  @override
  String get settingsMusic => 'Hudba';

  @override
  String get settingsSfx => 'Zvukové efekty';

  @override
  String get settingsHaptics => 'Haptika';

  @override
  String get settingsHapticsSub => 'Vibrujte na kohoutcích a zápalkách';

  @override
  String get settingsReduceMotion => 'Snižte pohyb';

  @override
  String get settingsReduceMotionSub => 'Přeskočit animace vstupu na stránku';

  @override
  String get settingsRestore => 'Obnovit nákupy';

  @override
  String get settingsPrivacy => 'Zásady ochrany osobních údajů';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'soukromí';

  @override
  String get settingsPrivacyBody =>
      'Zesměšňovat text zásad. Stránka skutečných zásad je přidána v pozdějším kroku.';

  @override
  String get settingsTerms => 'Podmínky služby';

  @override
  String get settingsTermsTitle => 'Podmínky';

  @override
  String get settingsTermsBody =>
      'Falešný text výrazů. Stránka skutečných podmínek je přidána v pozdějším kroku.';

  @override
  String get settingsRate => 'Ohodnoťte hru';

  @override
  String get settingsResetProgress => 'Resetovat průběh';

  @override
  String get settingsResetTitle => 'Resetovat průběh?';

  @override
  String get settingsResetBody =>
      'Falešný reset. Všechny falešné mince, srdce a hvězdy se vrátí na výchozí hodnoty.';

  @override
  String get settingsLanguage => 'Jazyk';

  @override
  String get settingsLanguageTitle => 'Vyberte si jazyk';

  @override
  String get settingsLanguageSystem => 'Jazyk zařízení';

  @override
  String get settingsLanguageChanged => 'Jazyk se změnil';

  @override
  String get hintFreeUsedTitle => 'Použitá nápověda zdarma';

  @override
  String get hintFreeUsedBody =>
      'Podívejte se na krátkou reklamu a získejte další nápovědu na této úrovni.';

  @override
  String get hintUnlocked => 'Nápověda umístěna';

  @override
  String get boosterFreeUse => 'Bezplatné použití';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (napodobenina)';

  @override
  String get creditsTitle => 'Kredity';

  @override
  String get creditsErrorTitle => 'Nebylo možné načíst kredity';

  @override
  String get creditsErrorBody => 'Soubor titulků chybí nebo je nečitelný.';

  @override
  String get shopTitle => 'Obchod';

  @override
  String get shopTabCoins => 'mince';

  @override
  String get shopTabBoosters => 'Posilovače';

  @override
  String get shopTabSpecial => 'Speciální';

  @override
  String get shopRestore => 'Obnovit nákupy';

  @override
  String get shopBadgeBest => 'NEJLEPŠÍ HODNOTA';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => 'Mince 500';

  @override
  String get shopCoins500Sub => 'Malá kapsička';

  @override
  String get shopCoins1500Title => 'Mince 1,500';

  @override
  String get shopCoins1500Sub => 'Plus bonus 200';

  @override
  String get shopCoins4000Title => 'Mince 4,000';

  @override
  String get shopCoins4000Sub => 'Plus bonus 800';

  @override
  String get shopHintsTitle => '5 rady';

  @override
  String get shopHintsSub => 'Odhal kostku';

  @override
  String get shopClearTitle => '3 čiré návnady';

  @override
  String get shopClearSub => 'Odstraňte špatné kostky';

  @override
  String get shopNoAdsTitle => 'Odstraňte reklamy';

  @override
  String get shopNoAdsSub => 'Hrajte bez přestávek';

  @override
  String get shopHeartsTitle => 'Neomezené srdce';

  @override
  String get shopHeartsSub => '7 dny opakování';

  @override
  String shopPriceCoins(int coins) {
    return 'Mince $coins';
  }

  @override
  String get rewardDailyTitle => 'Denní odměna';

  @override
  String get rewardDailyIntro => 'Vraťte se každý den pro větší odměnu.';

  @override
  String rewardDayTitle(int day) {
    return 'Denní odměna $day';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Nárokujte $amount';
  }

  @override
  String get rewardComeBack => 'Vrať se zítra';

  @override
  String rewardDay(int day) {
    return 'Den $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Den $day, nárokováno';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Den $day, dnes, mince $amount';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Den $day, zamčeno';
  }

  @override
  String get gameLeaveTitle => 'Opustit úroveň?';

  @override
  String get gameLeaveBody => 'Váš postup v této úrovni bude ztracen.';

  @override
  String get gameLeaveConfirm => 'Odejít';

  @override
  String get gameRestartTitle => 'Restartovat úroveň?';

  @override
  String get gameRestartBody =>
      'Ztratíš srdce. (Smějte se: žádné srdce není utraceno.)';

  @override
  String get gameRestartConfirm => 'Restartujte';

  @override
  String get gameRestartTooltip => 'Restartujte úroveň';

  @override
  String get gameMovesCaption => 'POHYBUJE';

  @override
  String gameMovesLeft(int count) {
    return '$count se posouvá doleva';
  }

  @override
  String get gameUnlimitedMoves => 'Neomezené pohyby';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count ze $max srdcí zbývá';
  }

  @override
  String get gameUnlimitedHearts => 'Neomezené srdce';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Odemyká se na úrovni $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return 'Použité $booster';
  }

  @override
  String get gameHintTakeBack => 'Vezměte si tuto kostku zpět';

  @override
  String get gameTutorialPlace =>
      'Klepnutím na kostku a poté na prázdnou buňku ji umístěte.';

  @override
  String get gameTutorialBoosters =>
      'Zaseknutý? Posilovače vám pomohou dostat se z rohu.';

  @override
  String get boosterHint => 'Nápověda';

  @override
  String get boosterUndo => 'Vrátit zpět';

  @override
  String get boosterClearDecoys => 'Clear Decoys';

  @override
  String get boosterReveal => 'Odhalit';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Úroveň dokončena!';

  @override
  String get dialogLoseTitle => 'Bez tahů';

  @override
  String get dialogNoHeartsTitle => 'Bez srdcí';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Nezbývá žádný $booster';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Nezbývá vám žádný $booster.';
  }

  @override
  String get winMoves => 'POHYBUJE';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Další úroveň';

  @override
  String winNextLevelSemantics(int level) {
    return 'Další úroveň, úroveň $level';
  }

  @override
  String get winDoubleCoins => 'x2 mince · Ad';

  @override
  String get winDoubleCoinsSemantics => 'Dvojité mince s reklamou s odměnou';

  @override
  String get winReplay => 'Přehrát znovu';

  @override
  String get loseRetry => 'Opakovat · Srdce 1';

  @override
  String get loseExtraMoves => '+3 se pohybuje · Sledujte reklamu';

  @override
  String get loseExtraMovesSemantics =>
      'Získejte tři tahy navíc s reklamou s odměnou';

  @override
  String get buttonWatchAdPlusOne => 'Sledovat reklamu · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Koupit · mince $coins';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Další srdce v $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Náplň · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Další srdce v 12:00';

  @override
  String get rejectLocked => 'Ta kostka je zamčená';

  @override
  String get rejectNoDice => 'Nezůstaly žádné kostky této hodnoty';

  @override
  String get rejectNoMoves => 'Nezbývají žádné pohyby';

  @override
  String get rejectNothingToUndo => 'Není co vrátit';

  @override
  String get rejectNoDecoys => 'Žádné návnady k čištění';

  @override
  String get rejectAllCluesVisible => 'Všechny stopy jsou viditelné';

  @override
  String get rejectNoHint => 'Není k dispozici žádná nápověda';

  @override
  String get rejectHintDie => 'Nápovědní kostka zůstane tam, kde je';

  @override
  String get toastAdNotConnected => 'Tok reklam zatím není připojen';

  @override
  String get toastShopNotConnected => 'Obchod zatím není připojen';

  @override
  String get toastStoreNotConnected => 'Obchod zatím není připojen';

  @override
  String get toastPurchaseNotConnected => 'Nákupní tok ještě není připojen';

  @override
  String get toastRatingNotConnected =>
      'Hodnocení obchodu zatím není připojeno';

  @override
  String get toastMockReset => 'Falešný postup resetování';

  @override
  String dieNormal(int value) {
    return 'Matrice $value';
  }

  @override
  String dieLocked(int value) {
    return 'Matrice $value, uzamčena';
  }

  @override
  String dieDecoy(int value) {
    return 'Návnada $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Matrice $value, spotřebovaná';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Matice $value, $count vlevo';
  }

  @override
  String trayDieReusable(int value) {
    return 'Matrice $value, opakovaně použitelná';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Řádek $row, sloupec $column, prázdný';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Řada $row, sloupec $column, matrice $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Řada $row, sloupec $column, matrice $value, uzamčeno';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Řada $row, cíl $target, aktuální $current, neodpovídá';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Řada $row, cíl $target, aktuální $current, spárováno';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Řada $row, cíl $target, aktuální $current, přes cíl';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Řádek $row, cíl $target, aktuální $current, pod cílem';
  }

  @override
  String clueRowHidden(int row) {
    return 'Řada $row, skrytá stopa';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Sloupec $column, cíl $target, aktuální $current, neodpovídá';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Sloupec $column, cíl $target, aktuální $current, spárováno';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Sloupec $column, cíl $target, aktuální $current, přes cíl';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Sloupec $column, cíl $target, aktuální $current, pod cílem';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Sloupec $column, skrytá stopa';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value hvězd $max';
  }

  @override
  String coinsSemantics(int value) {
    return 'Mince $value';
  }

  @override
  String get addCoins => 'Přidejte mince';

  @override
  String get closeDialog => 'Zavřít dialog';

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
