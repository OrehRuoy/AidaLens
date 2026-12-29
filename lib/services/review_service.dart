import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_brand.dart';

/// Triggers the native OS in-app review prompt at most once:
/// ONLY after the user completes their first PDF export OR marks >= 50 stitches.
/// Never shows a custom Yes/No pre-prompt.
class ReviewService {
  ReviewService._();

  static Future<void> openStoreListing() =>
      InAppReview.instance.openStoreListing(appStoreId: AppBrand.appStoreId);

  static const String _prefKey = 'review_prompt_requested_v1';

  static bool shouldPrompt({
    required bool alreadyRequested,
    required bool completedExport,
    required int totalStitchesMarked,
  }) {
    if (alreadyRequested) return false;
    return completedExport ||
        totalStitchesMarked >= AppBrand.reviewStitchThreshold;
  }

  static Future<void> maybePrompt({
    bool completedExport = false,
    int totalStitchesMarked = 0,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final already = prefs.getBool(_prefKey) ?? false;
      if (!shouldPrompt(
        alreadyRequested: already,
        completedExport: completedExport,
        totalStitchesMarked: totalStitchesMarked,
      )) {
        return;
      }

      final review = InAppReview.instance;
      if (await review.isAvailable()) {
        await prefs.setBool(_prefKey, true);
        await review.requestReview();
      }
    } catch (_) {
      // Ignore on unsupported platforms or tests.
    }
  }
}
