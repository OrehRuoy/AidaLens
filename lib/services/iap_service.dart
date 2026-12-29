import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_brand.dart';
import 'analytics_service.dart';

/// StoreKit / Google Play Billing service for lifetime_pro and pack_3_patterns.
/// Never hardcodes currency or price strings — localized prices come strictly from the store.
class IapService extends ChangeNotifier {
  IapService();

  static const String _keyLifetimePro = 'entitlement_lifetime_pro_v1';
  static const String _keyPatternCredits = 'entitlement_pattern_credits_v1';
  static const String _keyUnlockedIds = 'entitlement_unlocked_pattern_ids_v1';

  bool _isLifetimePro = false;
  int _patternCredits = 0;
  final Set<String> _unlockedPatternIds = <String>{};

  bool _storeAvailable = false;
  bool _loadingProducts = false;
  bool _purchaseInProgress = false;
  String? _lastError;

  final Map<String, ProductDetails> _products = {};
  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;

  bool get isLifetimePro => _isLifetimePro;
  int get patternCredits => _patternCredits;
  bool get storeAvailable => _storeAvailable;
  bool get loadingProducts => _loadingProducts;
  bool get purchaseInProgress => _purchaseInProgress;
  String? get lastError => _lastError;

  /// Localized store price for [sku], or null while loading / unavailable.
  String? localizedPriceFor(String sku) => _products[sku]?.price;

  bool isPatternUnlocked(String patternId, {required bool isSmallGrid}) {
    return _isLifetimePro || isSmallGrid || _unlockedPatternIds.contains(patternId);
  }

  bool canAddTrackingSlot(int currentSavedCount) {
    if (_isLifetimePro) return true;
    return currentSavedCount < AppBrand.freeTrackingSlots;
  }

  Future<void> init() async {
    await _loadLocalEntitlements();
    try {
      final iap = InAppPurchase.instance;
      _storeAvailable = await iap.isAvailable();
      if (_storeAvailable) {
        _purchaseSub = iap.purchaseStream.listen(
          _onPurchaseUpdated,
          onError: (Object err) {
            _lastError = err.toString();
            _purchaseInProgress = false;
            notifyListeners();
          },
        );
        await refreshProducts();
      }
    } catch (_) {
      _storeAvailable = false;
    }
    notifyListeners();
  }

  Future<void> refreshProducts() async {
    if (!_storeAvailable) return;
    _loadingProducts = true;
    notifyListeners();
    try {
      final response = await InAppPurchase.instance
          .queryProductDetails(AppBrand.allProductIds);
      for (final p in response.productDetails) {
        _products[p.id] = p;
      }
    } catch (e) {
      _lastError = e.toString();
    } finally {
      _loadingProducts = false;
      notifyListeners();
    }
  }

  Future<bool> buyProduct(String sku) async {
    final product = _products[sku];
    if (!_storeAvailable || product == null) {
      _lastError = 'store_unavailable';
      notifyListeners();
      return false;
    }
    _purchaseInProgress = true;
    _lastError = null;
    notifyListeners();

    final param = PurchaseParam(productDetails: product);
    if (sku == AppBrand.skuPack3Patterns) {
      return InAppPurchase.instance.buyConsumable(purchaseParam: param);
    }
    return InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
  }

  Future<void> restorePurchases() async {
    if (!_storeAvailable) return;
    _purchaseInProgress = true;
    notifyListeners();
    try {
      await InAppPurchase.instance.restorePurchases();
    } finally {
      _purchaseInProgress = false;
      notifyListeners();
    }
  }

  Future<bool> spendCreditToUnlock(String patternId) async {
    if (_isLifetimePro || _unlockedPatternIds.contains(patternId)) return true;
    if (_patternCredits <= 0) return false;
    _patternCredits--;
    _unlockedPatternIds.add(patternId);
    await _saveLocalEntitlements();
    notifyListeners();
    return true;
  }

  /// Test-friendly helper to set entitlements in unit/widget tests.
  @visibleForTesting
  void setTestEntitlements({bool? lifetimePro, int? credits}) {
    if (lifetimePro != null) _isLifetimePro = lifetimePro;
    if (credits != null) _patternCredits = credits;
    notifyListeners();
  }

  Future<void> _onPurchaseUpdated(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.status == PurchaseStatus.pending) {
        _purchaseInProgress = true;
      } else {
        if (p.status == PurchaseStatus.purchased ||
            p.status == PurchaseStatus.restored) {
          await _grantProduct(p.productID);
          await AnalyticsService.logPurchaseCompleted(p.productID);
        } else if (p.status == PurchaseStatus.error) {
          _lastError = p.error?.message;
        }
        if (p.pendingCompletePurchase) {
          await InAppPurchase.instance.completePurchase(p);
        }
        _purchaseInProgress = false;
      }
    }
    notifyListeners();
  }

  Future<void> _grantProduct(String sku) async {
    if (sku == AppBrand.skuLifetimePro) {
      _isLifetimePro = true;
    } else if (sku == AppBrand.skuPack3Patterns) {
      _patternCredits += 3;
    }
    await _saveLocalEntitlements();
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
    } catch (_) {}
  }

  Future<void> _saveLocalEntitlements() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyLifetimePro, _isLifetimePro);
      await prefs.setInt(_keyPatternCredits, _patternCredits);
      await prefs.setStringList(_keyUnlockedIds, _unlockedPatternIds.toList());
    } catch (_) {}
  }

  @override
  void dispose() {
    _purchaseSub?.cancel();
    super.dispose();
  }
}
