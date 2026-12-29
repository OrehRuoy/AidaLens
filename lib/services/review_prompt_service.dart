import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Native in-app review gating for AidaLens.
///
/// Rules:
/// - Never on the first session ([sessionCount] must be >= 2).
/// - From session 2 on, ask once after the 2nd completed pattern export
///   OR after 20+ stitches have been marked in the tracker.
/// - Once asked, never ask again (persisted guard), so it never spams.
/// - Always the native OS prompt; never a custom rating pre-prompt dialog.
///
/// [requestReview] and [isAvailable] are injectable so unit tests stay
/// deterministic and never touch the platform channel.
class ReviewPromptService {
  ReviewPromptService({
    Future<bool> Function()? isAvailable,
    Future<void> Function()? requestReview,
    DateTime Function()? clock,
  })  : _isAvailable = isAvailable ?? _defaultIsAvailable,
        _requestReview = requestReview ?? _defaultRequestReview,
        _clock = clock ?? DateTime.now;

  /// Shared instance used by the app.
  static final ReviewPromptService instance = ReviewPromptService();

  static const int minSessions = 2;
  static const int exportMilestone = 2;
  static const int stitchMilestone = 20;

  static const String sessionCountKey = 'review_session_count_v2';
  static const String completedExportsKey = 'review_completed_exports_v2';
  static const String trackedStitchesKey = 'review_tracked_stitches_v2';
  static const String promptedKey = 'review_prompt_requested_v2';
  static const String lastPromptedAtKey = 'review_last_prompted_at_ms_v2';

  final Future<bool> Function() _isAvailable;
  final Future<void> Function() _requestReview;
  final DateTime Function() _clock;

  static Future<bool> _defaultIsAvailable() => InAppReview.instance.isAvailable();

  static Future<void> _defaultRequestReview() =>
      InAppReview.instance.requestReview();

  /// Pure decision function (no I/O), handy for tests.
  static bool shouldPrompt({
    required int sessionCount,
    required int completedExports,
    required int trackedStitches,
    required bool alreadyPrompted,
  }) {
    if (alreadyPrompted) return false;
    if (sessionCount < minSessions) return false;
    return completedExports >= exportMilestone ||
        trackedStitches >= stitchMilestone;
  }

  /// Call once per app launch, before the first frame.
  Future<int> recordSessionStart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final next = (prefs.getInt(sessionCountKey) ?? 0) + 1;
      await prefs.setInt(sessionCountKey, next);
      return next;
    } catch (_) {
      return 0;
    }
  }

  /// Call right after a pattern export (PDF) succeeds.
  Future<bool> recordCompletedExport() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final next = (prefs.getInt(completedExportsKey) ?? 0) + 1;
      await prefs.setInt(completedExportsKey, next);
    } catch (_) {
      return false;
    }
    return maybePrompt();
  }

  /// Call when the user marks stitches in the tracker.
  /// [newlyMarked] is how many stitches this action newly marked as done.
  Future<bool> recordStitchesMarked(int newlyMarked) async {
    if (newlyMarked <= 0) return false;
    try {
      final prefs = await SharedPreferences.getInstance();
      final next = (prefs.getInt(trackedStitchesKey) ?? 0) + newlyMarked;
      await prefs.setInt(trackedStitchesKey, next);
    } catch (_) {
      return false;
    }
    return maybePrompt();
  }

  /// Shows the native review prompt if every rule passes.
  /// Returns true only when the native prompt was requested.
  Future<bool> maybePrompt() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final eligible = shouldPrompt(
        sessionCount: prefs.getInt(sessionCountKey) ?? 0,
        completedExports: prefs.getInt(completedExportsKey) ?? 0,
        trackedStitches: prefs.getInt(trackedStitchesKey) ?? 0,
        alreadyPrompted: prefs.getBool(promptedKey) ?? false,
      );
      if (!eligible) return false;
      if (!await _isAvailable()) return false;
      // Persist the guard before asking so a crash mid-prompt can't re-trigger.
      await prefs.setBool(promptedKey, true);
      await prefs.setInt(
        lastPromptedAtKey,
        _clock().millisecondsSinceEpoch,
      );
      await _requestReview();
      return true;
    } catch (_) {
      // Unsupported platform or storage failure: never crash the app.
      return false;
    }
  }
}
