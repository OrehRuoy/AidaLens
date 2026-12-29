import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('pt', 'BR'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'AidaLens'**
  String get appTitle;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Turn any photo into a clean stitch chart'**
  String get homeGreeting;

  /// No description provided for @homeSubhead.
  ///
  /// In en, this message translates to:
  /// **'100% offline • Real DMC & Anchor threads • No subscription'**
  String get homeSubhead;

  /// No description provided for @startFromPhoto.
  ///
  /// In en, this message translates to:
  /// **'Start from Photo'**
  String get startFromPhoto;

  /// No description provided for @startFromPhotoSub.
  ///
  /// In en, this message translates to:
  /// **'Pick from gallery or snap a fresh photo'**
  String get startFromPhotoSub;

  /// No description provided for @pickGallery.
  ///
  /// In en, this message translates to:
  /// **'Photo Library'**
  String get pickGallery;

  /// No description provided for @pickCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get pickCamera;

  /// No description provided for @importOxs.
  ///
  /// In en, this message translates to:
  /// **'Import .OXS Chart'**
  String get importOxs;

  /// No description provided for @importOxsSub.
  ///
  /// In en, this message translates to:
  /// **'Open standard .oxs cross-stitch files'**
  String get importOxsSub;

  /// No description provided for @trySampleTitle.
  ///
  /// In en, this message translates to:
  /// **'Try a Sample Pattern'**
  String get trySampleTitle;

  /// No description provided for @sampleBotanical.
  ///
  /// In en, this message translates to:
  /// **'Poppy & Eucalyptus'**
  String get sampleBotanical;

  /// No description provided for @sampleCottageCat.
  ///
  /// In en, this message translates to:
  /// **'Cottage Tabby'**
  String get sampleCottageCat;

  /// No description provided for @savedPatternsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Patterns'**
  String get savedPatternsTitle;

  /// No description provided for @savedPatternsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Patterns you save will appear here with live stitch progress.'**
  String get savedPatternsEmpty;

  /// No description provided for @nightModeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Toggle warm night mode'**
  String get nightModeTooltip;

  /// No description provided for @stepPick.
  ///
  /// In en, this message translates to:
  /// **'1. Photo'**
  String get stepPick;

  /// No description provided for @stepTune.
  ///
  /// In en, this message translates to:
  /// **'2. Tune'**
  String get stepTune;

  /// No description provided for @stepStitch.
  ///
  /// In en, this message translates to:
  /// **'3. Stitch'**
  String get stepStitch;

  /// No description provided for @tuneTitle.
  ///
  /// In en, this message translates to:
  /// **'Tune Your Pattern'**
  String get tuneTitle;

  /// No description provided for @gridSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Grid Size'**
  String get gridSizeLabel;

  /// No description provided for @fabricCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Fabric Count'**
  String get fabricCountLabel;

  /// No description provided for @maxColorsLabel.
  ///
  /// In en, this message translates to:
  /// **'Max Colors'**
  String get maxColorsLabel;

  /// No description provided for @antiConfettiLabel.
  ///
  /// In en, this message translates to:
  /// **'Anti-Confetti'**
  String get antiConfettiLabel;

  /// No description provided for @antiConfettiHint.
  ///
  /// In en, this message translates to:
  /// **'Merges stray 1–2 stitch speckles for cleaner stitching'**
  String get antiConfettiHint;

  /// No description provided for @threadBrandLabel.
  ///
  /// In en, this message translates to:
  /// **'Thread Brand'**
  String get threadBrandLabel;

  /// No description provided for @adjustmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Light & Crop'**
  String get adjustmentsLabel;

  /// No description provided for @brightnessLabel.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get brightnessLabel;

  /// No description provided for @contrastLabel.
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get contrastLabel;

  /// No description provided for @cropSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get cropSquare;

  /// No description provided for @cropFull.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get cropFull;

  /// No description provided for @cropTight.
  ///
  /// In en, this message translates to:
  /// **'Zoom In'**
  String get cropTight;

  /// No description provided for @finishedSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Finished Size'**
  String get finishedSizeLabel;

  /// No description provided for @colorsUsed.
  ///
  /// In en, this message translates to:
  /// **'{count} colors'**
  String colorsUsed(Object count);

  /// No description provided for @stitchesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} stitches'**
  String stitchesCount(Object count);

  /// No description provided for @confettiCount.
  ///
  /// In en, this message translates to:
  /// **'{count} stray speckles'**
  String confettiCount(Object count);

  /// No description provided for @continueToPattern.
  ///
  /// In en, this message translates to:
  /// **'Save & Open Pattern'**
  String get continueToPattern;

  /// No description provided for @generatingPattern.
  ///
  /// In en, this message translates to:
  /// **'Matching thread shades…'**
  String get generatingPattern;

  /// No description provided for @hubTitle.
  ///
  /// In en, this message translates to:
  /// **'Pattern Studio'**
  String get hubTitle;

  /// No description provided for @openTracker.
  ///
  /// In en, this message translates to:
  /// **'Tap-to-Mark Tracker'**
  String get openTracker;

  /// No description provided for @openTrackerSub.
  ///
  /// In en, this message translates to:
  /// **'Zoomable chart • Highlight one color • Track progress'**
  String get openTrackerSub;

  /// No description provided for @openSkeinList.
  ///
  /// In en, this message translates to:
  /// **'Skein Shopping List'**
  String get openSkeinList;

  /// No description provided for @openSkeinListSub.
  ///
  /// In en, this message translates to:
  /// **'Exact thread codes & skeins for your Aida count'**
  String get openSkeinListSub;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Printable Symbol PDF'**
  String get exportPdf;

  /// No description provided for @exportPdfSub.
  ///
  /// In en, this message translates to:
  /// **'Crisp vector symbols, 10×10 grid & thread legend'**
  String get exportPdfSub;

  /// No description provided for @exportSamplePdf.
  ///
  /// In en, this message translates to:
  /// **'Export Free Page-1 Sample'**
  String get exportSamplePdf;

  /// No description provided for @exportFullPdf.
  ///
  /// In en, this message translates to:
  /// **'Export Full Multi-Page PDF'**
  String get exportFullPdf;

  /// No description provided for @pdfColorMode.
  ///
  /// In en, this message translates to:
  /// **'Color + Symbols'**
  String get pdfColorMode;

  /// No description provided for @pdfMonoMode.
  ///
  /// In en, this message translates to:
  /// **'Monochrome Symbols'**
  String get pdfMonoMode;

  /// No description provided for @skeinListTitle.
  ///
  /// In en, this message translates to:
  /// **'Skein Shopping List'**
  String get skeinListTitle;

  /// No description provided for @skeinsNeeded.
  ///
  /// In en, this message translates to:
  /// **'{count} skeins'**
  String skeinsNeeded(Object count);

  /// No description provided for @totalSkeinsSummary.
  ///
  /// In en, this message translates to:
  /// **'{skeins} skeins across {colors} colors'**
  String totalSkeinsSummary(Object colors, Object skeins);

  /// No description provided for @checkedProgress.
  ///
  /// In en, this message translates to:
  /// **'{checked} of {total} collected'**
  String checkedProgress(Object checked, Object total);

  /// No description provided for @trackerTitle.
  ///
  /// In en, this message translates to:
  /// **'Stitch Tracker'**
  String get trackerTitle;

  /// No description provided for @allColors.
  ///
  /// In en, this message translates to:
  /// **'All Colors'**
  String get allColors;

  /// No description provided for @markMode.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get markMode;

  /// No description provided for @panMode.
  ///
  /// In en, this message translates to:
  /// **'Pan'**
  String get panMode;

  /// No description provided for @undoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// No description provided for @showSymbols.
  ///
  /// In en, this message translates to:
  /// **'Symbols'**
  String get showSymbols;

  /// No description provided for @progressDone.
  ///
  /// In en, this message translates to:
  /// **'{percent}% done'**
  String progressDone(Object percent);

  /// No description provided for @stitchesRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String stitchesRemaining(Object count);

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock Full Pattern Exports'**
  String get paywallTitle;

  /// No description provided for @paywallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'One-time unlock. Works completely offline with no subscription.'**
  String get paywallSubtitle;

  /// No description provided for @paywallBenefitPdf.
  ///
  /// In en, this message translates to:
  /// **'Full multi-page printable vector symbol PDFs'**
  String get paywallBenefitPdf;

  /// No description provided for @paywallBenefitSlots.
  ///
  /// In en, this message translates to:
  /// **'Unlimited saved patterns & active progress trackers'**
  String get paywallBenefitSlots;

  /// No description provided for @paywallBenefitOffline.
  ///
  /// In en, this message translates to:
  /// **'100% private & offline — pay once, stitch forever'**
  String get paywallBenefitOffline;

  /// No description provided for @lifetimeProTitle.
  ///
  /// In en, this message translates to:
  /// **'Lifetime Pro'**
  String get lifetimeProTitle;

  /// No description provided for @lifetimeProBadge.
  ///
  /// In en, this message translates to:
  /// **'Best Value'**
  String get lifetimeProBadge;

  /// No description provided for @lifetimeProDesc.
  ///
  /// In en, this message translates to:
  /// **'Unlimited full PDF exports & tracking slots forever'**
  String get lifetimeProDesc;

  /// No description provided for @pack3Title.
  ///
  /// In en, this message translates to:
  /// **'3-Pattern Pack'**
  String get pack3Title;

  /// No description provided for @pack3Desc.
  ///
  /// In en, this message translates to:
  /// **'Unlock full exports for any 3 large patterns'**
  String get pack3Desc;

  /// No description provided for @usePatternCredit.
  ///
  /// In en, this message translates to:
  /// **'Use 1 Pattern Credit ({remaining} left)'**
  String usePatternCredit(Object remaining);

  /// No description provided for @priceLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading price…'**
  String get priceLoading;

  /// No description provided for @priceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get priceUnavailable;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get restorePurchases;

  /// No description provided for @freeSampleNote.
  ///
  /// In en, this message translates to:
  /// **'Small grids (up to 60×60) and Page-1 samples are always free.'**
  String get freeSampleNote;

  /// No description provided for @proBadge.
  ///
  /// In en, this message translates to:
  /// **'PRO'**
  String get proBadge;

  /// No description provided for @creditsBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} credits'**
  String creditsBadge(Object count);

  /// No description provided for @slotLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Free tier includes 1 active tracking slot. Unlock Lifetime Pro for unlimited projects.'**
  String get slotLimitReached;

  /// No description provided for @importOxsError.
  ///
  /// In en, this message translates to:
  /// **'Could not read that .oxs chart file.'**
  String get importOxsError;

  /// No description provided for @exportReady.
  ///
  /// In en, this message translates to:
  /// **'PDF ready to print or share'**
  String get exportReady;

  /// No description provided for @deletePattern.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get deletePattern;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @appearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSection;

  /// No description provided for @warmNightModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Warm Night Mode'**
  String get warmNightModeTitle;

  /// No description provided for @warmNightModeSub.
  ///
  /// In en, this message translates to:
  /// **'Low-glare warm slate theme for evening stitching'**
  String get warmNightModeSub;

  /// No description provided for @unlockSection.
  ///
  /// In en, this message translates to:
  /// **'Pro Unlock'**
  String get unlockSection;

  /// No description provided for @moreAppsSection.
  ///
  /// In en, this message translates to:
  /// **'From the Maker of AidaLens'**
  String get moreAppsSection;

  /// No description provided for @sewLensTitle.
  ///
  /// In en, this message translates to:
  /// **'SewLens — Sewing Patterns'**
  String get sewLensTitle;

  /// No description provided for @sewLensDesc.
  ///
  /// In en, this message translates to:
  /// **'Turn clothing photos into custom-fit printable sewing patterns'**
  String get sewLensDesc;

  /// No description provided for @aboutFooter.
  ///
  /// In en, this message translates to:
  /// **'AidaLens is an independent app, not affiliated with DMC or Anchor. Works 100% offline.'**
  String get aboutFooter;

  /// No description provided for @helpSection.
  ///
  /// In en, this message translates to:
  /// **'Help & Legal'**
  String get helpSection;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @supportLabel.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportLabel;

  /// No description provided for @rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate AidaLens'**
  String get rateApp;

  /// No description provided for @linkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open that link. Please try again.'**
  String get linkOpenFailed;

  /// No description provided for @restoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored.'**
  String get restoreSuccess;

  /// No description provided for @restoreNothing.
  ///
  /// In en, this message translates to:
  /// **'No previous purchases found to restore.'**
  String get restoreNothing;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore purchases. Please try again.'**
  String get restoreFailed;

  /// No description provided for @storeUnavailableRetry.
  ///
  /// In en, this message translates to:
  /// **'Store unavailable — please try again.'**
  String get storeUnavailableRetry;

  /// No description provided for @purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase couldn\'t be completed. Please try again.'**
  String get purchaseFailed;

  /// No description provided for @purchaseSuccessLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime Pro is unlocked.'**
  String get purchaseSuccessLifetime;

  /// No description provided for @purchaseSuccessPack.
  ///
  /// In en, this message translates to:
  /// **'3 pattern credits added.'**
  String get purchaseSuccessPack;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'ko',
    'pt',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
