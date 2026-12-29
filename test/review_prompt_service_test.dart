import 'dart:io';

import 'package:aidalens/config/app_brand.dart';
import 'package:aidalens/main.dart';
import 'package:aidalens/screens/settings_screen.dart';
import 'package:aidalens/services/review_prompt_service.dart';
import 'package:aidalens/state/app_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeReview {
  int requests = 0;
  bool available = true;

  Future<bool> isAvailable() async => available;

  Future<void> requestReview() async {
    requests++;
  }
}

ReviewPromptService _service(_FakeReview fake) => ReviewPromptService(
      isAvailable: fake.isAvailable,
      requestReview: fake.requestReview,
      clock: () => DateTime.utc(2026, 12, 29, 12),
    );

Future<void> _sessions(ReviewPromptService s, int count) async {
  for (var i = 0; i < count; i++) {
    await s.recordSessionStart();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ReviewPromptService', () {
    test('session count increments once per launch and persists', () async {
      final fake = _FakeReview();
      final s = _service(fake);
      expect(await s.recordSessionStart(), 1);
      expect(await s.recordSessionStart(), 2);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt(ReviewPromptService.sessionCountKey), 2);
    });

    test('session 1 suppresses prompt even with 2+ exports and 20+ stitches',
        () async {
      final fake = _FakeReview();
      final s = _service(fake);
      await _sessions(s, 1);
      expect(await s.recordCompletedExport(), isFalse);
      expect(await s.recordCompletedExport(), isFalse);
      expect(await s.recordCompletedExport(), isFalse);
      expect(await s.recordStitchesMarked(25), isFalse);
      expect(fake.requests, 0);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(ReviewPromptService.promptedKey) ?? false, isFalse);
    });

    test('session 2+ triggers once on the 2nd completed pattern export',
        () async {
      final fake = _FakeReview();
      final s = _service(fake);
      await _sessions(s, 1);
      expect(await s.recordCompletedExport(), isFalse); // session 1 export
      await s.recordSessionStart(); // session 2
      expect(fake.requests, 0);
      expect(await s.recordCompletedExport(), isTrue); // 2nd export overall
      expect(fake.requests, 1);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(ReviewPromptService.promptedKey), isTrue);
      expect(
        prefs.getInt(ReviewPromptService.lastPromptedAtKey),
        DateTime.utc(2026, 12, 29, 12).millisecondsSinceEpoch,
      );
    });

    test('one export on session 2 is not enough', () async {
      final fake = _FakeReview();
      final s = _service(fake);
      await _sessions(s, 2);
      expect(await s.recordCompletedExport(), isFalse);
      expect(fake.requests, 0);
    });

    test('session 2+ triggers on 20+ tracked stitches, not on 19', () async {
      final fake = _FakeReview();
      final s = _service(fake);
      await _sessions(s, 2);
      expect(await s.recordStitchesMarked(10), isFalse);
      expect(await s.recordStitchesMarked(9), isFalse);
      expect(fake.requests, 0);
      expect(await s.recordStitchesMarked(1), isTrue); // 20 total
      expect(fake.requests, 1);
    });

    test('stitches marked in session 1 count, but only prompt from session 2',
        () async {
      final fake = _FakeReview();
      final s = _service(fake);
      await _sessions(s, 1);
      expect(await s.recordStitchesMarked(30), isFalse);
      expect(fake.requests, 0);
      await s.recordSessionStart();
      // Next stitch mark on session 2 evaluates the stored milestone.
      expect(await s.recordStitchesMarked(1), isTrue);
      expect(fake.requests, 1);
    });

    test('unmarking or zero newly marked stitches never prompts', () async {
      final fake = _FakeReview();
      final s = _service(fake);
      await _sessions(s, 3);
      await s.recordStitchesMarked(19);
      expect(await s.recordStitchesMarked(0), isFalse);
      expect(await s.recordStitchesMarked(-5), isFalse);
      expect(fake.requests, 0);
    });

    test('persisted guard suppresses every later trigger', () async {
      final fake = _FakeReview();
      final s = _service(fake);
      await _sessions(s, 2);
      expect(await s.recordCompletedExport(), isFalse);
      expect(await s.recordCompletedExport(), isTrue);
      expect(fake.requests, 1);

      // Same process: more exports, stitches, sessions.
      expect(await s.recordCompletedExport(), isFalse);
      expect(await s.recordStitchesMarked(50), isFalse);
      await s.recordSessionStart();
      expect(await s.maybePrompt(), isFalse);

      // Fresh instance (app restart) still sees the persisted guard.
      final restarted = _service(fake);
      await restarted.recordSessionStart();
      expect(await restarted.recordCompletedExport(), isFalse);
      expect(await restarted.recordStitchesMarked(40), isFalse);
      expect(fake.requests, 1);
    });

    test('unavailable native prompt is not counted as shown', () async {
      final fake = _FakeReview()..available = false;
      final s = _service(fake);
      await _sessions(s, 2);
      await s.recordCompletedExport();
      expect(await s.recordCompletedExport(), isFalse);
      expect(fake.requests, 0);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(ReviewPromptService.promptedKey) ?? false, isFalse);

      fake.available = true;
      expect(await s.maybePrompt(), isTrue);
      expect(fake.requests, 1);
    });

    test('pure rule: session gate, milestones, and guard', () {
      bool rule({
        int session = 2,
        int exports = 0,
        int stitches = 0,
        bool prompted = false,
      }) =>
          ReviewPromptService.shouldPrompt(
            sessionCount: session,
            completedExports: exports,
            trackedStitches: stitches,
            alreadyPrompted: prompted,
          );
      expect(rule(session: 1, exports: 5, stitches: 100), isFalse);
      expect(rule(session: 0, exports: 5), isFalse);
      expect(rule(exports: 1, stitches: 19), isFalse);
      expect(rule(exports: 2), isTrue);
      expect(rule(stitches: 20), isTrue);
      expect(rule(exports: 2, prompted: true), isFalse);
      expect(rule(stitches: 20, prompted: true), isFalse);
    });
  });

  group('Rate AidaLens', () {
    test('write-review URL targets the AidaLens App Store page', () {
      expect(
        AppBrand.writeReviewUrl,
        'https://apps.apple.com/app/id6853718820?action=write-review',
      );
      final settings =
          File('lib/screens/settings_screen.dart').readAsStringSync();
      expect(settings.contains('AppBrand.writeReviewUrl'), isTrue);
      expect(settings.contains('openExternalLink'), isTrue);
    });

    test('every ARB locale has a Rate AidaLens label', () {
      final arbs = Directory('lib/l10n')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.arb'))
          .toList();
      expect(arbs.length, 9);
      for (final f in arbs) {
        expect(f.readAsStringSync().contains('"rateApp"'), isTrue,
            reason: f.path);
      }
    });

    test('no custom review pre-prompt wording in the app', () {
      final sources = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart') || f.path.endsWith('.arb'));
      for (final f in sources) {
        final text = f.readAsStringSync().toLowerCase();
        expect(text.contains('enjoying'), isFalse, reason: f.path);
      }
    });

    testWidgets('Settings shows Rate AidaLens row', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final controller = AppController();
      await tester.pumpWidget(
        CrossStitchApp(
          controller: controller,
          homeOverride: SettingsScreen(controller: controller),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final rate = find.byKey(const Key('settings-rate-app'));
      await tester.scrollUntilVisible(rate, 200);
      expect(rate, findsOneWidget);
      expect(find.text('Rate AidaLens'), findsOneWidget);
      expect(tester.widget<ListTile>(rate).onTap, isNotNull);
    });
  });
}
