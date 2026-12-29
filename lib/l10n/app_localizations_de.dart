// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'AidaLens';

  @override
  String get homeGreeting =>
      'Verwandle jedes Foto in ein sauberes Kreuzstichmuster';

  @override
  String get homeSubhead =>
      '100% offline • Echte DMC- & Anchor-Garne • Kein Abo';

  @override
  String get startFromPhoto => 'Mit Foto starten';

  @override
  String get startFromPhotoSub => 'Aus Mediathek wählen oder Foto aufnehmen';

  @override
  String get pickGallery => 'Fotomediathek';

  @override
  String get pickCamera => 'Kamera';

  @override
  String get importOxs => '.OXS-Vorlage importieren';

  @override
  String get importOxsSub => 'Offene .oxs-Kreuzstichdateien laden';

  @override
  String get trySampleTitle => 'Beispielmuster testen';

  @override
  String get sampleBotanical => 'Mohn & Eukalyptus';

  @override
  String get sampleCottageCat => 'Fensterbank-Katze';

  @override
  String get savedPatternsTitle => 'Deine Muster';

  @override
  String get savedPatternsEmpty =>
      'Gespeicherte Muster erscheinen hier mit deinem Stickfortschritt.';

  @override
  String get nightModeTooltip => 'Warmen Nachtmodus umschalten';

  @override
  String get stepPick => '1. Foto';

  @override
  String get stepTune => '2. Anpassen';

  @override
  String get stepStitch => '3. Sticken';

  @override
  String get tuneTitle => 'Muster anpassen';

  @override
  String get gridSizeLabel => 'Rastergröße';

  @override
  String get fabricCountLabel => 'Stoffdichte';

  @override
  String get maxColorsLabel => 'Max. Farben';

  @override
  String get antiConfettiLabel => 'Anti-Konfetti';

  @override
  String get antiConfettiHint =>
      'Fasst einzelne 1–2-Stich-Ausreißer für ruhigeres Sticken zusammen';

  @override
  String get threadBrandLabel => 'Garnmarke';

  @override
  String get adjustmentsLabel => 'Licht & Ausschnitt';

  @override
  String get brightnessLabel => 'Helligkeit';

  @override
  String get contrastLabel => 'Kontrast';

  @override
  String get cropSquare => 'Quadrat';

  @override
  String get cropFull => 'Original';

  @override
  String get cropTight => 'Näher';

  @override
  String get finishedSizeLabel => 'Fertige Größe';

  @override
  String colorsUsed(Object count) {
    return '$count Farben';
  }

  @override
  String stitchesCount(Object count) {
    return '$count Stiche';
  }

  @override
  String confettiCount(Object count) {
    return '$count Einzelstiche';
  }

  @override
  String get continueToPattern => 'Speichern & öffnen';

  @override
  String get generatingPattern => 'Garntöne werden berechnet…';

  @override
  String get hubTitle => 'Muster-Studio';

  @override
  String get openTracker => 'Stich-Tracker';

  @override
  String get openTrackerSub =>
      'Zoombares Raster • Einzelfarbe hervorheben • Fortschritt merken';

  @override
  String get openSkeinList => 'Garn-Einkaufsliste';

  @override
  String get openSkeinListSub =>
      'Exakte Farbnummern & Stränge für deinen Aida-Stoff';

  @override
  String get exportPdf => 'Druckbare Symbol-PDF';

  @override
  String get exportPdfSub =>
      'Scharfe Vektorsymbole, 10×10-Raster & Garnlegende';

  @override
  String get exportSamplePdf => 'Kostenlose Seite-1-Probe exportieren';

  @override
  String get exportFullPdf => 'Vollständige Mehrseiten-PDF exportieren';

  @override
  String get pdfColorMode => 'Farbe + Symbole';

  @override
  String get pdfMonoMode => 'Schwarz-Weiß-Symbole';

  @override
  String get skeinListTitle => 'Garn-Einkaufsliste';

  @override
  String skeinsNeeded(Object count) {
    return '$count Stränge';
  }

  @override
  String totalSkeinsSummary(Object colors, Object skeins) {
    return '$skeins Stränge in $colors Farben';
  }

  @override
  String checkedProgress(Object checked, Object total) {
    return '$checked von $total abgehakt';
  }

  @override
  String get trackerTitle => 'Stich-Tracker';

  @override
  String get allColors => 'Alle Farben';

  @override
  String get markMode => 'Markieren';

  @override
  String get panMode => 'Bewegen';

  @override
  String get undoAction => 'Zurück';

  @override
  String get showSymbols => 'Symbole';

  @override
  String progressDone(Object percent) {
    return '$percent% fertig';
  }

  @override
  String stitchesRemaining(Object count) {
    return 'Noch $count';
  }

  @override
  String get paywallTitle => 'Vollständige PDF-Exporte freischalten';

  @override
  String get paywallSubtitle =>
      'Einmalige Freischaltung. Komplett offline, ohne Abo.';

  @override
  String get paywallBenefitPdf =>
      'Komplette mehrseitige Vektor-Symbol-PDFs zum Drucken';

  @override
  String get paywallBenefitSlots =>
      'Unbegrenzte gespeicherte Muster & aktive Tracker';

  @override
  String get paywallBenefitOffline =>
      '100% privat & offline — einmal zahlen, dauerhaft sticken';

  @override
  String get lifetimeProTitle => 'Lifetime Pro';

  @override
  String get lifetimeProBadge => 'Beste Wahl';

  @override
  String get lifetimeProDesc =>
      'Unbegrenzte PDF-Exporte & Projekte dauerhaft freischalten';

  @override
  String get pack3Title => '3-Muster-Paket';

  @override
  String get pack3Desc =>
      'Vollständigen Export für 3 große Muster freischalten';

  @override
  String usePatternCredit(Object remaining) {
    return '1 Muster-Guthaben nutzen (noch $remaining)';
  }

  @override
  String get priceLoading => 'Preis wird geladen…';

  @override
  String get priceUnavailable => 'Nicht verfügbar';

  @override
  String get restorePurchases => 'Käufe wiederherstellen';

  @override
  String get freeSampleNote =>
      'Kleine Raster (bis 60×60) und Seite-1-Proben sind immer kostenlos.';

  @override
  String get proBadge => 'PRO';

  @override
  String creditsBadge(Object count) {
    return '$count Guthaben';
  }

  @override
  String get slotLimitReached =>
      'Die kostenlose Version enthält 1 aktives Projekt. Schalte Lifetime Pro für unbegrenzte Projekte frei.';

  @override
  String get importOxsError => 'Diese .oxs-Datei konnte nicht gelesen werden.';

  @override
  String get exportReady => 'PDF bereit zum Drucken oder Teilen';

  @override
  String get deletePattern => 'Entfernen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get close => 'Schließen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get appearanceSection => 'Darstellung';

  @override
  String get warmNightModeTitle => 'Warmer Nachtmodus';

  @override
  String get warmNightModeSub =>
      'Blendarmes warmes Schiefer-Design zum Sticken am Abend';

  @override
  String get unlockSection => 'Pro-Freischaltung';

  @override
  String get moreAppsSection => 'Vom Entwickler von AidaLens';

  @override
  String get sewLensTitle => 'SewLens — Schnittmuster';

  @override
  String get sewLensDesc =>
      'Verwandle Kleidungsfotos in druckbare Schnittmuster nach Maß';

  @override
  String get aboutFooter =>
      'AidaLens ist eine unabhängige App und nicht mit DMC oder Anchor verbunden. 100% offline.';

  @override
  String get helpSection => 'Hilfe & Rechtliches';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get supportLabel => 'Support';

  @override
  String get rateApp => 'AidaLens bewerten';

  @override
  String get linkOpenFailed =>
      'Dieser Link konnte nicht geöffnet werden. Bitte versuche es erneut.';

  @override
  String get restoreSuccess => 'Käufe wurden wiederhergestellt.';

  @override
  String get restoreNothing =>
      'Es wurden keine früheren Käufe zum Wiederherstellen gefunden.';

  @override
  String get restoreFailed =>
      'Käufe konnten nicht wiederhergestellt werden. Bitte versuche es erneut.';

  @override
  String get storeUnavailableRetry =>
      'Store nicht verfügbar — bitte versuche es erneut.';

  @override
  String get purchaseFailed =>
      'Der Kauf konnte nicht abgeschlossen werden. Bitte versuche es erneut.';

  @override
  String get purchaseSuccessLifetime => 'Lifetime Pro ist freigeschaltet.';

  @override
  String get purchaseSuccessPack => '3 Muster-Guthaben wurden hinzugefügt.';
}
