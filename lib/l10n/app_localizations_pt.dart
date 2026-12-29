// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'AidaLens';

  @override
  String get homeGreeting =>
      'Transforme qualquer foto em um gráfico limpo de ponto cruz';

  @override
  String get homeSubhead =>
      '100% offline • Linhas DMC e Anchor reais • Sem assinatura';

  @override
  String get startFromPhoto => 'Começar com uma foto';

  @override
  String get startFromPhotoSub => 'Escolha da galeria ou tire uma foto agora';

  @override
  String get pickGallery => 'Galeria';

  @override
  String get pickCamera => 'Câmera';

  @override
  String get importOxs => 'Importar gráfico .OXS';

  @override
  String get importOxsSub => 'Abra arquivos padrão .oxs de ponto cruz';

  @override
  String get trySampleTitle => 'Testar um modelo pronto';

  @override
  String get sampleBotanical => 'Papoula e Eucalipto';

  @override
  String get sampleCottageCat => 'Gato na janela';

  @override
  String get savedPatternsTitle => 'Seus gráficos';

  @override
  String get savedPatternsEmpty =>
      'Os gráficos salvos aparecerão aqui com seu progresso real.';

  @override
  String get nightModeTooltip => 'Alternar modo noturno suave';

  @override
  String get stepPick => '1. Foto';

  @override
  String get stepTune => '2. Ajustar';

  @override
  String get stepStitch => '3. Bordar';

  @override
  String get tuneTitle => 'Ajustar gráfico';

  @override
  String get gridSizeLabel => 'Tamanho da grade';

  @override
  String get fabricCountLabel => 'Tecido Étamine / Aida';

  @override
  String get maxColorsLabel => 'Máx. de cores';

  @override
  String get antiConfettiLabel => 'Anti-Confete';

  @override
  String get antiConfettiHint =>
      'Mescla pontos soltos de 1–2 cruzes para bordar mais fácil';

  @override
  String get threadBrandLabel => 'Marca da linha';

  @override
  String get adjustmentsLabel => 'Luz e recorte';

  @override
  String get brightnessLabel => 'Brilho';

  @override
  String get contrastLabel => 'Contraste';

  @override
  String get cropSquare => 'Quadrado';

  @override
  String get cropFull => 'Original';

  @override
  String get cropTight => 'Aproximar';

  @override
  String get finishedSizeLabel => 'Tamanho final';

  @override
  String colorsUsed(Object count) {
    return '$count cores';
  }

  @override
  String stitchesCount(Object count) {
    return '$count pontos';
  }

  @override
  String confettiCount(Object count) {
    return '$count pontos soltos';
  }

  @override
  String get continueToPattern => 'Salvar e abrir';

  @override
  String get generatingPattern => 'Combinando tons de linha…';

  @override
  String get hubTitle => 'Estúdio do gráfico';

  @override
  String get openTracker => 'Marcador de pontos';

  @override
  String get openTrackerSub =>
      'Grade com zoom • Destaque uma cor • Acompanhe o progresso';

  @override
  String get openSkeinList => 'Lista de meadas';

  @override
  String get openSkeinListSub => 'Códigos exatos e meadas para o seu tecido';

  @override
  String get exportPdf => 'PDF imprimível com símbolos';

  @override
  String get exportPdfSub =>
      'Símbolos vetoriais nítidos, grade 10×10 e legenda';

  @override
  String get exportSamplePdf => 'Exportar amostra grátis (Página 1)';

  @override
  String get exportFullPdf => 'Exportar PDF completo multipágina';

  @override
  String get pdfColorMode => 'Cor + Símbolos';

  @override
  String get pdfMonoMode => 'Símbolos preto e branco';

  @override
  String get skeinListTitle => 'Lista de meadas';

  @override
  String skeinsNeeded(Object count) {
    return '$count meadas';
  }

  @override
  String totalSkeinsSummary(Object colors, Object skeins) {
    return '$skeins meadas em $colors cores';
  }

  @override
  String checkedProgress(Object checked, Object total) {
    return '$checked de $total separadas';
  }

  @override
  String get trackerTitle => 'Acompanhar bordado';

  @override
  String get allColors => 'Todas';

  @override
  String get markMode => 'Marcar';

  @override
  String get panMode => 'Mover';

  @override
  String get undoAction => 'Desfazer';

  @override
  String get showSymbols => 'Símbolos';

  @override
  String progressDone(Object percent) {
    return '$percent% pronto';
  }

  @override
  String stitchesRemaining(Object count) {
    return 'Faltam $count';
  }

  @override
  String get paywallTitle => 'Desbloquear PDFs completos';

  @override
  String get paywallSubtitle =>
      'Pagamento único. Funciona offline e sem assinatura.';

  @override
  String get paywallBenefitPdf =>
      'PDFs vetoriais multipágina completos prontos para imprimir';

  @override
  String get paywallBenefitSlots =>
      'Gráficos salvos e acompanhamento ilimitados';

  @override
  String get paywallBenefitOffline =>
      '100% privado e offline — pague uma vez, borde sempre';

  @override
  String get lifetimeProTitle => 'Pro Vitalício';

  @override
  String get lifetimeProBadge => 'Melhor opção';

  @override
  String get lifetimeProDesc =>
      'Exports em PDF completos e projetos ilimitados para sempre';

  @override
  String get pack3Title => 'Pacote 3 gráficos';

  @override
  String get pack3Desc =>
      'Libere a exportação completa para 3 gráficos grandes';

  @override
  String usePatternCredit(Object remaining) {
    return 'Usar 1 crédito (restam $remaining)';
  }

  @override
  String get priceLoading => 'Carregando preço…';

  @override
  String get priceUnavailable => 'Indisponível';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get freeSampleNote =>
      'Grades pequenas (até 60×60) e a Página 1 de amostra são sempre grátis.';

  @override
  String get proBadge => 'PRO';

  @override
  String creditsBadge(Object count) {
    return '$count créditos';
  }

  @override
  String get slotLimitReached =>
      'O plano gratuito inclui 1 projeto ativo. Desbloqueie o Pro Vitalício para projetos ilimitados.';

  @override
  String get importOxsError => 'Não foi possível ler este arquivo .oxs.';

  @override
  String get exportReady => 'PDF pronto para imprimir ou compartilhar';

  @override
  String get deletePattern => 'Remover';

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Fechar';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get appearanceSection => 'Aparência';

  @override
  String get warmNightModeTitle => 'Modo noturno suave';

  @override
  String get warmNightModeSub =>
      'Tema escuro quente sem brilho excessivo para bordar à noite';

  @override
  String get unlockSection => 'Desbloqueio Pro';

  @override
  String get moreAppsSection => 'Do criador do AidaLens';

  @override
  String get sewLensTitle => 'SewLens — Moldes de costura';

  @override
  String get sewLensDesc =>
      'Transforme fotos de roupas em moldes imprimíveis sob medida';

  @override
  String get aboutFooter =>
      'AidaLens é um app independente, sem vínculo com DMC ou Anchor. 100% offline.';

  @override
  String get helpSection => 'Ajuda e informações legais';

  @override
  String get privacyPolicy => 'Política de Privacidade';

  @override
  String get supportLabel => 'Suporte';

  @override
  String get rateApp => 'Avaliar o AidaLens';

  @override
  String get linkOpenFailed =>
      'Não foi possível abrir essa ligação. Tente novamente.';

  @override
  String get restoreSuccess => 'Compras restauradas.';

  @override
  String get restoreNothing =>
      'Não foram encontradas compras anteriores para restaurar.';

  @override
  String get restoreFailed =>
      'Não foi possível restaurar as compras. Tente novamente.';

  @override
  String get storeUnavailableRetry => 'Loja indisponível — tente novamente.';

  @override
  String get purchaseFailed =>
      'Não foi possível concluir a compra. Tente novamente.';

  @override
  String get purchaseSuccessLifetime => 'O Lifetime Pro foi desbloqueado.';

  @override
  String get purchaseSuccessPack => 'Foram adicionados 3 créditos de padrão.';
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get appTitle => 'AidaLens';

  @override
  String get homeGreeting =>
      'Transforme qualquer foto em um gráfico limpo de ponto cruz';

  @override
  String get homeSubhead =>
      '100% offline • Linhas DMC e Anchor reais • Sem assinatura';

  @override
  String get startFromPhoto => 'Começar com uma foto';

  @override
  String get startFromPhotoSub => 'Escolha da galeria ou tire uma foto agora';

  @override
  String get pickGallery => 'Galeria';

  @override
  String get pickCamera => 'Câmera';

  @override
  String get importOxs => 'Importar gráfico .OXS';

  @override
  String get importOxsSub => 'Abra arquivos padrão .oxs de ponto cruz';

  @override
  String get trySampleTitle => 'Testar um modelo pronto';

  @override
  String get sampleBotanical => 'Papoula e Eucalipto';

  @override
  String get sampleCottageCat => 'Gato na janela';

  @override
  String get savedPatternsTitle => 'Seus gráficos';

  @override
  String get savedPatternsEmpty =>
      'Os gráficos salvos aparecerão aqui com seu progresso real.';

  @override
  String get nightModeTooltip => 'Alternar modo noturno suave';

  @override
  String get stepPick => '1. Foto';

  @override
  String get stepTune => '2. Ajustar';

  @override
  String get stepStitch => '3. Bordar';

  @override
  String get tuneTitle => 'Ajustar gráfico';

  @override
  String get gridSizeLabel => 'Tamanho da grade';

  @override
  String get fabricCountLabel => 'Tecido Étamine / Aida';

  @override
  String get maxColorsLabel => 'Máx. de cores';

  @override
  String get antiConfettiLabel => 'Anti-Confete';

  @override
  String get antiConfettiHint =>
      'Mescla pontos soltos de 1–2 cruzes para bordar mais fácil';

  @override
  String get threadBrandLabel => 'Marca da linha';

  @override
  String get adjustmentsLabel => 'Luz e recorte';

  @override
  String get brightnessLabel => 'Brilho';

  @override
  String get contrastLabel => 'Contraste';

  @override
  String get cropSquare => 'Quadrado';

  @override
  String get cropFull => 'Original';

  @override
  String get cropTight => 'Aproximar';

  @override
  String get finishedSizeLabel => 'Tamanho final';

  @override
  String colorsUsed(Object count) {
    return '$count cores';
  }

  @override
  String stitchesCount(Object count) {
    return '$count pontos';
  }

  @override
  String confettiCount(Object count) {
    return '$count pontos soltos';
  }

  @override
  String get continueToPattern => 'Salvar e abrir';

  @override
  String get generatingPattern => 'Combinando tons de linha…';

  @override
  String get hubTitle => 'Estúdio do gráfico';

  @override
  String get openTracker => 'Marcador de pontos';

  @override
  String get openTrackerSub =>
      'Grade com zoom • Destaque uma cor • Acompanhe o progresso';

  @override
  String get openSkeinList => 'Lista de meadas';

  @override
  String get openSkeinListSub => 'Códigos exatos e meadas para o seu tecido';

  @override
  String get exportPdf => 'PDF imprimível com símbolos';

  @override
  String get exportPdfSub =>
      'Símbolos vetoriais nítidos, grade 10×10 e legenda';

  @override
  String get exportSamplePdf => 'Exportar amostra grátis (Página 1)';

  @override
  String get exportFullPdf => 'Exportar PDF completo multipágina';

  @override
  String get pdfColorMode => 'Cor + Símbolos';

  @override
  String get pdfMonoMode => 'Símbolos preto e branco';

  @override
  String get skeinListTitle => 'Lista de meadas';

  @override
  String skeinsNeeded(Object count) {
    return '$count meadas';
  }

  @override
  String totalSkeinsSummary(Object colors, Object skeins) {
    return '$skeins meadas em $colors cores';
  }

  @override
  String checkedProgress(Object checked, Object total) {
    return '$checked de $total separadas';
  }

  @override
  String get trackerTitle => 'Acompanhar bordado';

  @override
  String get allColors => 'Todas';

  @override
  String get markMode => 'Marcar';

  @override
  String get panMode => 'Mover';

  @override
  String get undoAction => 'Desfazer';

  @override
  String get showSymbols => 'Símbolos';

  @override
  String progressDone(Object percent) {
    return '$percent% pronto';
  }

  @override
  String stitchesRemaining(Object count) {
    return 'Faltam $count';
  }

  @override
  String get paywallTitle => 'Desbloquear PDFs completos';

  @override
  String get paywallSubtitle =>
      'Pagamento único. Funciona offline e sem assinatura.';

  @override
  String get paywallBenefitPdf =>
      'PDFs vetoriais multipágina completos prontos para imprimir';

  @override
  String get paywallBenefitSlots =>
      'Gráficos salvos e acompanhamento ilimitados';

  @override
  String get paywallBenefitOffline =>
      '100% privado e offline — pague uma vez, borde sempre';

  @override
  String get lifetimeProTitle => 'Pro Vitalício';

  @override
  String get lifetimeProBadge => 'Melhor opção';

  @override
  String get lifetimeProDesc =>
      'Exports em PDF completos e projetos ilimitados para sempre';

  @override
  String get pack3Title => 'Pacote 3 gráficos';

  @override
  String get pack3Desc =>
      'Libere a exportação completa para 3 gráficos grandes';

  @override
  String usePatternCredit(Object remaining) {
    return 'Usar 1 crédito (restam $remaining)';
  }

  @override
  String get priceLoading => 'Carregando preço…';

  @override
  String get priceUnavailable => 'Indisponível';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get freeSampleNote =>
      'Grades pequenas (até 60×60) e a Página 1 de amostra são sempre grátis.';

  @override
  String get proBadge => 'PRO';

  @override
  String creditsBadge(Object count) {
    return '$count créditos';
  }

  @override
  String get slotLimitReached =>
      'O plano gratuito inclui 1 projeto ativo. Desbloqueie o Pro Vitalício para projetos ilimitados.';

  @override
  String get importOxsError => 'Não foi possível ler este arquivo .oxs.';

  @override
  String get exportReady => 'PDF pronto para imprimir ou compartilhar';

  @override
  String get deletePattern => 'Remover';

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Fechar';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get appearanceSection => 'Aparência';

  @override
  String get warmNightModeTitle => 'Modo noturno suave';

  @override
  String get warmNightModeSub =>
      'Tema escuro quente sem brilho excessivo para bordar à noite';

  @override
  String get unlockSection => 'Desbloqueio Pro';

  @override
  String get moreAppsSection => 'Do criador do AidaLens';

  @override
  String get sewLensTitle => 'SewLens — Moldes de costura';

  @override
  String get sewLensDesc =>
      'Transforme fotos de roupas em moldes imprimíveis sob medida';

  @override
  String get aboutFooter =>
      'AidaLens é um app independente, sem vínculo com DMC ou Anchor. 100% offline.';

  @override
  String get helpSection => 'Ajuda e informações legais';

  @override
  String get privacyPolicy => 'Política de Privacidade';

  @override
  String get supportLabel => 'Suporte';

  @override
  String get rateApp => 'Avaliar o AidaLens';

  @override
  String get linkOpenFailed =>
      'Não foi possível abrir esse link. Tente novamente.';

  @override
  String get restoreSuccess => 'Compras restauradas.';

  @override
  String get restoreNothing =>
      'Nenhuma compra anterior foi encontrada para restaurar.';

  @override
  String get restoreFailed =>
      'Não foi possível restaurar as compras. Tente novamente.';

  @override
  String get storeUnavailableRetry => 'Loja indisponível — tente novamente.';

  @override
  String get purchaseFailed =>
      'Não foi possível concluir a compra. Tente novamente.';

  @override
  String get purchaseSuccessLifetime => 'O Lifetime Pro foi desbloqueado.';

  @override
  String get purchaseSuccessPack => '3 créditos de padrão foram adicionados.';
}
