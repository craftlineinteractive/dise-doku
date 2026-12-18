// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Finnish (`fi`).
class AppLocalizationsFi extends AppLocalizations {
  AppLocalizationsFi([String locale = 'fi']) : super(locale);

  @override
  String get appTitle => 'DiceDoku';

  @override
  String get commonCancel => 'Peruuta';

  @override
  String get commonClose => 'Sulje';

  @override
  String get commonYes => 'Kyllä';

  @override
  String get commonReset => 'Nollaa';

  @override
  String get commonRetry => 'Yritä uudelleen';

  @override
  String get commonBack => 'Takaisin';

  @override
  String get commonHome => 'Kotiin';

  @override
  String get commonNext => 'Seuraavaksi';

  @override
  String get commonGotIt => 'Selvä';

  @override
  String get commonLoading => 'Ladataan';

  @override
  String get commonWatchAd => 'Katso mainos';

  @override
  String get commonAdPlaying =>
      'Mainosta ei ole yhdistetty tähän koontiversioon';

  @override
  String get commonNotNow => 'Ei nyt';

  @override
  String commonLevelTitle(int level) {
    return 'Taso $level';
  }

  @override
  String get homePlay => 'PELAA';

  @override
  String get homeReward => 'Palkkio';

  @override
  String get homeShop => 'Kauppa';

  @override
  String get homeNoAds => 'Ei mainoksia';

  @override
  String get homeSettings => 'Asetukset';

  @override
  String homeNextHeartIn(String time) {
    return 'Seuraava sydän $time:ssä';
  }

  @override
  String get homeExitHint => 'Poistu painamalla takaisin';

  @override
  String get settingsTitle => 'Asetukset';

  @override
  String get settingsMusic => 'Musiikki';

  @override
  String get settingsSfx => 'Äänitehosteet';

  @override
  String get settingsHaptics => 'Haptiikka';

  @override
  String get settingsHapticsSub => 'Värinä hanoissa ja tulitikkuissa';

  @override
  String get settingsReduceMotion => 'Vähennä liikettä';

  @override
  String get settingsReduceMotionSub => 'Ohita sivun sisäänkäyntianimaatiot';

  @override
  String get settingsRestore => 'Palauta ostokset';

  @override
  String get settingsPrivacy => 'Tietosuojakäytäntö';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Yksityisyys';

  @override
  String get settingsPrivacyBody =>
      'Valhe politiikkateksti. Todellinen käytäntösivu lisätään myöhemmässä vaiheessa.';

  @override
  String get settingsTerms => 'Palveluehdot';

  @override
  String get settingsTermsTitle => 'Ehdot';

  @override
  String get settingsTermsBody =>
      'Pilatermiteksti. Oikeat ehdot -sivu lisätään myöhemmässä vaiheessa.';

  @override
  String get settingsRate => 'Arvioi peli';

  @override
  String get settingsResetProgress => 'Nollaa edistyminen';

  @override
  String get settingsResetTitle => 'Nollataanko edistyminen?';

  @override
  String get settingsResetBody =>
      'Mock reset. Kaikki valekolikot, sydämet ja tähdet palaavat alkuarvoihinsa.';

  @override
  String get settingsLanguage => 'Kieli';

  @override
  String get settingsLanguageTitle => 'Valitse kieli';

  @override
  String get settingsLanguageSystem => 'Laitteen kieli';

  @override
  String get settingsLanguageChanged => 'Kieli muuttunut';

  @override
  String get hintFreeUsedTitle => 'Ilmainen vihje käytetty';

  @override
  String get hintFreeUsedBody =>
      'Katso lyhyt mainos saadaksesi vielä yhden vihjeen tälle tasolle.';

  @override
  String get hintUnlocked => 'Vihje laitettu';

  @override
  String get boosterFreeUse => 'Ilmainen käyttö';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (pila)';

  @override
  String get creditsTitle => 'Krediitit';

  @override
  String get creditsErrorTitle => 'Krediittejä ei voitu ladata';

  @override
  String get creditsErrorBody =>
      'Tekijätiedosto puuttuu tai sitä ei voi lukea.';

  @override
  String get shopTitle => 'Kauppa';

  @override
  String get shopTabCoins => 'Kolikot';

  @override
  String get shopTabBoosters => 'Boosterit';

  @override
  String get shopTabSpecial => 'Erityinen';

  @override
  String get shopRestore => 'Palauta ostokset';

  @override
  String get shopBadgeBest => 'PARAS ARVO';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => '500 kolikot';

  @override
  String get shopCoins500Sub => 'Pieni pussi';

  @override
  String get shopCoins1500Title => '1,500 kolikot';

  @override
  String get shopCoins1500Sub => 'Plus 200 bonus';

  @override
  String get shopCoins4000Title => '4,000 kolikot';

  @override
  String get shopCoins4000Sub => 'Plus 800 bonus';

  @override
  String get shopHintsTitle => '5 vihjeitä';

  @override
  String get shopHintsSub => 'Paljasta kuoppa';

  @override
  String get shopClearTitle => '3 kirkkaat houkuttimet';

  @override
  String get shopClearSub => 'Poista väärät nopat';

  @override
  String get shopNoAdsTitle => 'Poista mainoksia';

  @override
  String get shopNoAdsSub => 'Pelaa ilman taukoja';

  @override
  String get shopHeartsTitle => 'Rajattomasti sydämiä';

  @override
  String get shopHeartsSub => '7 päivän uudelleenyrityksiä';

  @override
  String shopPriceCoins(int coins) {
    return '$coins kolikot';
  }

  @override
  String get rewardDailyTitle => 'Päivittäinen palkinto';

  @override
  String get rewardDailyIntro =>
      'Tule takaisin joka päivä saadaksesi isomman palkinnon.';

  @override
  String rewardDayTitle(int day) {
    return 'Päivän $day palkinto';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Vaatii $amount';
  }

  @override
  String get rewardComeBack => 'Tule takaisin huomenna';

  @override
  String rewardDay(int day) {
    return 'Päivä $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Päivä $day, väitetty';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Päivä $day, tänään $amount kolikot';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Päivä $day, lukittu';
  }

  @override
  String get gameLeaveTitle => 'Poistua tasolta?';

  @override
  String get gameLeaveBody => 'Edistymisesi tällä tasolla menetetään.';

  @override
  String get gameLeaveConfirm => 'Lähde';

  @override
  String get gameRestartTitle => 'Aloita taso uudelleen?';

  @override
  String get gameRestartBody => 'Menetät sydämen. (pilkka: sydäntä ei kuluta.)';

  @override
  String get gameRestartConfirm => 'Käynnistä uudelleen';

  @override
  String get gameRestartTooltip => 'Käynnistä taso uudelleen';

  @override
  String get gameMovesCaption => 'LIIKKUVAT';

  @override
  String gameMovesLeft(int count) {
    return '$count liikkuu vasemmalle';
  }

  @override
  String get gameUnlimitedMoves => 'Rajoittamattomat liikkeet';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count ja $max sydämet jäljellä';
  }

  @override
  String get gameUnlimitedHearts => 'Rajattomasti sydämiä';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Avautuu tasolla $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster käytetty';
  }

  @override
  String get gameHintTakeBack => 'Ota tämä kuoppa takaisin';

  @override
  String get gameTutorialPlace =>
      'Aseta se napauttamalla noppia ja sitten tyhjää solua.';

  @override
  String get gameTutorialBoosters =>
      'Jumissa? Boosterit auttavat sinua ulos nurkasta.';

  @override
  String get boosterHint => 'Vihje';

  @override
  String get boosterUndo => 'Kumoa';

  @override
  String get boosterClearDecoys => 'Selkeät houkutusaineet';

  @override
  String get boosterReveal => 'Paljasta';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Taso valmis!';

  @override
  String get dialogLoseTitle => 'Liikkeet loppu';

  @override
  String get dialogNoHeartsTitle => 'Poissa sydämestä';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Ei $booster jäljellä';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Sinulla ei ole $booster:ää jäljellä.';
  }

  @override
  String get winMoves => 'LIIKKUVAT';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Seuraava taso';

  @override
  String winNextLevelSemantics(int level) {
    return 'Seuraava taso, taso $level';
  }

  @override
  String get winDoubleCoins => 'x2 kolikot · Mainos';

  @override
  String get winDoubleCoinsSemantics =>
      'Tuplakolikot palkitsevalla mainoksella';

  @override
  String get winReplay => 'Toista';

  @override
  String get loseRetry => 'Yritä uudelleen · 1 sydän';

  @override
  String get loseExtraMoves => '+3 liikkuu · Katso mainos';

  @override
  String get loseExtraMovesSemantics =>
      'Saat kolme ylimääräistä liikettä palkitsevalla mainoksella';

  @override
  String get buttonWatchAdPlusOne => 'Katso mainos · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Osta · $coins kolikoita';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Seuraava sydän $time:ssä';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Täyttö · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Seuraava sydän 12:ssä:00';

  @override
  String get rejectLocked => 'Se kuoppi on lukittu';

  @override
  String get rejectNoDice => 'Ei sen arvoista noppaa jäljellä';

  @override
  String get rejectNoMoves => 'Ei liikettä jäljellä';

  @override
  String get rejectNothingToUndo => 'Ei mitään peruttavaa';

  @override
  String get rejectNoDecoys => 'Ei puhdistettavia houkutuksia';

  @override
  String get rejectAllCluesVisible => 'Kaikki vihjeet näkyvät';

  @override
  String get rejectNoHint => 'Vihjeitä ei ole saatavilla';

  @override
  String get rejectHintDie => 'Vihjekuppi pysyy paikallaan';

  @override
  String get toastAdNotConnected => 'Mainosvirtaa ei ole vielä yhdistetty';

  @override
  String get toastShopNotConnected => 'Kauppaa ei ole vielä yhdistetty';

  @override
  String get toastStoreNotConnected => 'Kauppaa ei ole vielä yhdistetty';

  @override
  String get toastPurchaseNotConnected => 'Ostovirtaa ei ole vielä yhdistetty';

  @override
  String get toastRatingNotConnected =>
      'Kaupan luokitusta ei ole vielä yhdistetty';

  @override
  String get toastMockReset => 'Näytelmän edistymisen nollaus';

  @override
  String dieNormal(int value) {
    return 'Die $value';
  }

  @override
  String dieLocked(int value) {
    return 'Die $value, lukittu';
  }

  @override
  String dieDecoy(int value) {
    return 'Houkuttelija $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Die $value, käytetty';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Die $value, $count vasemmalla';
  }

  @override
  String trayDieReusable(int value) {
    return 'Die $value, uudelleenkäytettävä';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Rivi $row, sarake $column, tyhjä';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Rivi $row, sarake $column, muotti $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Rivi $row, sarake $column, muotti $value, lukittu';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Rivi $row, kohde $target, nykyinen $current, ei täsmää';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Rivi $row, kohde $target, nykyinen $current, osuma';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Rivi $row, kohde $target, nykyinen $current, yli kohteen';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Rivi $row, kohde $target, nykyinen $current, tavoitteen alapuolella';
  }

  @override
  String clueRowHidden(int row) {
    return 'Rivi $row, piilotettu vihje';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Sarake $column, kohde $target, nykyinen $current, ei täsmää';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Sarake $column, kohde $target, nykyinen $current, yhteensopiva';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Sarake $column, kohde $target, nykyinen $current, yli tavoitteen';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Sarake $column, kohde $target, nykyinen $current, tavoitteen alapuolella';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Pylväs $column, piilotettu vihje';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value $max-tähdistä';
  }

  @override
  String coinsSemantics(int value) {
    return '$value kolikot';
  }

  @override
  String get addCoins => 'Lisää kolikoita';

  @override
  String get closeDialog => 'Sulje valintaikkuna';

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
