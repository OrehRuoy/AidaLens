// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'AidaLens';

  @override
  String get homeGreeting =>
      'Transformez toute photo en grille de point de croix nette';

  @override
  String get homeSubhead =>
      '100% hors ligne • Vrais fils DMC & Anchor • Sans abonnement';

  @override
  String get startFromPhoto => 'Partir d’une photo';

  @override
  String get startFromPhotoSub =>
      'Choisir dans la galerie ou prendre une photo';

  @override
  String get pickGallery => 'Photothèque';

  @override
  String get pickCamera => 'Appareil photo';

  @override
  String get importOxs => 'Importer une grille .OXS';

  @override
  String get importOxsSub => 'Ouvrir des fichiers standard .oxs';

  @override
  String get trySampleTitle => 'Essayer un modèle inclus';

  @override
  String get sampleBotanical => 'Coquelicot & Eucalyptus';

  @override
  String get sampleCottageCat => 'Chat à la fenêtre';

  @override
  String get savedPatternsTitle => 'Vos modèles';

  @override
  String get savedPatternsEmpty =>
      'Vos grilles enregistrées apparaîtront ici avec leur avancement.';

  @override
  String get nightModeTooltip => 'Basculer le mode nuit chaud';

  @override
  String get stepPick => '1. Photo';

  @override
  String get stepTune => '2. Régler';

  @override
  String get stepStitch => '3. Broder';

  @override
  String get tuneTitle => 'Régler la grille';

  @override
  String get gridSizeLabel => 'Taille de grille';

  @override
  String get fabricCountLabel => 'Toile Aïda';

  @override
  String get maxColorsLabel => 'Couleurs max';

  @override
  String get antiConfettiLabel => 'Anti-Confettis';

  @override
  String get antiConfettiHint =>
      'Fusionne les points isolés (1–2 croix) pour broder sereinement';

  @override
  String get threadBrandLabel => 'Marque de fil';

  @override
  String get adjustmentsLabel => 'Lumière & Cadrage';

  @override
  String get brightnessLabel => 'Luminosité';

  @override
  String get contrastLabel => 'Contraste';

  @override
  String get cropSquare => 'Carré';

  @override
  String get cropFull => 'Original';

  @override
  String get cropTight => 'Rapproché';

  @override
  String get finishedSizeLabel => 'Dimensions finies';

  @override
  String colorsUsed(Object count) {
    return '$count couleurs';
  }

  @override
  String stitchesCount(Object count) {
    return '$count points';
  }

  @override
  String confettiCount(Object count) {
    return '$count points isolés';
  }

  @override
  String get continueToPattern => 'Enregistrer et ouvrir';

  @override
  String get generatingPattern => 'Correspondance des nuances…';

  @override
  String get hubTitle => 'Atelier de grille';

  @override
  String get openTracker => 'Suivi point par point';

  @override
  String get openTrackerSub =>
      'Grille zoomable • Isoler une couleur • Suivre l’avancement';

  @override
  String get openSkeinList => 'Liste d’échevettes';

  @override
  String get openSkeinListSub =>
      'Codes exacts et nombre d’échevettes pour votre toile';

  @override
  String get exportPdf => 'PDF symboles imprimable';

  @override
  String get exportPdfSub =>
      'Symboles vectoriels nets, quadrillage 10×10 et légende';

  @override
  String get exportSamplePdf => 'Exporter l’aperçu Page 1 gratuit';

  @override
  String get exportFullPdf => 'Exporter le PDF multi-pages complet';

  @override
  String get pdfColorMode => 'Couleur + Symboles';

  @override
  String get pdfMonoMode => 'Symboles noir et blanc';

  @override
  String get skeinListTitle => 'Liste d’échevettes';

  @override
  String skeinsNeeded(Object count) {
    return '$count échevettes';
  }

  @override
  String totalSkeinsSummary(Object colors, Object skeins) {
    return '$skeins échevettes pour $colors couleurs';
  }

  @override
  String checkedProgress(Object checked, Object total) {
    return '$checked sur $total cochées';
  }

  @override
  String get trackerTitle => 'Suivi de broderie';

  @override
  String get allColors => 'Toutes';

  @override
  String get markMode => 'Cocher';

  @override
  String get panMode => 'Déplacer';

  @override
  String get undoAction => 'Annuler';

  @override
  String get showSymbols => 'Symboles';

  @override
  String progressDone(Object percent) {
    return '$percent% brodé';
  }

  @override
  String stitchesRemaining(Object count) {
    return '$count restants';
  }

  @override
  String get paywallTitle => 'Débloquer l’export PDF complet';

  @override
  String get paywallSubtitle =>
      'Achat unique. Fonctionne 100% hors ligne, sans abonnement.';

  @override
  String get paywallBenefitPdf =>
      'PDF vectoriels multi-pages complets prêts à imprimer';

  @override
  String get paywallBenefitSlots =>
      'Modèles enregistrés et suivis actifs illimités';

  @override
  String get paywallBenefitOffline =>
      '100% privé et hors ligne — un seul achat à vie';

  @override
  String get lifetimeProTitle => 'Pro à vie';

  @override
  String get lifetimeProBadge => 'Meilleur choix';

  @override
  String get lifetimeProDesc =>
      'Exports PDF complets et projets illimités à vie';

  @override
  String get pack3Title => 'Pack 3 grilles';

  @override
  String get pack3Desc => 'Débloquez l’export complet de 3 grandes grilles';

  @override
  String usePatternCredit(Object remaining) {
    return 'Utiliser 1 crédit ($remaining restants)';
  }

  @override
  String get priceLoading => 'Chargement…';

  @override
  String get priceUnavailable => 'Indisponible';

  @override
  String get restorePurchases => 'Restaurer les achats';

  @override
  String get freeSampleNote =>
      'Les petites grilles (jusqu’à 60×60) et les aperçus Page 1 sont toujours gratuits.';

  @override
  String get proBadge => 'PRO';

  @override
  String creditsBadge(Object count) {
    return '$count crédits';
  }

  @override
  String get slotLimitReached =>
      'La version gratuite inclut 1 projet actif. Passez à Pro à vie pour un nombre illimité.';

  @override
  String get importOxsError => 'Impossible de lire ce fichier .oxs.';

  @override
  String get exportReady => 'PDF prêt à imprimer ou partager';

  @override
  String get deletePattern => 'Supprimer';

  @override
  String get cancel => 'Annuler';

  @override
  String get close => 'Fermer';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get appearanceSection => 'Apparence';

  @override
  String get warmNightModeTitle => 'Mode nuit chaud';

  @override
  String get warmNightModeSub =>
      'Thème ardoise doux anti-éblouissement pour broder le soir';

  @override
  String get unlockSection => 'Déblocage Pro';

  @override
  String get moreAppsSection => 'Par le créateur d’AidaLens';

  @override
  String get sewLensTitle => 'SewLens — Patrons de couture';

  @override
  String get sewLensDesc =>
      'Transformez vos photos de vêtements en patrons imprimables sur mesure';

  @override
  String get aboutFooter =>
      'AidaLens est une application indépendante, non affiliée à DMC ou Anchor. 100% hors ligne.';

  @override
  String get helpSection => 'Aide et mentions légales';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get supportLabel => 'Assistance';

  @override
  String get rateApp => 'Noter AidaLens';

  @override
  String get linkOpenFailed =>
      'Impossible d’ouvrir ce lien. Veuillez réessayer.';

  @override
  String get restoreSuccess => 'Achats restaurés.';

  @override
  String get restoreNothing => 'Aucun achat précédent à restaurer.';

  @override
  String get restoreFailed =>
      'Impossible de restaurer les achats. Veuillez réessayer.';

  @override
  String get storeUnavailableRetry =>
      'Boutique indisponible — veuillez réessayer.';

  @override
  String get purchaseFailed =>
      'L’achat n’a pas pu être finalisé. Veuillez réessayer.';

  @override
  String get purchaseSuccessLifetime => 'Lifetime Pro est débloqué.';

  @override
  String get purchaseSuccessPack => '3 crédits de motif ont été ajoutés.';
}
