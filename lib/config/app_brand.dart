/// Single source of truth for app branding, identifiers, and free-tier rules.
class AppBrand {
  AppBrand._();

  static const String displayName = 'AidaLens';
  static const String storeTitle = 'AidaLens: Cross Stitch Maker';
  static const String bundleId = 'com.aidalens.app';
  static const String appStoreId = '6853718820';
  static const String appStoreUrl = 'https://apps.apple.com/app/id$appStoreId';

  /// Public legal and support pages (App Review Guideline 5.1.1(i)).
  static const String privacyPolicyUrl =
      'https://orehruoy.com/AidaLens/privacy.html';
  static const String supportUrl = 'https://orehruoy.com/AidaLens/#support';

  /// Intentional sister-app cross-link (same needlecraft maker).
  static const String sewLensUrl = 'https://apps.apple.com/app/id6830324321';

  /// StoreKit & Google Play Billing product identifiers.
  static const String skuLifetimePro = 'lifetime_pro';
  static const String skuPack3Patterns = 'pack_3_patterns';

  static const Set<String> allProductIds = {skuLifetimePro, skuPack3Patterns};

  /// Free-tier constants:
  /// - Unlimited photo previews, Anti-Confetti tuning, and skein shopping list.
  /// - Small-grid patterns (<= 60x60) or Page-1 sample PDF free.
  /// - 1 active tracking slot free; full multi-page PDF & unlimited slots require unlock.
  static const int maxFreeSmallGrid = 60;
  static const int freeTrackingSlots = 1;

  /// Opens the App Store write-a-review page (Settings "Rate AidaLens").
  static const String writeReviewUrl =
      'https://apps.apple.com/app/id$appStoreId?action=write-review';

  /// Bundled offline assets.
  static const String dmcPaletteAsset = 'assets/palettes/dmc.json';
  static const String anchorPaletteAsset = 'assets/palettes/anchor.json';
  static const String sampleBotanicalAsset =
      'assets/samples/sample_botanical.png';
  static const String sampleCottageCatAsset =
      'assets/samples/sample_cottage_cat.png';
  static const String appIconAsset = 'assets/icon/app_icon_1024.png';
}
