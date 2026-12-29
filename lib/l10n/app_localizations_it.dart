// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'AidaLens';

  @override
  String get homeGreeting =>
      'Trasforma ogni foto in uno schema pulito a punto croce';

  @override
  String get homeSubhead =>
      '100% offline • Veri filati DMC e Anchor • Nessun abbonamento';

  @override
  String get startFromPhoto => 'Inizia da una foto';

  @override
  String get startFromPhotoSub => 'Scegli dalla galleria o scatta una foto';

  @override
  String get pickGallery => 'Galleria';

  @override
  String get pickCamera => 'Fotocamera';

  @override
  String get importOxs => 'Importa schema .OXS';

  @override
  String get importOxsSub => 'Apri file standard .oxs di punto croce';

  @override
  String get trySampleTitle => 'Prova uno schema d’esempio';

  @override
  String get sampleBotanical => 'Papavero ed Eucalipto';

  @override
  String get sampleCottageCat => 'Gatto alla finestra';

  @override
  String get savedPatternsTitle => 'I tuoi schemi';

  @override
  String get savedPatternsEmpty =>
      'Gli schemi salvati appariranno qui con l’avanzamento del ricamo.';

  @override
  String get nightModeTooltip => 'Attiva modalità notte calda';

  @override
  String get stepPick => '1. Foto';

  @override
  String get stepTune => '2. Regola';

  @override
  String get stepStitch => '3. Ricama';

  @override
  String get tuneTitle => 'Regola lo schema';

  @override
  String get gridSizeLabel => 'Dimensione griglia';

  @override
  String get fabricCountLabel => 'Tela Aida';

  @override
  String get maxColorsLabel => 'Colori max';

  @override
  String get antiConfettiLabel => 'Anti-Coriandoli';

  @override
  String get antiConfettiHint =>
      'Unisce punti isolati da 1–2 crocette per ricamare più facilmente';

  @override
  String get threadBrandLabel => 'Marca filato';

  @override
  String get adjustmentsLabel => 'Luce e ritaglio';

  @override
  String get brightnessLabel => 'Luminosità';

  @override
  String get contrastLabel => 'Contrasto';

  @override
  String get cropSquare => 'Quadrato';

  @override
  String get cropFull => 'Originale';

  @override
  String get cropTight => 'Ravvicinato';

  @override
  String get finishedSizeLabel => 'Misura finita';

  @override
  String colorsUsed(Object count) {
    return '$count colori';
  }

  @override
  String stitchesCount(Object count) {
    return '$count punti';
  }

  @override
  String confettiCount(Object count) {
    return '$count punti isolati';
  }

  @override
  String get continueToPattern => 'Salva e apri';

  @override
  String get generatingPattern => 'Abbinamento tonalità filato…';

  @override
  String get hubTitle => 'Studio schema';

  @override
  String get openTracker => 'Segnapunti interattivo';

  @override
  String get openTrackerSub =>
      'Griglia con zoom • Evidenzia un colore • Salva i progressi';

  @override
  String get openSkeinList => 'Lista matassine';

  @override
  String get openSkeinListSub =>
      'Codici esatti e matassine per la tua tela Aida';

  @override
  String get exportPdf => 'PDF stampabile con simboli';

  @override
  String get exportPdfSub =>
      'Simboli vettoriali nitidi, griglia 10×10 e legenda';

  @override
  String get exportSamplePdf => 'Esporta campione gratis (Pagina 1)';

  @override
  String get exportFullPdf => 'Esporta PDF completo multipagina';

  @override
  String get pdfColorMode => 'Colore + Simboli';

  @override
  String get pdfMonoMode => 'Simboli bianco e nero';

  @override
  String get skeinListTitle => 'Lista matassine';

  @override
  String skeinsNeeded(Object count) {
    return '$count matassine';
  }

  @override
  String totalSkeinsSummary(Object colors, Object skeins) {
    return '$skeins matassine per $colors colori';
  }

  @override
  String checkedProgress(Object checked, Object total) {
    return '$checked di $total prese';
  }

  @override
  String get trackerTitle => 'Segnapunti ricamo';

  @override
  String get allColors => 'Tutti';

  @override
  String get markMode => 'Segna';

  @override
  String get panMode => 'Sposta';

  @override
  String get undoAction => 'Annulla';

  @override
  String get showSymbols => 'Simboli';

  @override
  String progressDone(Object percent) {
    return '$percent% completato';
  }

  @override
  String stitchesRemaining(Object count) {
    return '$count rimasti';
  }

  @override
  String get paywallTitle => 'Sblocca i PDF completi';

  @override
  String get paywallSubtitle =>
      'Acquisto unico. Funziona offline, senza abbonamento.';

  @override
  String get paywallBenefitPdf =>
      'PDF vettoriali multipagina completi pronti per la stampa';

  @override
  String get paywallBenefitSlots =>
      'Schemi salvati e segnapunti attivi illimitati';

  @override
  String get paywallBenefitOffline =>
      '100% privato e offline — paghi una volta, ricami sempre';

  @override
  String get lifetimeProTitle => 'Pro a vita';

  @override
  String get lifetimeProBadge => 'Scelta migliore';

  @override
  String get lifetimeProDesc =>
      'Esportazioni PDF complete e progetti illimitati per sempre';

  @override
  String get pack3Title => 'Pacchetto 3 schemi';

  @override
  String get pack3Desc => 'Sblocca l’esportazione completa per 3 grandi schemi';

  @override
  String usePatternCredit(Object remaining) {
    return 'Usa 1 credito ($remaining rimasti)';
  }

  @override
  String get priceLoading => 'Caricamento prezzo…';

  @override
  String get priceUnavailable => 'Non disponibile';

  @override
  String get restorePurchases => 'Ripristina acquisti';

  @override
  String get freeSampleNote =>
      'Le griglie piccole (fino a 60×60) e la Pagina 1 di prova sono sempre gratuite.';

  @override
  String get proBadge => 'PRO';

  @override
  String creditsBadge(Object count) {
    return '$count crediti';
  }

  @override
  String get slotLimitReached =>
      'La versione gratuita include 1 progetto attivo. Sblocca Pro a vita per progetti illimitati.';

  @override
  String get importOxsError => 'Impossibile leggere questo file .oxs.';

  @override
  String get exportReady => 'PDF pronto per la stampa o la condivisione';

  @override
  String get deletePattern => 'Rimuovi';

  @override
  String get cancel => 'Annulla';

  @override
  String get close => 'Chiudi';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get appearanceSection => 'Aspetto';

  @override
  String get warmNightModeTitle => 'Modalità notte calda';

  @override
  String get warmNightModeSub =>
      'Tema scuro caldo anti-abbagliamento per ricamare la sera';

  @override
  String get unlockSection => 'Sblocco Pro';

  @override
  String get moreAppsSection => 'Dal creatore di AidaLens';

  @override
  String get sewLensTitle => 'SewLens — Cartamodelli';

  @override
  String get sewLensDesc =>
      'Trasforma le foto di abiti in cartamodelli stampabili su misura';

  @override
  String get aboutFooter =>
      'AidaLens è un’app indipendente, non affiliata a DMC o Anchor. 100% offline.';

  @override
  String get helpSection => 'Aiuto e note legali';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get supportLabel => 'Supporto';

  @override
  String get rateApp => 'Valuta AidaLens';

  @override
  String get linkOpenFailed => 'Impossibile aprire il link. Riprova.';

  @override
  String get restoreSuccess => 'Acquisti ripristinati.';

  @override
  String get restoreNothing => 'Nessun acquisto precedente da ripristinare.';

  @override
  String get restoreFailed => 'Impossibile ripristinare gli acquisti. Riprova.';

  @override
  String get storeUnavailableRetry => 'Store non disponibile — riprova.';

  @override
  String get purchaseFailed => 'Impossibile completare l’acquisto. Riprova.';

  @override
  String get purchaseSuccessLifetime => 'Lifetime Pro è sbloccato.';

  @override
  String get purchaseSuccessPack => 'Sono stati aggiunti 3 crediti motivo.';
}
