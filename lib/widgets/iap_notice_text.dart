import '../l10n/app_localizations.dart';
import '../services/iap_service.dart';

/// Localized text for a purchase feedback notice.
String iapNoticeText(AppLocalizations l10n, IapNotice notice) {
  switch (notice) {
    case IapNotice.restoreSuccess:
      return l10n.restoreSuccess;
    case IapNotice.restoreNothing:
      return l10n.restoreNothing;
    case IapNotice.restoreFailed:
      return l10n.restoreFailed;
    case IapNotice.storeUnavailable:
      return l10n.storeUnavailableRetry;
    case IapNotice.purchaseFailed:
      return l10n.purchaseFailed;
    case IapNotice.lifetimeUnlocked:
      return l10n.purchaseSuccessLifetime;
    case IapNotice.packAdded:
      return l10n.purchaseSuccessPack;
  }
}

bool isPurchaseSuccessNotice(IapNotice notice) =>
    notice == IapNotice.lifetimeUnlocked || notice == IapNotice.packAdded;
