// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AidaLens';

  @override
  String get homeGreeting => 'Turn any photo into a clean stitch chart';

  @override
  String get homeSubhead =>
      '100% offline • Real DMC & Anchor threads • No subscription';

  @override
  String get startFromPhoto => 'Start from Photo';

  @override
  String get startFromPhotoSub => 'Pick from gallery or snap a fresh photo';

  @override
  String get pickGallery => 'Photo Library';

  @override
  String get pickCamera => 'Camera';

  @override
  String get importOxs => 'Import .OXS Chart';

  @override
  String get importOxsSub => 'Open standard .oxs cross-stitch files';

  @override
  String get trySampleTitle => 'Try a Sample Pattern';

  @override
  String get sampleBotanical => 'Poppy & Eucalyptus';

  @override
  String get sampleCottageCat => 'Cottage Tabby';

  @override
  String get savedPatternsTitle => 'Your Patterns';

  @override
  String get savedPatternsEmpty =>
      'Patterns you save will appear here with live stitch progress.';

  @override
  String get nightModeTooltip => 'Toggle warm night mode';

  @override
  String get stepPick => '1. Photo';

  @override
  String get stepTune => '2. Tune';

  @override
  String get stepStitch => '3. Stitch';

  @override
  String get tuneTitle => 'Tune Your Pattern';

  @override
  String get gridSizeLabel => 'Grid Size';

  @override
  String get fabricCountLabel => 'Fabric Count';

  @override
  String get maxColorsLabel => 'Max Colors';

  @override
  String get antiConfettiLabel => 'Anti-Confetti';

  @override
  String get antiConfettiHint =>
      'Merges stray 1–2 stitch speckles for cleaner stitching';

  @override
  String get threadBrandLabel => 'Thread Brand';

  @override
  String get adjustmentsLabel => 'Light & Crop';

  @override
  String get brightnessLabel => 'Brightness';

  @override
  String get contrastLabel => 'Contrast';

  @override
  String get cropSquare => 'Square';

  @override
  String get cropFull => 'Original';

  @override
  String get cropTight => 'Zoom In';

  @override
  String get finishedSizeLabel => 'Finished Size';

  @override
  String colorsUsed(Object count) {
    return '$count colors';
  }

  @override
  String stitchesCount(Object count) {
    return '$count stitches';
  }

  @override
  String confettiCount(Object count) {
    return '$count stray speckles';
  }

  @override
  String get continueToPattern => 'Save & Open Pattern';

  @override
  String get generatingPattern => 'Matching thread shades…';

  @override
  String get hubTitle => 'Pattern Studio';

  @override
  String get openTracker => 'Tap-to-Mark Tracker';

  @override
  String get openTrackerSub =>
      'Zoomable chart • Highlight one color • Track progress';

  @override
  String get openSkeinList => 'Skein Shopping List';

  @override
  String get openSkeinListSub =>
      'Exact thread codes & skeins for your Aida count';

  @override
  String get exportPdf => 'Printable Symbol PDF';

  @override
  String get exportPdfSub => 'Crisp vector symbols, 10×10 grid & thread legend';

  @override
  String get exportSamplePdf => 'Export Free Page-1 Sample';

  @override
  String get exportFullPdf => 'Export Full Multi-Page PDF';

  @override
  String get pdfColorMode => 'Color + Symbols';

  @override
  String get pdfMonoMode => 'Monochrome Symbols';

  @override
  String get skeinListTitle => 'Skein Shopping List';

  @override
  String skeinsNeeded(Object count) {
    return '$count skeins';
  }

  @override
  String totalSkeinsSummary(Object colors, Object skeins) {
    return '$skeins skeins across $colors colors';
  }

  @override
  String checkedProgress(Object checked, Object total) {
    return '$checked of $total collected';
  }

  @override
  String get trackerTitle => 'Stitch Tracker';

  @override
  String get allColors => 'All Colors';

  @override
  String get markMode => 'Mark';

  @override
  String get panMode => 'Pan';

  @override
  String get undoAction => 'Undo';

  @override
  String get showSymbols => 'Symbols';

  @override
  String progressDone(Object percent) {
    return '$percent% done';
  }

  @override
  String stitchesRemaining(Object count) {
    return '$count left';
  }

  @override
  String get paywallTitle => 'Unlock Full Pattern Exports';

  @override
  String get paywallSubtitle =>
      'One-time unlock. Works completely offline with no subscription.';

  @override
  String get paywallBenefitPdf =>
      'Full multi-page printable vector symbol PDFs';

  @override
  String get paywallBenefitSlots =>
      'Unlimited saved patterns & active progress trackers';

  @override
  String get paywallBenefitOffline =>
      '100% private & offline — pay once, stitch forever';

  @override
  String get lifetimeProTitle => 'Lifetime Pro';

  @override
  String get lifetimeProBadge => 'Best Value';

  @override
  String get lifetimeProDesc =>
      'Unlimited full PDF exports & tracking slots forever';

  @override
  String get pack3Title => '3-Pattern Pack';

  @override
  String get pack3Desc => 'Unlock full exports for any 3 large patterns';

  @override
  String usePatternCredit(Object remaining) {
    return 'Use 1 Pattern Credit ($remaining left)';
  }

  @override
  String get priceLoading => 'Loading price…';

  @override
  String get priceUnavailable => 'Unavailable';

  @override
  String get restorePurchases => 'Restore Purchases';

  @override
  String get freeSampleNote =>
      'Small grids (up to 60×60) and Page-1 samples are always free.';

  @override
  String get proBadge => 'PRO';

  @override
  String creditsBadge(Object count) {
    return '$count credits';
  }

  @override
  String get slotLimitReached =>
      'Free tier includes 1 active tracking slot. Unlock Lifetime Pro for unlimited projects.';

  @override
  String get importOxsError => 'Could not read that .oxs chart file.';

  @override
  String get exportReady => 'PDF ready to print or share';

  @override
  String get deletePattern => 'Remove';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get warmNightModeTitle => 'Warm Night Mode';

  @override
  String get warmNightModeSub =>
      'Low-glare warm slate theme for evening stitching';

  @override
  String get unlockSection => 'Pro Unlock';

  @override
  String get moreAppsSection => 'From the Maker of AidaLens';

  @override
  String get sewLensTitle => 'SewLens — Sewing Patterns';

  @override
  String get sewLensDesc =>
      'Turn clothing photos into custom-fit printable sewing patterns';

  @override
  String get aboutFooter =>
      'AidaLens is an independent app, not affiliated with DMC or Anchor. Works 100% offline.';

  @override
  String get helpSection => 'Help & Legal';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get supportLabel => 'Support';

  @override
  String get rateApp => 'Rate AidaLens';

  @override
  String get linkOpenFailed => 'Couldn\'t open that link. Please try again.';

  @override
  String get restoreSuccess => 'Purchases restored.';

  @override
  String get restoreNothing => 'No previous purchases found to restore.';

  @override
  String get restoreFailed => 'Couldn\'t restore purchases. Please try again.';

  @override
  String get storeUnavailableRetry => 'Store unavailable — please try again.';

  @override
  String get purchaseFailed =>
      'The purchase couldn\'t be completed. Please try again.';

  @override
  String get purchaseSuccessLifetime => 'Lifetime Pro is unlocked.';

  @override
  String get purchaseSuccessPack => '3 pattern credits added.';
}
