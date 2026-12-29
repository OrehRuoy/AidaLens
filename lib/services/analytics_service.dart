import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Firebase Analytics & Crashlytics wrapper.
/// Gracefully no-ops in local builds and tests when Firebase config files are not yet attached.
class AnalyticsService {
  AnalyticsService._();

  static bool _initialized = false;
  static FirebaseAnalytics? _analytics;

  static Future<void> init() async {
    if (_initialized) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _analytics = FirebaseAnalytics.instance;
      if (!kDebugMode) {
        FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
      }
      _initialized = true;
    } catch (_) {
      // Firebase config not yet provisioned on this branch; no-op cleanly.
      _initialized = false;
    }
  }

  static Future<void> _log(String name, [Map<String, Object>? params]) async {
    if (!_initialized || _analytics == null) return;
    try {
      await _analytics!.logEvent(name: name, parameters: params);
    } catch (_) {}
  }

  static Future<void> logPhotoSelected(String source) =>
      _log('photo_selected', {'source': source});

  static Future<void> logPatternGenerated({
    required int width,
    required int height,
    required int colors,
    required String brand,
    required double antiConfetti,
  }) =>
      _log('pattern_generated', {
        'width': width,
        'height': height,
        'colors': colors,
        'brand': brand,
        'anti_confetti': (antiConfetti * 100).round(),
      });

  static Future<void> logFreeExportUsed({required bool isSample}) =>
      _log('free_export_used', {'is_sample': isSample ? 1 : 0});

  static Future<void> logPaywallViewed(String trigger) =>
      _log('paywall_viewed', {'trigger': trigger});

  static Future<void> logPurchaseCompleted(String sku) =>
      _log('purchase_completed', {'sku': sku});

  static Future<void> logStitchMarked({required int totalCompleted}) =>
      _log('stitch_marked', {'total_completed': totalCompleted});
}
