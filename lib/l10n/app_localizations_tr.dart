// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'ZarDoku';

  @override
  String get commonCancel => 'İptal';

  @override
  String get commonClose => 'Kapat';

  @override
  String get commonYes => 'Evet';

  @override
  String get commonReset => 'Sıfırla';

  @override
  String get commonRetry => 'Yeniden dene';

  @override
  String get commonBack => 'Geri';

  @override
  String get commonHome => 'Ana Sayfa';

  @override
  String get commonNext => 'Sonraki';

  @override
  String get commonGotIt => 'Anladım';

  @override
  String get commonLoading => 'Yükleniyor';

  @override
  String get commonWatchAd => 'Reklamı izle';

  @override
  String get commonAdPlaying => 'Bu yapıya reklam bağlı değil';

  @override
  String get commonNotNow => 'Şimdi değil';

  @override
  String commonLevelTitle(int level) {
    return 'Düzey $level';
  }

  @override
  String get homePlay => 'OYNA';

  @override
  String get homeReward => 'Ödül';

  @override
  String get homeShop => 'Mağaza';

  @override
  String get homeNoAds => 'Reklam yok';

  @override
  String get homeSettings => 'Ayarlar';

  @override
  String homeNextHeartIn(String time) {
    return '$time\'teki sonraki kalp';
  }

  @override
  String get homeExitHint => 'Çıkmak için tekrar geri tuşuna basın';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsMusic => 'Müzik';

  @override
  String get settingsSfx => 'Ses efektleri';

  @override
  String get settingsHaptics => 'Dokunsal';

  @override
  String get settingsHapticsSub => 'Musluklarda ve eşleşmelerde titreşim';

  @override
  String get settingsReduceMotion => 'Hareketi azalt';

  @override
  String get settingsReduceMotionSub => 'Sayfa giriş animasyonlarını atla';

  @override
  String get settingsRestore => 'Satın alınanları geri yükle';

  @override
  String get settingsPrivacy => 'Gizlilik politikası';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Gizlilik';

  @override
  String get settingsPrivacyBody =>
      'Sahte politika metni. Gerçek politika sayfası daha sonraki bir adımda eklenir.';

  @override
  String get settingsTerms => 'Hizmet şartları';

  @override
  String get settingsTermsTitle => 'Şartlar';

  @override
  String get settingsTermsBody =>
      'Sahte terimler metni. Gerçek terimler sayfası daha sonraki bir adımda eklenir.';

  @override
  String get settingsRate => 'Oyunu derecelendir';

  @override
  String get settingsResetProgress => 'İlerlemeyi sıfırla';

  @override
  String get settingsResetTitle => 'İlerleme sıfırlansın mı?';

  @override
  String get settingsResetBody =>
      'Sahte sıfırlama. Tüm sahte paralar, kalpler ve yıldızlar başlangıç ​​değerlerine döner.';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsLanguageTitle => 'Dilinizi seçin';

  @override
  String get settingsLanguageSystem => 'Cihaz dili';

  @override
  String get settingsLanguageChanged => 'Dil değiştirildi';

  @override
  String get hintFreeUsedTitle => 'Ücretsiz ipucu kullanıldı';

  @override
  String get hintFreeUsedBody =>
      'Bu seviyeye dair bir ipucu daha almak için kısa reklamı izleyin.';

  @override
  String get hintUnlocked => 'İpucu yerleştirildi';

  @override
  String get boosterFreeUse => 'Ücretsiz kullanım';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (sahte)';

  @override
  String get creditsTitle => 'Kredi';

  @override
  String get creditsErrorTitle => 'Kredi yüklenemedi';

  @override
  String get creditsErrorBody => 'Kredi dosyası eksik veya okunamıyor.';

  @override
  String get shopTitle => 'Mağaza';

  @override
  String get shopTabCoins => 'Paralar';

  @override
  String get shopTabBoosters => 'Güçlendiriciler';

  @override
  String get shopTabSpecial => 'Özel';

  @override
  String get shopRestore => 'Satın alınanları geri yükle';

  @override
  String get shopBadgeBest => 'EN İYİ DEĞER';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => '500 paraları';

  @override
  String get shopCoins500Sub => 'Küçük bir kese';

  @override
  String get shopCoins1500Title => '1,500 paraları';

  @override
  String get shopCoins1500Sub => 'Artı 200 bonusu';

  @override
  String get shopCoins4000Title => '4,000 paraları';

  @override
  String get shopCoins4000Sub => 'Artı 800 bonusu';

  @override
  String get shopHintsTitle => '5 ipuçları';

  @override
  String get shopHintsSub => 'Bir zarı ortaya çıkar';

  @override
  String get shopClearTitle => '3 tuzakları temizle';

  @override
  String get shopClearSub => 'Yanlış zarları kaldır';

  @override
  String get shopNoAdsTitle => 'Reklamları kaldır';

  @override
  String get shopNoAdsSub => 'Mola vermeden oynayın';

  @override
  String get shopHeartsTitle => 'Sınırsız kalp';

  @override
  String get shopHeartsSub => '7 gün yeniden deneme sayısı';

  @override
  String shopPriceCoins(int coins) {
    return '$coins paraları';
  }

  @override
  String get rewardDailyTitle => 'Günlük ödül';

  @override
  String get rewardDailyIntro => 'Daha büyük bir ödül için her gün geri gelin.';

  @override
  String rewardDayTitle(int day) {
    return 'Gün $day ödülü';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return '$amount\'i talep edin';
  }

  @override
  String get rewardComeBack => 'yarın geri gel';

  @override
  String rewardDay(int day) {
    return 'Gün $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Gün $day, talep edildi';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Gün $day, bugün, $amount paraları';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Gün $day, kilitli';
  }

  @override
  String get gameLeaveTitle => 'Seviyeden ayrılmak mı istiyorsunuz?';

  @override
  String get gameLeaveBody => 'Bu seviyedeki ilerlemeniz kaybolacak.';

  @override
  String get gameLeaveConfirm => 'Ayrıl';

  @override
  String get gameRestartTitle => 'Seviye yeniden başlatılsın mı?';

  @override
  String get gameRestartBody =>
      'Bir kalbini kaybedeceksin. (Sahte: hiçbir kalp harcanmaz.)';

  @override
  String get gameRestartConfirm => 'Yeniden başlat';

  @override
  String get gameRestartTooltip => 'Seviyeyi yeniden başlat';

  @override
  String get gameMovesCaption => 'HAREKETLER';

  @override
  String gameMovesLeft(int count) {
    return '$count sola hareket eder';
  }

  @override
  String get gameUnlimitedMoves => 'Sınırsız hamle';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$max kalplerinden $count kaldı';
  }

  @override
  String get gameUnlimitedHearts => 'Sınırsız kalp';

  @override
  String gameUnlocksAtLevel(int level) {
    return '$level seviyesinde kilidi açılır';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster kullanılmış';
  }

  @override
  String get gameHintTakeBack => 'Bu ölümü geri al';

  @override
  String get gameTutorialPlace =>
      'Bir kalıba, ardından yerleştirmek için boş bir hücreye dokunun.';

  @override
  String get gameTutorialBoosters =>
      'Sıkışmak? Güçlendiriciler köşeden çıkmanıza yardımcı olur.';

  @override
  String get boosterHint => 'İpucu';

  @override
  String get boosterUndo => 'Geri al';

  @override
  String get boosterClearDecoys => 'Tuzakları Temizle';

  @override
  String get boosterReveal => 'Açıkla';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Seviye tamamlandı!';

  @override
  String get dialogLoseTitle => 'Hareket dışı';

  @override
  String get dialogNoHeartsTitle => 'kalplerin dışında';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return '$booster kalmadı';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return '$booster\'iniz kalmadı.';
  }

  @override
  String get winMoves => 'HAREKETLER';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Sonraki seviye';

  @override
  String winNextLevelSemantics(int level) {
    return 'Sonraki seviye, seviye $level';
  }

  @override
  String get winDoubleCoins => 'x2 paraları · Reklam';

  @override
  String get winDoubleCoinsSemantics => 'Ödüllü reklamla parayı ikiye katlayın';

  @override
  String get winReplay => 'Tekrar oynat';

  @override
  String get loseRetry => 'Yeniden dene · 1 kalp';

  @override
  String get loseExtraMoves => '+3 hamleleri · Reklamı izle';

  @override
  String get loseExtraMovesSemantics =>
      'Ödüllü bir reklamla ekstra üç hamle kazanın';

  @override
  String get buttonWatchAdPlusOne => 'Reklamı izle · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Satın al · $coins paraları';
  }

  @override
  String noHeartsNextIn(String time) {
    return '$time\'teki sonraki kalp';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Yeniden doldurma · $cost';
  }

  @override
  String get noHeartsDefaultTimer => '12\'teki sonraki kalp:00';

  @override
  String get rejectLocked => 'O kalıp kilitli';

  @override
  String get rejectNoDice => 'Bu değerde zar kalmadı';

  @override
  String get rejectNoMoves => 'Hiçbir hamle kalmadı';

  @override
  String get rejectNothingToUndo => 'Geri alınacak bir şey yok';

  @override
  String get rejectNoDecoys => 'Temizlenecek tuzak yok';

  @override
  String get rejectAllCluesVisible => 'Tüm ipuçları görülüyor';

  @override
  String get rejectNoHint => 'İpucu mevcut değil';

  @override
  String get rejectHintDie => 'Bir ipucu kalıbı olduğu yerde kalır';

  @override
  String get toastAdNotConnected => 'Reklam akışı henüz bağlanmadı';

  @override
  String get toastShopNotConnected => 'Mağaza henüz bağlanmadı';

  @override
  String get toastStoreNotConnected => 'Mağaza henüz bağlanmadı';

  @override
  String get toastPurchaseNotConnected => 'Satın alma akışı henüz bağlanmadı';

  @override
  String get toastRatingNotConnected =>
      'Mağaza derecelendirmesi henüz bağlanmadı';

  @override
  String get toastMockReset => 'Sahte ilerlemenin sıfırlanması';

  @override
  String dieNormal(int value) {
    return 'Kalıp $value';
  }

  @override
  String dieLocked(int value) {
    return 'Kalıp $value, kilitli';
  }

  @override
  String dieDecoy(int value) {
    return 'Tuzak kalıbı $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Die $value, kullanılmış';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Kalıp $value, $count sol';
  }

  @override
  String trayDieReusable(int value) {
    return 'Kalıp $value, yeniden kullanılabilir';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Satır $row, sütun $column, boş';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Satır $row, sütun $column, kalıp $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Satır $row, sütun $column, kalıp $value, kilitli';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Satır $row, hedef $target, mevcut $current, eşleşmedi';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Satır $row, hedef $target, mevcut $current, eşleşti';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Sıra $row, hedef $target, mevcut $current, hedefin üzerinde';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Satır $row, hedef $target, mevcut $current, hedefin altında';
  }

  @override
  String clueRowHidden(int row) {
    return 'Satır $row, gizli ipucu';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return '$column sütunu, hedef $target, mevcut $current, eşleşmedi';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return '$column sütunu, hedef $target, mevcut $current, eşleşti';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return '$column sütunu, hedef $target, mevcut $current, hedefin üzerinde';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return '$column sütunu, hedef $target, mevcut $current, hedefin altında';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Sütun $column, gizli ipucu';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$max yıldızlarının $value\'i';
  }

  @override
  String coinsSemantics(int value) {
    return '$value paraları';
  }

  @override
  String get addCoins => 'Para ekle';

  @override
  String get closeDialog => 'İletişim kutusunu kapat';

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
