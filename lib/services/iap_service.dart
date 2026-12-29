import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_brand.dart';
import 'analytics_service.dart';

/// User-facing purchase feedback. The UI maps each value to a localized string.
enum IapNotice {
  restoreSuccess,
  restoreNothing,
  restoreFailed,
  storeUnavailable,
  purchaseFailed,
  lifetimeUnlocked,
  packAdded,
}

/// StoreKit / Google Play Billing service for lifetime_pro and pack_3_patterns.
/// Never hardcodes currency or price strings — localized prices come strictly from the store.
class IapService extends ChangeNotifier {
  IapService({
    Future<bool> Function()? isStoreAvailable,
    Future<ProductDetailsResponse> Function(Set<String> ids)? queryProducts,
    Future<bool> Function(PurchaseParam param)? buyConsumable,
    Future<bool> Function(PurchaseParam param)? buyNonConsumable,
    Future<void> Function()? restore,
    Future<void> Function(PurchaseDetails purchase)? completePurchase,
    Stream<List<PurchaseDetails>>? purchaseStream,
    this.restoreGrace = const Duration(seconds: 3),
  })  : _isStoreAvailable = isStoreAvailable,
        _queryProducts = queryProducts,
        _buyConsumable = buyConsumable,
        _buyNonConsumable = buyNonConsumable,
        _restore = restore,
        _completePurchase = completePurchase,
        _purchaseStream = purchaseStream;

  // Resolve the real store lazily so constructing IapService never touches
  // the platform plugin (keeps unit tests independent of StoreKit/Billing).
  final Future<bool> Function()? _isStoreAvailable;
  final Future<ProductDetailsResponse> Function(Set<String> ids)? _queryProducts;
  final Future<bool> Function(PurchaseParam param)? _buyConsumable;
  final Future<bool> Function(PurchaseParam param)? _buyNonConsumable;
  final Future<void> Function()? _restore;
  final Future<void> Function(PurchaseDetails purchase)? _completePurchase;
  final Stream<List<PurchaseDetails>>? _purchaseStream;

  Future<bool> _checkAvailable() =>
      (_isStoreAvailable ?? () => InAppPurchase.instance.isAvailable())();

  Future<ProductDetailsResponse> _query(Set<String> ids) =>
      (_queryProducts ??
          ((Set<String> ids) =>
              InAppPurchase.instance.queryProductDetails(ids)))(ids);

  Future<bool> _buyConsumableProduct(PurchaseParam param) =>
      (_buyConsumable ??
          ((PurchaseParam param) =>
              InAppPurchase.instance.buyConsumable(purchaseParam: param)))(param);

  Future<bool> _buyNonConsumableProduct(PurchaseParam param) =>
      (_buyNonConsumable ??
          ((PurchaseParam param) => InAppPurchase.instance
              .buyNonConsumable(purchaseParam: param)))(param);

  Future<void> _restorePurchases() =>
      (_restore ?? () => InAppPurchase.instance.restorePurchases())();

  Future<void> _complete(PurchaseDetails purchase) =>
      (_completePurchase ??
          ((PurchaseDetails purchase) =>
              InAppPurchase.instance.completePurchase(purchase)))(purchase);

  Stream<List<PurchaseDetails>> get _stream =>
      _purchaseStream ?? InAppPurchase.instance.purchaseStream;

  static const String _keyLifetimePro = 'entitlement_lifetime_pro_v1';
  static const String _keyPatternCredits = 'entitlement_pattern_credits_v1';
  static const String _keyUnlockedIds = 'entitlement_unlocked_pattern_ids_v1';
  static const String _keyProcessedPurchases = 'iap_processed_purchase_ids_v1';
  static const int _maxProcessedPurchases = 100;

  /// How long to wait after restorePurchases() for a restored event to arrive.
  final Duration restoreGrace;

  bool _isLifetimePro = false;
  int _patternCredits = 0;
  final Set<String> _unlockedPatternIds = <String>{};
  final List<String> _processedPurchaseIds = <String>[];

  bool _storeAvailable = false;
  bool _loadingProducts = false;
  bool _purchaseInProgress = false;
  String? _lastError;

  IapNotice? _notice;
  int _noticeSeq = 0;
  int _consumedSeq = 0;

  bool _restoreWaiting = false;
  bool _restoreSawRestored = false;

  final Map<String, ProductDetails> _products = {};
  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;
  bool _disposed = false;

  bool get isLifetimePro => _isLifetimePro;
  int get patternCredits => _patternCredits;
  bool get storeAvailable => _storeAvailable;
  bool get loadingProducts => _loadingProducts;
  bool get purchaseInProgress => _purchaseInProgress;
  String? get lastError => _lastError;

  /// Latest feedback for the UI, or null.
  IapNotice? get notice => _notice;

  /// Increments every time a new [notice] is published.
  int get noticeSeq => _noticeSeq;

  /// Marks notices up to [seq] as shown, so another screen does not repeat them.
  void consumeNotices(int seq) {
    if (seq > _consumedSeq) _consumedSeq = seq;
  }

  bool get hasUnconsumedNotice => _notice != null && _noticeSeq > _consumedSeq;

  /// Localized store price for [sku], or null while loading / unavailable.
  String? localizedPriceFor(String sku) => _products[sku]?.price;

  bool isPatternUnlocked(String patternId, {required bool isSmallGrid}) {
    return _isLifetimePro || isSmallGrid || _unlockedPatternIds.contains(patternId);
  }

  bool canAddTrackingSlot(int currentSavedCount) {
    if (_isLifetimePro) return true;
    return currentSavedCount < AppBrand.freeTrackingSlots;
  }

  void _publish(IapNotice notice) {
    _notice = notice;
    _noticeSeq++;
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> init() async {
    await _loadLocalEntitlements();
    try {
      _storeAvailable = await _checkAvailable();
      if (_storeAvailable) {
        _listenToPurchases();
        await refreshProducts();
      }
    } catch (_) {
      _storeAvailable = false;
    }
    _safeNotify();
  }

  void _listenToPurchases() {
    _purchaseSub ??= _stream.listen(
      _onPurchaseUpdated,
      onError: (Object err) {
        _lastError = err.toString();
        _purchaseInProgress = false;
        _publish(IapNotice.purchaseFailed);
        _safeNotify();
      },
    );
  }

  Future<void> refreshProducts() async {
    if (!_storeAvailable) return;
    _loadingProducts = true;
    _safeNotify();
    try {
      final response = await _query(AppBrand.allProductIds);
      for (final p in response.productDetails) {
        _products[p.id] = p;
      }
    } catch (e) {
      _lastError = e.toString();
    } finally {
      _loadingProducts = false;
      _safeNotify();
    }
  }

  /// Re-checks store availability and reloads products in the background.
  Future<void> _retryStore() async {
    try {
      if (!_storeAvailable) {
        _storeAvailable = await _checkAvailable();
        if (_storeAvailable) _listenToPurchases();
      }
      if (_storeAvailable) await refreshProducts();
    } catch (_) {
      _storeAvailable = false;
    }
    _safeNotify();
  }

  Future<bool> buyProduct(String sku) async {
    final product = _products[sku];
    if (!_storeAvailable || product == null) {
      _lastError = 'store_unavailable';
      _publish(IapNotice.storeUnavailable);
      _safeNotify();
      unawaited(_retryStore());
      return false;
    }
    _purchaseInProgress = true;
    _lastError = null;
    _safeNotify();

    try {
      final param = PurchaseParam(productDetails: product);
      final bool started;
      if (sku == AppBrand.skuPack3Patterns) {
        started = await _buyConsumableProduct(param);
      } else {
        started = await _buyNonConsumableProduct(param);
      }
      if (!started) {
        // The store did not open a purchase, so no stream event will arrive.
        _purchaseInProgress = false;
        _safeNotify();
      }
      return started;
    } catch (e) {
      _purchaseInProgress = false;
      _lastError = e.toString();
      _publish(IapNotice.purchaseFailed);
      _safeNotify();
      return false;
    }
  }

  Future<void> restorePurchases() async {
    if (_purchaseInProgress) return;
    if (!_storeAvailable) {
      _lastError = 'store_unavailable';
      _publish(IapNotice.restoreFailed);
      _safeNotify();
      unawaited(_retryStore());
      return;
    }
    _purchaseInProgress = true;
    _lastError = null;
    _restoreWaiting = true;
    _restoreSawRestored = false;
    _safeNotify();
    try {
      await _restorePurchases();
      // Restored purchases arrive on the purchase stream shortly afterwards.
      if (!_restoreSawRestored && restoreGrace > Duration.zero) {
        await Future<void>.delayed(restoreGrace);
      }
      if (_restoreSawRestored) {
        _publish(IapNotice.restoreSuccess);
      } else if (_lastError != null) {
        _publish(IapNotice.restoreFailed);
      } else {
        _publish(IapNotice.restoreNothing);
      }
    } catch (e) {
      _lastError = e.toString();
      _publish(IapNotice.restoreFailed);
    } finally {
      _restoreWaiting = false;
      _purchaseInProgress = false;
      _safeNotify();
    }
  }

  Future<bool> spendCreditToUnlock(String patternId) async {
    if (_isLifetimePro || _unlockedPatternIds.contains(patternId)) return true;
    if (_patternCredits <= 0) return false;
    _patternCredits--;
    _unlockedPatternIds.add(patternId);
    await _saveLocalEntitlements();
    _safeNotify();
    return true;
  }

  /// Test-friendly helper to set entitlements in unit/widget tests.
  @visibleForTesting
  void setTestEntitlements({bool? lifetimePro, int? credits}) {
    if (lifetimePro != null) _isLifetimePro = lifetimePro;
    if (credits != null) _patternCredits = credits;
    notifyListeners();
  }

  /// Test-friendly helper to mark the store as available with loaded products.
  @visibleForTesting
  void setTestStore({required bool available, List<ProductDetails>? products}) {
    _storeAvailable = available;
    for (final p in products ?? const <ProductDetails>[]) {
      _products[p.id] = p;
    }
  }

  /// Test-friendly helper to reload saved entitlements without touching the store.
  @visibleForTesting
  Future<void> loadSavedEntitlements() => _loadLocalEntitlements();

  /// Test-friendly entry point for purchase stream events.
  @visibleForTesting
  Future<void> handlePurchaseUpdates(List<PurchaseDetails> purchases) =>
      _onPurchaseUpdated(purchases);

  Future<void> _onPurchaseUpdated(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.status == PurchaseStatus.pending) {
        _purchaseInProgress = true;
        continue;
      }
      try {
        if (p.status == PurchaseStatus.purchased ||
            p.status == PurchaseStatus.restored) {
          final granted = await _grantProduct(p.productID, p.purchaseID);
          if (p.status == PurchaseStatus.restored && _restoreWaiting) {
            _restoreSawRestored = true;
          }
          if (granted) {
            await AnalyticsService.logPurchaseCompleted(p.productID);
            if (p.status == PurchaseStatus.purchased) {
              if (p.productID == AppBrand.skuLifetimePro) {
                _publish(IapNotice.lifetimeUnlocked);
              } else if (p.productID == AppBrand.skuPack3Patterns) {
                _publish(IapNotice.packAdded);
              }
            }
          }
        } else if (p.status == PurchaseStatus.error) {
          _lastError = p.error?.message ?? 'purchase_error';
          _publish(IapNotice.purchaseFailed);
        }
        // PurchaseStatus.canceled: no message needed.
      } catch (e) {
        _lastError = e.toString();
      } finally {
        if (p.pendingCompletePurchase) {
          try {
            await _complete(p);
          } catch (_) {}
        }
        if (!_restoreWaiting) _purchaseInProgress = false;
      }
    }
    _safeNotify();
  }

  /// Grants [sku]. Returns false when a consumable delivery was already granted.
  Future<bool> _grantProduct(String sku, String? purchaseId) async {
    if (sku == AppBrand.skuLifetimePro) {
      _isLifetimePro = true;
    } else if (sku == AppBrand.skuPack3Patterns) {
      final id = purchaseId?.trim() ?? '';
      if (id.isNotEmpty) {
        if (_processedPurchaseIds.contains(id)) return false;
        _processedPurchaseIds.add(id);
        if (_processedPurchaseIds.length > _maxProcessedPurchases) {
          _processedPurchaseIds.removeRange(
            0,
            _processedPurchaseIds.length - _maxProcessedPurchases,
          );
        }
      }
      _patternCredits += 3;
    } else {
      return false;
    }
    await _saveLocalEntitlements();
    return true;
  }

  Future<void> _loadLocalEntitlements() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isLifetimePro = prefs.getBool(_keyLifetimePro) ?? false;
      _patternCredits = prefs.getInt(_keyPatternCredits) ?? 0;
      final ids = prefs.getStringList(_keyUnlockedIds) ?? const [];
      _unlockedPatternIds
        ..clear()
        ..addAll(ids);
      _processedPurchaseIds
        ..clear()
        ..addAll(prefs.getStringList(_keyProcessedPurchases) ?? const []);
    } catch (_) {}
  }

  Future<void> _saveLocalEntitlements() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyLifetimePro, _isLifetimePro);
      await prefs.setInt(_keyPatternCredits, _patternCredits);
      await prefs.setStringList(_keyUnlockedIds, _unlockedPatternIds.toList());
      await prefs.setStringList(_keyProcessedPurchases, _processedPurchaseIds);
    } catch (_) {}
  }

  @override
  void dispose() {
    _disposed = true;
    _purchaseSub?.cancel();
    super.dispose();
  }
}
