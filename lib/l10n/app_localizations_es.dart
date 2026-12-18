// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'dadosdoku';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonYes => 'si';

  @override
  String get commonReset => 'Reiniciar';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonBack => 'Atrás';

  @override
  String get commonHome => 'Inicio';

  @override
  String get commonNext => 'Siguiente';

  @override
  String get commonGotIt => 'Lo tengo';

  @override
  String get commonLoading => 'Cargando';

  @override
  String get commonWatchAd => 'Ver anuncio';

  @override
  String get commonAdPlaying =>
      'El anuncio no está conectado en esta compilación.';

  @override
  String get commonNotNow => 'Ahora no';

  @override
  String commonLevelTitle(int level) {
    return 'Nivel $level';
  }

  @override
  String get homePlay => 'JUGAR';

  @override
  String get homeReward => 'recompensa';

  @override
  String get homeShop => 'Tienda';

  @override
  String get homeNoAds => 'Sin anuncios';

  @override
  String get homeSettings => 'Configuración';

  @override
  String homeNextHeartIn(String time) {
    return 'Siguiente corazón en $time';
  }

  @override
  String get homeExitHint => 'Presione Atrás nuevamente para salir.';

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get settingsMusic => 'musica';

  @override
  String get settingsSfx => 'Efectos de sonido';

  @override
  String get settingsHaptics => 'hápticos';

  @override
  String get settingsHapticsSub => 'Vibrar en grifos y fósforos.';

  @override
  String get settingsReduceMotion => 'Reducir el movimiento';

  @override
  String get settingsReduceMotionSub =>
      'Saltar animaciones de entrada a la página';

  @override
  String get settingsRestore => 'Restaurar compras';

  @override
  String get settingsPrivacy => 'Política de privacidad';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Privacidad';

  @override
  String get settingsPrivacyBody =>
      'Texto de política simulado. La página de política real se agrega en un paso posterior.';

  @override
  String get settingsTerms => 'Términos de servicio';

  @override
  String get settingsTermsTitle => 'Términos';

  @override
  String get settingsTermsBody =>
      'Texto de términos simulados. La página de términos reales se agrega en un paso posterior.';

  @override
  String get settingsRate => 'Califica el juego';

  @override
  String get settingsResetProgress => 'Restablecer progreso';

  @override
  String get settingsResetTitle => '¿Reiniciar el progreso?';

  @override
  String get settingsResetBody =>
      'Reinicio simulado. Todas las monedas, corazones y estrellas simuladas vuelven a sus valores iniciales.';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageTitle => 'Elige tu idioma';

  @override
  String get settingsLanguageSystem => 'Idioma del dispositivo';

  @override
  String get settingsLanguageChanged => 'Idioma cambiado';

  @override
  String get hintFreeUsedTitle => 'Pista gratuita utilizada';

  @override
  String get hintFreeUsedBody =>
      'Mire un anuncio breve para obtener una pista más sobre este nivel.';

  @override
  String get hintUnlocked => 'Pista colocada';

  @override
  String get boosterFreeUse => 'Uso gratuito';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (simulado)';

  @override
  String get creditsTitle => 'Créditos';

  @override
  String get creditsErrorTitle => 'No se pudieron cargar créditos';

  @override
  String get creditsErrorBody => 'El archivo de créditos falta o es ilegible.';

  @override
  String get shopTitle => 'Tienda';

  @override
  String get shopTabCoins => 'monedas';

  @override
  String get shopTabBoosters => 'Impulsores';

  @override
  String get shopTabSpecial => 'Especial';

  @override
  String get shopRestore => 'Restaurar compras';

  @override
  String get shopBadgeBest => 'MEJOR VALOR';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => 'Monedas 500';

  @override
  String get shopCoins500Sub => 'una pequeña bolsa';

  @override
  String get shopCoins1500Title => 'Monedas 1, 500';

  @override
  String get shopCoins1500Sub => 'Más bonificación 200';

  @override
  String get shopCoins4000Title => 'Monedas 4, 000';

  @override
  String get shopCoins4000Sub => 'Más bonificación 800';

  @override
  String get shopHintsTitle => 'Consejos 5';

  @override
  String get shopHintsSub => 'revelar un dado';

  @override
  String get shopClearTitle => 'Señuelos transparentes 3';

  @override
  String get shopClearSub => 'Quitar dados incorrectos';

  @override
  String get shopNoAdsTitle => 'Quitar anuncios';

  @override
  String get shopNoAdsSub => 'Juega sin descansos';

  @override
  String get shopHeartsTitle => 'corazones ilimitados';

  @override
  String get shopHeartsSub => '7 días de reintentos';

  @override
  String shopPriceCoins(int coins) {
    return 'Monedas $coins';
  }

  @override
  String get rewardDailyTitle => 'Recompensa diaria';

  @override
  String get rewardDailyIntro =>
      'Vuelve todos los días para obtener una recompensa mayor.';

  @override
  String rewardDayTitle(int day) {
    return 'Recompensa del día $day';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Reclamar $amount';
  }

  @override
  String get rewardComeBack => 'Vuelve mañana';

  @override
  String rewardDay(int day) {
    return 'Día $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Día $day, reclamado';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Día $day, hoy, monedas $amount';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Día $day, bloqueado';
  }

  @override
  String get gameLeaveTitle => '¿Dejar nivel?';

  @override
  String get gameLeaveBody => 'Tu progreso en este nivel se perderá.';

  @override
  String get gameLeaveConfirm => 'salir';

  @override
  String get gameRestartTitle => '¿Reiniciar nivel?';

  @override
  String get gameRestartBody =>
      'Perderás un corazón. (Simulacro: no se gasta ningún corazón).';

  @override
  String get gameRestartConfirm => 'Reiniciar';

  @override
  String get gameRestartTooltip => 'Reiniciar nivel';

  @override
  String get gameMovesCaption => 'SE MUEVE';

  @override
  String gameMovesLeft(int count) {
    return '$count se mueve hacia la izquierda';
  }

  @override
  String get gameUnlimitedMoves => 'Movimientos ilimitados';

  @override
  String gameHeartsLeft(int count, int max) {
    return 'Quedan corazones $count de $max';
  }

  @override
  String get gameUnlimitedHearts => 'corazones ilimitados';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Se desbloquea en el nivel $level.';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster usado';
  }

  @override
  String get gameHintTakeBack => 'Retira este dado';

  @override
  String get gameTutorialPlace =>
      'Toca un dado y luego una celda vacía para colocarlo.';

  @override
  String get gameTutorialBoosters =>
      '¿Atascado? Los refuerzos te ayudan a salir de una esquina.';

  @override
  String get boosterHint => 'pista';

  @override
  String get boosterUndo => 'Deshacer';

  @override
  String get boosterClearDecoys => 'Señuelos claros';

  @override
  String get boosterReveal => 'revelar';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => '¡Nivel completo!';

  @override
  String get dialogLoseTitle => 'Sin movimientos';

  @override
  String get dialogNoHeartsTitle => 'fuera de corazones';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'No queda ningún $booster';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'No te queda ningún $booster.';
  }

  @override
  String get winMoves => 'SE MUEVE';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Siguiente nivel';

  @override
  String winNextLevelSemantics(int level) {
    return 'Siguiente nivel, nivel $level';
  }

  @override
  String get winDoubleCoins => 'Monedas x2 · Anuncio';

  @override
  String get winDoubleCoinsSemantics =>
      'Monedas dobles con un anuncio recompensado';

  @override
  String get winReplay => 'Reproducir';

  @override
  String get loseRetry => 'Reintentar · Corazón 1';

  @override
  String get loseExtraMoves => '+3 se mueve · Ver anuncio';

  @override
  String get loseExtraMovesSemantics =>
      'Consigue tres movimientos extra con un anuncio recompensado';

  @override
  String get buttonWatchAdPlusOne => 'Ver anuncio · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Comprar · Monedas $coins';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Siguiente corazón en $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Recarga · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Siguiente corazón en 12:00';

  @override
  String get rejectLocked => 'ese dado esta bloqueado';

  @override
  String get rejectNoDice => 'No quedan dados de ese valor';

  @override
  String get rejectNoMoves => 'No quedan movimientos';

  @override
  String get rejectNothingToUndo => 'Nada que deshacer';

  @override
  String get rejectNoDecoys => 'No hay señuelos que limpiar';

  @override
  String get rejectAllCluesVisible => 'Todas las pistas son visibles.';

  @override
  String get rejectNoHint => 'No hay pistas disponibles';

  @override
  String get rejectHintDie => 'Un dado de pista se queda donde está.';

  @override
  String get toastAdNotConnected =>
      'El flujo de anuncios aún no está conectado';

  @override
  String get toastShopNotConnected => 'Tienda aún no conectada';

  @override
  String get toastStoreNotConnected => 'Tienda aún no conectada';

  @override
  String get toastPurchaseNotConnected => 'Flujo de compra aún no conectado';

  @override
  String get toastRatingNotConnected =>
      'La calificación de la tienda aún no está conectada';

  @override
  String get toastMockReset => 'Restablecimiento del progreso simulado';

  @override
  String dieNormal(int value) {
    return 'Troquel $value';
  }

  @override
  String dieLocked(int value) {
    return 'Troquel $value, bloqueado';
  }

  @override
  String dieDecoy(int value) {
    return 'Troquel señuelo $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Troquel $value, agotado';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Matriz $value, $count izquierda';
  }

  @override
  String trayDieReusable(int value) {
    return 'Matriz $value, reutilizable';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Fila $row, columna $column, vacía';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Fila $row, columna $column, matriz $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Fila $row, columna $column, troquel $value, bloqueado';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Fila $row, objetivo $target, $current actual, no coincidente';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Fila $row, objetivo $target, $current actual, coincidente';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Fila $row, objetivo $target, actual $current, sobre objetivo';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Fila $row, objetivo $target, actual $current, por debajo del objetivo';
  }

  @override
  String clueRowHidden(int row) {
    return 'Fila $row, pista oculta';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Columna $column, objetivo $target, $current actual, no coincidente';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Columna $column, objetivo $target, $current actual, coincidente';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Columna $column, objetivo $target, actual $current, sobre objetivo';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Columna $column, objetivo $target, actual $current, por debajo del objetivo';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Columna $column, pista oculta';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value de estrellas $max';
  }

  @override
  String coinsSemantics(int value) {
    return 'Monedas $value';
  }

  @override
  String get addCoins => 'Agregar monedas';

  @override
  String get closeDialog => 'Cerrar diálogo';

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
