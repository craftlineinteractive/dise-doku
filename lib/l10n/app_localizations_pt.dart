// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'DadosDoku';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonClose => 'Fechar';

  @override
  String get commonYes => 'Sim';

  @override
  String get commonReset => 'Redefinir';

  @override
  String get commonRetry => 'Tentar novamente';

  @override
  String get commonBack => 'Voltar';

  @override
  String get commonHome => 'Página inicial';

  @override
  String get commonNext => 'Próximo';

  @override
  String get commonGotIt => 'Entendi';

  @override
  String get commonLoading => 'Carregando';

  @override
  String get commonWatchAd => 'Assistir ao anúncio';

  @override
  String get commonAdPlaying => 'O anúncio não está conectado nesta versão';

  @override
  String get commonNotNow => 'Agora não';

  @override
  String commonLevelTitle(int level) {
    return 'Nível $level';
  }

  @override
  String get homePlay => 'JOGAR';

  @override
  String get homeReward => 'Recompensa';

  @override
  String get homeShop => 'Loja';

  @override
  String get homeNoAds => 'Sem anúncios';

  @override
  String get homeSettings => 'Configurações';

  @override
  String homeNextHeartIn(String time) {
    return 'Próximo coração em $time';
  }

  @override
  String get homeExitHint => 'Pressione voltar novamente para sair';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsMusic => 'Música';

  @override
  String get settingsSfx => 'Efeitos sonoros';

  @override
  String get settingsHaptics => 'Tátil';

  @override
  String get settingsHapticsSub => 'Vibrar em torneiras e fósforos';

  @override
  String get settingsReduceMotion => 'Reduzir o movimento';

  @override
  String get settingsReduceMotionSub => 'Pular animações de entrada de página';

  @override
  String get settingsRestore => 'Restaurar compras';

  @override
  String get settingsPrivacy => 'Política de privacidade';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Privacidade';

  @override
  String get settingsPrivacyBody =>
      'Texto simulado de política. A página de política real é adicionada posteriormente.';

  @override
  String get settingsTerms => 'Termos de serviço';

  @override
  String get settingsTermsTitle => 'Termos';

  @override
  String get settingsTermsBody =>
      'Texto de termos simulados. A página de termos reais é adicionada posteriormente.';

  @override
  String get settingsRate => 'Avalie o jogo';

  @override
  String get settingsResetProgress => 'Redefinir o progresso';

  @override
  String get settingsResetTitle => 'Redefinir o progresso?';

  @override
  String get settingsResetBody =>
      'Reinicialização simulada. Todas as moedas, corações e estrelas simuladas retornam aos valores iniciais.';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageTitle => 'Escolha seu idioma';

  @override
  String get settingsLanguageSystem => 'Idioma do dispositivo';

  @override
  String get settingsLanguageChanged => 'Idioma alterado';

  @override
  String get hintFreeUsedTitle => 'Dica gratuita usada';

  @override
  String get hintFreeUsedBody =>
      'Assista a um pequeno anúncio para obter mais uma dica nesse nível.';

  @override
  String get hintUnlocked => 'Dica colocada';

  @override
  String get boosterFreeUse => 'Uso gratuito';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (simulado)';

  @override
  String get creditsTitle => 'Créditos';

  @override
  String get creditsErrorTitle => 'Não foi possível carregar os créditos';

  @override
  String get creditsErrorBody =>
      'O arquivo de créditos está ausente ou ilegível.';

  @override
  String get shopTitle => 'Loja';

  @override
  String get shopTabCoins => 'Moedas';

  @override
  String get shopTabBoosters => 'Reforços';

  @override
  String get shopTabSpecial => 'Especial';

  @override
  String get shopRestore => 'Restaurar compras';

  @override
  String get shopBadgeBest => 'MELHOR VALOR';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => 'Moedas 500';

  @override
  String get shopCoins500Sub => 'Uma pequena bolsa';

  @override
  String get shopCoins1500Title => 'Moedas 1, 500';

  @override
  String get shopCoins1500Sub => 'Mais bônus 200';

  @override
  String get shopCoins4000Title => 'Moedas 4, 000';

  @override
  String get shopCoins4000Sub => 'Mais bônus 800';

  @override
  String get shopHintsTitle => 'Dicas 5';

  @override
  String get shopHintsSub => 'Revele um dado';

  @override
  String get shopClearTitle => '3 iscas transparentes';

  @override
  String get shopClearSub => 'Remova os dados errados';

  @override
  String get shopNoAdsTitle => 'Remover anúncios';

  @override
  String get shopNoAdsSub => 'Jogue sem pausas';

  @override
  String get shopHeartsTitle => 'Corações ilimitados';

  @override
  String get shopHeartsSub => '7 dias de novas tentativas';

  @override
  String shopPriceCoins(int coins) {
    return 'Moedas $coins';
  }

  @override
  String get rewardDailyTitle => 'Recompensa diária';

  @override
  String get rewardDailyIntro =>
      'Volte todos os dias para uma recompensa maior.';

  @override
  String rewardDayTitle(int day) {
    return 'Recompensa do dia $day';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Reivindicar $amount';
  }

  @override
  String get rewardComeBack => 'Volte amanhã';

  @override
  String rewardDay(int day) {
    return 'Dia $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Dia $day, reivindicado';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Dia $day, hoje, moedas $amount';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Dia $day, bloqueado';
  }

  @override
  String get gameLeaveTitle => 'Sair do nível?';

  @override
  String get gameLeaveBody => 'Seu progresso neste nível será perdido.';

  @override
  String get gameLeaveConfirm => 'Sair';

  @override
  String get gameRestartTitle => 'Nível de reinicialização?';

  @override
  String get gameRestartBody =>
      'Você perderá um coração. (Mock: nenhum coração está gasto.)';

  @override
  String get gameRestartConfirm => 'Reiniciar';

  @override
  String get gameRestartTooltip => 'Nível de reinicialização';

  @override
  String get gameMovesCaption => 'MOVIMENTOS';

  @override
  String gameMovesLeft(int count) {
    return '$count se move para a esquerda';
  }

  @override
  String get gameUnlimitedMoves => 'Movimentos ilimitados';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count de corações $max restantes';
  }

  @override
  String get gameUnlimitedHearts => 'Corações ilimitados';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Desbloqueia no nível $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster usado';
  }

  @override
  String get gameHintTakeBack => 'Leve esse dado de volta';

  @override
  String get gameTutorialPlace =>
      'Toque em um dado e depois em uma célula vazia para colocá-lo.';

  @override
  String get gameTutorialBoosters =>
      'Preso? Boosters ajudam você a sair de uma situação difícil.';

  @override
  String get boosterHint => 'Dica';

  @override
  String get boosterUndo => 'Desfazer';

  @override
  String get boosterClearDecoys => 'Limpar iscas';

  @override
  String get boosterReveal => 'Revelar';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Nível completo!';

  @override
  String get dialogLoseTitle => 'Fora dos movimentos';

  @override
  String get dialogNoHeartsTitle => 'Fora dos corações';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Não sobrou nenhum $booster';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Você não tem mais nenhum $booster.';
  }

  @override
  String get winMoves => 'MOVIMENTOS';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Próximo nível';

  @override
  String winNextLevelSemantics(int level) {
    return 'Próximo nível, nível $level';
  }

  @override
  String get winDoubleCoins => 'Moedas x2 · Anúncio';

  @override
  String get winDoubleCoinsSemantics => 'Moedas duplas com um anúncio premiado';

  @override
  String get winReplay => 'Repetir';

  @override
  String get loseRetry => 'Tentar novamente · Coração 1';

  @override
  String get loseExtraMoves => '+ Movimentos 3 · Assistir ao anúncio';

  @override
  String get loseExtraMovesSemantics =>
      'Obtenha três movimentos extras com um anúncio premiado';

  @override
  String get buttonWatchAdPlusOne => 'Assistir ao anúncio · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Comprar · Moedas $coins';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Próximo coração em $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Recarga · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Próximo coração em 12:00';

  @override
  String get rejectLocked => 'Esse dado está bloqueado';

  @override
  String get rejectNoDice => 'Não sobrou nenhum dado desse valor';

  @override
  String get rejectNoMoves => 'Não há movimentos restantes';

  @override
  String get rejectNothingToUndo => 'Nada para desfazer';

  @override
  String get rejectNoDecoys => 'Não há iscas para limpar';

  @override
  String get rejectAllCluesVisible => 'Todas as pistas são visíveis';

  @override
  String get rejectNoHint => 'Nenhuma dica disponível';

  @override
  String get rejectHintDie => 'Um dado de dica permanece onde está';

  @override
  String get toastAdNotConnected => 'Fluxo de anúncios ainda não conectado';

  @override
  String get toastShopNotConnected => 'Loja ainda não conectada';

  @override
  String get toastStoreNotConnected => 'Loja ainda não conectada';

  @override
  String get toastPurchaseNotConnected => 'Fluxo de compra ainda não conectado';

  @override
  String get toastRatingNotConnected =>
      'A classificação da loja ainda não está conectada';

  @override
  String get toastMockReset => 'Redefinição de progresso simulado';

  @override
  String dieNormal(int value) {
    return 'Morre $value';
  }

  @override
  String dieLocked(int value) {
    return 'Morre $value, bloqueado';
  }

  @override
  String dieDecoy(int value) {
    return 'Matriz de isca $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Morre $value, esgotado';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Morre $value, $count à esquerda';
  }

  @override
  String trayDieReusable(int value) {
    return 'Matriz $value, reutilizável';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Linha $row, coluna $column, vazia';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Linha $row, coluna $column, matriz $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Linha $row, coluna $column, matriz $value, bloqueada';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Linha $row, destino $target, $current atual, não correspondido';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Linha $row, destino $target, $current atual, correspondido';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Linha $row, alvo $target, $current atual, acima do alvo';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Linha $row, destino $target, $current atual, abaixo do destino';
  }

  @override
  String clueRowHidden(int row) {
    return 'Linha $row, pista escondida';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Coluna $column, destino $target, $current atual, não correspondido';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Coluna $column, destino $target, $current atual, correspondido';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Coluna $column, alvo $target, $current atual, acima do alvo';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Coluna $column, destino $target, $current atual, abaixo do destino';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Coluna $column, pista oculta';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value de estrelas $max';
  }

  @override
  String coinsSemantics(int value) {
    return 'Moedas $value';
  }

  @override
  String get addCoins => 'Adicionar moedas';

  @override
  String get closeDialog => 'Fechar caixa de diálogo';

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

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get appTitle => 'DadosDoku';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonClose => 'Fechar';

  @override
  String get commonYes => 'Sim';

  @override
  String get commonReset => 'Redefinir';

  @override
  String get commonRetry => 'Tentar novamente';

  @override
  String get commonBack => 'Voltar';

  @override
  String get commonHome => 'Página inicial';

  @override
  String get commonNext => 'Próximo';

  @override
  String get commonGotIt => 'Entendi';

  @override
  String get commonLoading => 'Carregando';

  @override
  String get commonWatchAd => 'Assistir ao anúncio';

  @override
  String get commonAdPlaying => 'O anúncio não está conectado nesta versão';

  @override
  String get commonNotNow => 'Agora não';

  @override
  String commonLevelTitle(int level) {
    return 'Nível $level';
  }

  @override
  String get homePlay => 'JOGAR';

  @override
  String get homeReward => 'Recompensa';

  @override
  String get homeShop => 'Loja';

  @override
  String get homeNoAds => 'Sem anúncios';

  @override
  String get homeSettings => 'Configurações';

  @override
  String homeNextHeartIn(String time) {
    return 'Próximo coração em $time';
  }

  @override
  String get homeExitHint => 'Pressione voltar novamente para sair';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsMusic => 'Música';

  @override
  String get settingsSfx => 'Efeitos sonoros';

  @override
  String get settingsHaptics => 'Tátil';

  @override
  String get settingsHapticsSub => 'Vibrar em torneiras e fósforos';

  @override
  String get settingsReduceMotion => 'Reduzir o movimento';

  @override
  String get settingsReduceMotionSub => 'Pular animações de entrada de página';

  @override
  String get settingsRestore => 'Restaurar compras';

  @override
  String get settingsPrivacy => 'Política de privacidade';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Privacidade';

  @override
  String get settingsPrivacyBody =>
      'Texto simulado de política. A página de política real é adicionada posteriormente.';

  @override
  String get settingsTerms => 'Termos de serviço';

  @override
  String get settingsTermsTitle => 'Termos';

  @override
  String get settingsTermsBody =>
      'Texto de termos simulados. A página de termos reais é adicionada posteriormente.';

  @override
  String get settingsRate => 'Avalie o jogo';

  @override
  String get settingsResetProgress => 'Redefinir o progresso';

  @override
  String get settingsResetTitle => 'Redefinir o progresso?';

  @override
  String get settingsResetBody =>
      'Reinicialização simulada. Todas as moedas, corações e estrelas simuladas retornam aos valores iniciais.';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageTitle => 'Escolha seu idioma';

  @override
  String get settingsLanguageSystem => 'Idioma do dispositivo';

  @override
  String get settingsLanguageChanged => 'Idioma alterado';

  @override
  String get hintFreeUsedTitle => 'Dica gratuita usada';

  @override
  String get hintFreeUsedBody =>
      'Assista a um pequeno anúncio para obter mais uma dica nesse nível.';

  @override
  String get hintUnlocked => 'Dica colocada';

  @override
  String get boosterFreeUse => 'Uso gratuito';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (simulado)';

  @override
  String get creditsTitle => 'Créditos';

  @override
  String get creditsErrorTitle => 'Não foi possível carregar os créditos';

  @override
  String get creditsErrorBody =>
      'O arquivo de créditos está ausente ou ilegível.';

  @override
  String get shopTitle => 'Loja';

  @override
  String get shopTabCoins => 'Moedas';

  @override
  String get shopTabBoosters => 'Reforços';

  @override
  String get shopTabSpecial => 'Especial';

  @override
  String get shopRestore => 'Restaurar compras';

  @override
  String get shopBadgeBest => 'MELHOR VALOR';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => 'Moedas 500';

  @override
  String get shopCoins500Sub => 'Uma pequena bolsa';

  @override
  String get shopCoins1500Title => 'Moedas 1, 500';

  @override
  String get shopCoins1500Sub => 'Mais bônus 200';

  @override
  String get shopCoins4000Title => 'Moedas 4, 000';

  @override
  String get shopCoins4000Sub => 'Mais bônus 800';

  @override
  String get shopHintsTitle => 'Dicas 5';

  @override
  String get shopHintsSub => 'Revele um dado';

  @override
  String get shopClearTitle => '3 iscas transparentes';

  @override
  String get shopClearSub => 'Remova os dados errados';

  @override
  String get shopNoAdsTitle => 'Remover anúncios';

  @override
  String get shopNoAdsSub => 'Jogue sem pausas';

  @override
  String get shopHeartsTitle => 'Corações ilimitados';

  @override
  String get shopHeartsSub => '7 dias de novas tentativas';

  @override
  String shopPriceCoins(int coins) {
    return 'Moedas $coins';
  }

  @override
  String get rewardDailyTitle => 'Recompensa diária';

  @override
  String get rewardDailyIntro =>
      'Volte todos os dias para uma recompensa maior.';

  @override
  String rewardDayTitle(int day) {
    return 'Recompensa do dia $day';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Reivindicar $amount';
  }

  @override
  String get rewardComeBack => 'Volte amanhã';

  @override
  String rewardDay(int day) {
    return 'Dia $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Dia $day, reivindicado';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Dia $day, hoje, moedas $amount';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Dia $day, bloqueado';
  }

  @override
  String get gameLeaveTitle => 'Sair do nível?';

  @override
  String get gameLeaveBody => 'Seu progresso neste nível será perdido.';

  @override
  String get gameLeaveConfirm => 'Sair';

  @override
  String get gameRestartTitle => 'Nível de reinicialização?';

  @override
  String get gameRestartBody =>
      'Você perderá um coração. (Mock: nenhum coração está gasto.)';

  @override
  String get gameRestartConfirm => 'Reiniciar';

  @override
  String get gameRestartTooltip => 'Nível de reinicialização';

  @override
  String get gameMovesCaption => 'MOVIMENTOS';

  @override
  String gameMovesLeft(int count) {
    return '$count se move para a esquerda';
  }

  @override
  String get gameUnlimitedMoves => 'Movimentos ilimitados';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count de corações $max restantes';
  }

  @override
  String get gameUnlimitedHearts => 'Corações ilimitados';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Desbloqueia no nível $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster usado';
  }

  @override
  String get gameHintTakeBack => 'Leve esse dado de volta';

  @override
  String get gameTutorialPlace =>
      'Toque em um dado e depois em uma célula vazia para colocá-lo.';

  @override
  String get gameTutorialBoosters =>
      'Preso? Boosters ajudam você a sair de uma situação difícil.';

  @override
  String get boosterHint => 'Dica';

  @override
  String get boosterUndo => 'Desfazer';

  @override
  String get boosterClearDecoys => 'Limpar iscas';

  @override
  String get boosterReveal => 'Revelar';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Nível completo!';

  @override
  String get dialogLoseTitle => 'Fora dos movimentos';

  @override
  String get dialogNoHeartsTitle => 'Fora dos corações';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Não sobrou nenhum $booster';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Você não tem mais nenhum $booster.';
  }

  @override
  String get winMoves => 'MOVIMENTOS';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Próximo nível';

  @override
  String winNextLevelSemantics(int level) {
    return 'Próximo nível, nível $level';
  }

  @override
  String get winDoubleCoins => 'Moedas x2 · Anúncio';

  @override
  String get winDoubleCoinsSemantics => 'Moedas duplas com um anúncio premiado';

  @override
  String get winReplay => 'Repetir';

  @override
  String get loseRetry => 'Tentar novamente · Coração 1';

  @override
  String get loseExtraMoves => '+ Movimentos 3 · Assistir ao anúncio';

  @override
  String get loseExtraMovesSemantics =>
      'Obtenha três movimentos extras com um anúncio premiado';

  @override
  String get buttonWatchAdPlusOne => 'Assistir ao anúncio · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Comprar · Moedas $coins';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Próximo coração em $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Recarga · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Próximo coração em 12:00';

  @override
  String get rejectLocked => 'Esse dado está bloqueado';

  @override
  String get rejectNoDice => 'Não sobrou nenhum dado desse valor';

  @override
  String get rejectNoMoves => 'Não há movimentos restantes';

  @override
  String get rejectNothingToUndo => 'Nada para desfazer';

  @override
  String get rejectNoDecoys => 'Não há iscas para limpar';

  @override
  String get rejectAllCluesVisible => 'Todas as pistas são visíveis';

  @override
  String get rejectNoHint => 'Nenhuma dica disponível';

  @override
  String get rejectHintDie => 'Um dado de dica permanece onde está';

  @override
  String get toastAdNotConnected => 'Fluxo de anúncios ainda não conectado';

  @override
  String get toastShopNotConnected => 'Loja ainda não conectada';

  @override
  String get toastStoreNotConnected => 'Loja ainda não conectada';

  @override
  String get toastPurchaseNotConnected => 'Fluxo de compra ainda não conectado';

  @override
  String get toastRatingNotConnected =>
      'A classificação da loja ainda não está conectada';

  @override
  String get toastMockReset => 'Redefinição de progresso simulado';

  @override
  String dieNormal(int value) {
    return 'Morre $value';
  }

  @override
  String dieLocked(int value) {
    return 'Morre $value, bloqueado';
  }

  @override
  String dieDecoy(int value) {
    return 'Matriz de isca $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Morre $value, esgotado';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Morre $value, $count à esquerda';
  }

  @override
  String trayDieReusable(int value) {
    return 'Matriz $value, reutilizável';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Linha $row, coluna $column, vazia';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Linha $row, coluna $column, matriz $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Linha $row, coluna $column, matriz $value, bloqueada';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Linha $row, destino $target, $current atual, não correspondido';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Linha $row, destino $target, $current atual, correspondido';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Linha $row, alvo $target, $current atual, acima do alvo';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Linha $row, destino $target, $current atual, abaixo do destino';
  }

  @override
  String clueRowHidden(int row) {
    return 'Linha $row, pista escondida';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Coluna $column, destino $target, $current atual, não correspondido';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Coluna $column, destino $target, $current atual, correspondido';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Coluna $column, alvo $target, $current atual, acima do alvo';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Coluna $column, destino $target, $current atual, abaixo do destino';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Coluna $column, pista oculta';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value de estrelas $max';
  }

  @override
  String coinsSemantics(int value) {
    return 'Moedas $value';
  }

  @override
  String get addCoins => 'Adicionar moedas';

  @override
  String get closeDialog => 'Fechar caixa de diálogo';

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

/// The translations for Portuguese, as used in Portugal (`pt_PT`).
class AppLocalizationsPtPt extends AppLocalizationsPt {
  AppLocalizationsPtPt() : super('pt_PT');

  @override
  String get appTitle => 'DadosDoku';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonClose => 'Fechar';

  @override
  String get commonYes => 'Sim';

  @override
  String get commonReset => 'Redefinir';

  @override
  String get commonRetry => 'Tentar novamente';

  @override
  String get commonBack => 'Voltar';

  @override
  String get commonHome => 'Página inicial';

  @override
  String get commonNext => 'Próximo';

  @override
  String get commonGotIt => 'Entendi';

  @override
  String get commonLoading => 'Carregando';

  @override
  String get commonWatchAd => 'Assistir ao anúncio';

  @override
  String get commonAdPlaying => 'O anúncio não está conectado nesta versão';

  @override
  String get commonNotNow => 'Agora não';

  @override
  String commonLevelTitle(int level) {
    return 'Nível $level';
  }

  @override
  String get homePlay => 'JOGAR';

  @override
  String get homeReward => 'Recompensa';

  @override
  String get homeShop => 'Loja';

  @override
  String get homeNoAds => 'Sem anúncios';

  @override
  String get homeSettings => 'Configurações';

  @override
  String homeNextHeartIn(String time) {
    return 'Próximo coração em $time';
  }

  @override
  String get homeExitHint => 'Pressione voltar novamente para sair';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsMusic => 'Música';

  @override
  String get settingsSfx => 'Efeitos sonoros';

  @override
  String get settingsHaptics => 'Tátil';

  @override
  String get settingsHapticsSub => 'Vibrar em torneiras e fósforos';

  @override
  String get settingsReduceMotion => 'Reduzir o movimento';

  @override
  String get settingsReduceMotionSub => 'Pular animações de entrada de página';

  @override
  String get settingsRestore => 'Restaurar compras';

  @override
  String get settingsPrivacy => 'Política de privacidade';

  @override
  String get settingsPrivacyOptions => 'Privacy settings';

  @override
  String get adLoading => 'Loading ad...';

  @override
  String get toastAdNotAvailable => 'Ad not available, try again later';

  @override
  String get settingsPrivacyTitle => 'Privacidade';

  @override
  String get settingsPrivacyBody =>
      'Texto simulado de política. A página de política real é adicionada posteriormente.';

  @override
  String get settingsTerms => 'Termos de serviço';

  @override
  String get settingsTermsTitle => 'Termos';

  @override
  String get settingsTermsBody =>
      'Texto de termos simulados. A página de termos reais é adicionada posteriormente.';

  @override
  String get settingsRate => 'Avalie o jogo';

  @override
  String get settingsResetProgress => 'Redefinir o progresso';

  @override
  String get settingsResetTitle => 'Redefinir o progresso?';

  @override
  String get settingsResetBody =>
      'Reinicialização simulada. Todas as moedas, corações e estrelas simuladas retornam aos valores iniciais.';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageTitle => 'Escolha seu idioma';

  @override
  String get settingsLanguageSystem => 'Idioma do dispositivo';

  @override
  String get settingsLanguageChanged => 'Idioma alterado';

  @override
  String get hintFreeUsedTitle => 'Dica gratuita usada';

  @override
  String get hintFreeUsedBody =>
      'Assista a um pequeno anúncio para obter mais uma dica nesse nível.';

  @override
  String get hintUnlocked => 'Dica colocada';

  @override
  String get boosterFreeUse => 'Uso gratuito';

  @override
  String get settingsVersion => 'DiceDoku v1.0.0 (simulado)';

  @override
  String get creditsTitle => 'Créditos';

  @override
  String get creditsErrorTitle => 'Não foi possível carregar os créditos';

  @override
  String get creditsErrorBody =>
      'O arquivo de créditos está ausente ou ilegível.';

  @override
  String get shopTitle => 'Loja';

  @override
  String get shopTabCoins => 'Moedas';

  @override
  String get shopTabBoosters => 'Reforços';

  @override
  String get shopTabSpecial => 'Especial';

  @override
  String get shopRestore => 'Restaurar compras';

  @override
  String get shopBadgeBest => 'MELHOR VALOR';

  @override
  String get shopBadgeDiscount => '-30%';

  @override
  String get shopCoins500Title => 'Moedas 500';

  @override
  String get shopCoins500Sub => 'Uma pequena bolsa';

  @override
  String get shopCoins1500Title => 'Moedas 1, 500';

  @override
  String get shopCoins1500Sub => 'Mais bônus 200';

  @override
  String get shopCoins4000Title => 'Moedas 4, 000';

  @override
  String get shopCoins4000Sub => 'Mais bônus 800';

  @override
  String get shopHintsTitle => 'Dicas 5';

  @override
  String get shopHintsSub => 'Revele um dado';

  @override
  String get shopClearTitle => '3 iscas transparentes';

  @override
  String get shopClearSub => 'Remova os dados errados';

  @override
  String get shopNoAdsTitle => 'Remover anúncios';

  @override
  String get shopNoAdsSub => 'Jogue sem pausas';

  @override
  String get shopHeartsTitle => 'Corações ilimitados';

  @override
  String get shopHeartsSub => '7 dias de novas tentativas';

  @override
  String shopPriceCoins(int coins) {
    return 'Moedas $coins';
  }

  @override
  String get rewardDailyTitle => 'Recompensa diária';

  @override
  String get rewardDailyIntro =>
      'Volte todos os dias para uma recompensa maior.';

  @override
  String rewardDayTitle(int day) {
    return 'Recompensa do dia $day';
  }

  @override
  String get rewardClaimReward => 'Claim reward';

  @override
  String rewardClaim(int amount) {
    return 'Reivindicar $amount';
  }

  @override
  String get rewardComeBack => 'Volte amanhã';

  @override
  String rewardDay(int day) {
    return 'Dia $day';
  }

  @override
  String rewardDayClaimed(int day) {
    return 'Dia $day, reivindicado';
  }

  @override
  String rewardDayToday(int day, int amount) {
    return 'Dia $day, hoje, moedas $amount';
  }

  @override
  String rewardDayLocked(int day) {
    return 'Dia $day, bloqueado';
  }

  @override
  String get gameLeaveTitle => 'Sair do nível?';

  @override
  String get gameLeaveBody => 'Seu progresso neste nível será perdido.';

  @override
  String get gameLeaveConfirm => 'Sair';

  @override
  String get gameRestartTitle => 'Nível de reinicialização?';

  @override
  String get gameRestartBody =>
      'Você perderá um coração. (Mock: nenhum coração está gasto.)';

  @override
  String get gameRestartConfirm => 'Reiniciar';

  @override
  String get gameRestartTooltip => 'Nível de reinicialização';

  @override
  String get gameMovesCaption => 'MOVIMENTOS';

  @override
  String gameMovesLeft(int count) {
    return '$count se move para a esquerda';
  }

  @override
  String get gameUnlimitedMoves => 'Movimentos ilimitados';

  @override
  String gameHeartsLeft(int count, int max) {
    return '$count de corações $max restantes';
  }

  @override
  String get gameUnlimitedHearts => 'Corações ilimitados';

  @override
  String gameUnlocksAtLevel(int level) {
    return 'Desbloqueia no nível $level';
  }

  @override
  String gameBoosterUsed(String booster) {
    return '$booster usado';
  }

  @override
  String get gameHintTakeBack => 'Leve esse dado de volta';

  @override
  String get gameTutorialPlace =>
      'Toque em um dado e depois em uma célula vazia para colocá-lo.';

  @override
  String get gameTutorialBoosters =>
      'Preso? Boosters ajudam você a sair de uma situação difícil.';

  @override
  String get boosterHint => 'Dica';

  @override
  String get boosterUndo => 'Desfazer';

  @override
  String get boosterClearDecoys => 'Limpar iscas';

  @override
  String get boosterReveal => 'Revelar';

  @override
  String boosterLockBadge(int level) {
    return 'Lv$level';
  }

  @override
  String get dialogWinTitle => 'Nível completo!';

  @override
  String get dialogLoseTitle => 'Fora dos movimentos';

  @override
  String get dialogNoHeartsTitle => 'Fora dos corações';

  @override
  String dialogBoosterEmptyTitle(String booster) {
    return 'Não sobrou nenhum $booster';
  }

  @override
  String dialogBoosterEmptyBody(String booster) {
    return 'Você não tem mais nenhum $booster.';
  }

  @override
  String get winMoves => 'MOVIMENTOS';

  @override
  String get winPar => 'PAR';

  @override
  String get winNextLevel => 'Próximo nível';

  @override
  String winNextLevelSemantics(int level) {
    return 'Próximo nível, nível $level';
  }

  @override
  String get winDoubleCoins => 'Moedas x2 · Anúncio';

  @override
  String get winDoubleCoinsSemantics => 'Moedas duplas com um anúncio premiado';

  @override
  String get winReplay => 'Repetir';

  @override
  String get loseRetry => 'Tentar novamente · Coração 1';

  @override
  String get loseExtraMoves => '+ Movimentos 3 · Assistir ao anúncio';

  @override
  String get loseExtraMovesSemantics =>
      'Obtenha três movimentos extras com um anúncio premiado';

  @override
  String get buttonWatchAdPlusOne => 'Assistir ao anúncio · +1';

  @override
  String buttonBuyCoins(int coins) {
    return 'Comprar · Moedas $coins';
  }

  @override
  String noHeartsNextIn(String time) {
    return 'Próximo coração em $time';
  }

  @override
  String noHeartsRefill(int cost) {
    return 'Recarga · $cost';
  }

  @override
  String get noHeartsDefaultTimer => 'Próximo coração em 12:00';

  @override
  String get rejectLocked => 'Esse dado está bloqueado';

  @override
  String get rejectNoDice => 'Não sobrou nenhum dado desse valor';

  @override
  String get rejectNoMoves => 'Não há movimentos restantes';

  @override
  String get rejectNothingToUndo => 'Nada para desfazer';

  @override
  String get rejectNoDecoys => 'Não há iscas para limpar';

  @override
  String get rejectAllCluesVisible => 'Todas as pistas são visíveis';

  @override
  String get rejectNoHint => 'Nenhuma dica disponível';

  @override
  String get rejectHintDie => 'Um dado de dica permanece onde está';

  @override
  String get toastAdNotConnected => 'Fluxo de anúncios ainda não conectado';

  @override
  String get toastShopNotConnected => 'Loja ainda não conectada';

  @override
  String get toastStoreNotConnected => 'Loja ainda não conectada';

  @override
  String get toastPurchaseNotConnected => 'Fluxo de compra ainda não conectado';

  @override
  String get toastRatingNotConnected =>
      'A classificação da loja ainda não está conectada';

  @override
  String get toastMockReset => 'Redefinição de progresso simulado';

  @override
  String dieNormal(int value) {
    return 'Morre $value';
  }

  @override
  String dieLocked(int value) {
    return 'Morre $value, bloqueado';
  }

  @override
  String dieDecoy(int value) {
    return 'Matriz de isca $value';
  }

  @override
  String dieUsedUp(int value) {
    return 'Morre $value, esgotado';
  }

  @override
  String trayDieLeft(int value, int count) {
    return 'Morre $value, $count à esquerda';
  }

  @override
  String trayDieReusable(int value) {
    return 'Matriz $value, reutilizável';
  }

  @override
  String boardCellEmpty(int row, int column) {
    return 'Linha $row, coluna $column, vazia';
  }

  @override
  String boardCellDie(int row, int column, int value) {
    return 'Linha $row, coluna $column, matriz $value';
  }

  @override
  String boardCellDieLocked(int row, int column, int value) {
    return 'Linha $row, coluna $column, matriz $value, bloqueada';
  }

  @override
  String clueRowNotMatched(int row, int target, int current) {
    return 'Linha $row, destino $target, $current atual, não correspondido';
  }

  @override
  String clueRowMatched(int row, int target, int current) {
    return 'Linha $row, destino $target, $current atual, correspondido';
  }

  @override
  String clueRowOver(int row, int target, int current) {
    return 'Linha $row, alvo $target, $current atual, acima do alvo';
  }

  @override
  String clueRowUnder(int row, int target, int current) {
    return 'Linha $row, destino $target, $current atual, abaixo do destino';
  }

  @override
  String clueRowHidden(int row) {
    return 'Linha $row, pista escondida';
  }

  @override
  String clueColumnNotMatched(int column, int target, int current) {
    return 'Coluna $column, destino $target, $current atual, não correspondido';
  }

  @override
  String clueColumnMatched(int column, int target, int current) {
    return 'Coluna $column, destino $target, $current atual, correspondido';
  }

  @override
  String clueColumnOver(int column, int target, int current) {
    return 'Coluna $column, alvo $target, $current atual, acima do alvo';
  }

  @override
  String clueColumnUnder(int column, int target, int current) {
    return 'Coluna $column, destino $target, $current atual, abaixo do destino';
  }

  @override
  String clueColumnHidden(int column) {
    return 'Coluna $column, pista oculta';
  }

  @override
  String starsSemantics(int value, int max) {
    return '$value de estrelas $max';
  }

  @override
  String coinsSemantics(int value) {
    return 'Moedas $value';
  }

  @override
  String get addCoins => 'Adicionar moedas';

  @override
  String get closeDialog => 'Fechar caixa de diálogo';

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
