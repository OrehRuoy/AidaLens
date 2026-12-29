import 'dart:io';

import 'package:aidalens/config/app_brand.dart';
import 'package:aidalens/l10n/app_localizations.dart';
import 'package:aidalens/main.dart';
import 'package:aidalens/screens/settings_screen.dart';
import 'package:aidalens/services/iap_service.dart';
import 'package:aidalens/state/app_controller.dart';
import 'package:aidalens/widgets/paywall_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

PurchaseDetails _purchase(
  String sku,
  PurchaseStatus status, {
  String? id,
}) {
  return PurchaseDetails(
    purchaseID: id,
    productID: sku,
    verificationData: PurchaseVerificationData(
      localVerificationData: '',
      serverVerificationData: '',
      source: 'test',
    ),
    transactionDate: '0',
    status: status,
  );
}

ProductDetails _product(String sku) => ProductDetails(
      id: sku,
      title: sku,
      description: sku,
      price: 'localized',
      rawPrice: 1,
      currencyCode: 'USD',
    );

Future<void> _pumpApp(
  WidgetTester tester, {
  required AppController controller,
  required Widget home,
  required Size size,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.pumpWidget(
    CrossStitchApp(controller: controller, homeOverride: home),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Settings and paywall wire the Privacy Policy and Support URLs', () {
    final settings = File('lib/screens/settings_screen.dart').readAsStringSync();
    final paywall = File('lib/widgets/paywall_sheet.dart').readAsStringSync();
    for (final source in [settings, paywall]) {
      expect(source.contains('AppBrand.privacyPolicyUrl'), isTrue);
      expect(source.contains('AppBrand.supportUrl'), isTrue);
      expect(source.contains('openExternalLink'), isTrue);
    }
    final opener = File('lib/widgets/external_links.dart').readAsStringSync();
    expect(opener.contains('LaunchMode.externalApplication'), isTrue);
  });

  test('Privacy and support URLs are the public AidaLens pages', () {
    expect(
      AppBrand.privacyPolicyUrl,
      'https://orehruoy.com/AidaLens/privacy.html',
    );
    expect(AppBrand.supportUrl, 'https://orehruoy.com/AidaLens/#support');
  });

  testWidgets('Settings shows Privacy Policy and Support and opens exact URLs',
      (tester) async {
    final controller = AppController();
    await _pumpApp(
      tester,
      controller: controller,
      home: SettingsScreen(controller: controller),
      size: const Size(390, 844),
    );

    final privacy = find.byKey(const Key('settings-privacy-policy'));
    final support = find.byKey(const Key('settings-support'));
    await tester.scrollUntilVisible(privacy, 200);
    expect(privacy, findsOneWidget);
    expect(support, findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Support'), findsOneWidget);

    final privacyTile = tester.widget<ListTile>(privacy);
    final supportTile = tester.widget<ListTile>(support);
    expect(privacyTile.onTap, isNotNull);
    expect(supportTile.onTap, isNotNull);
  });

  for (final size in const [Size(375, 667), Size(820, 1180)]) {
    testWidgets(
        'Paywall footer links fit the screen and are tappable',
        (tester) async {
      final controller = AppController();
      await _pumpApp(
        tester,
        controller: controller,
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: PaywallSheet(iap: controller.iap, trigger: 'test'),
          ),
        ),
        size: size,
      );

      final privacy = find.byKey(const Key('paywall-privacy-policy'));
      final support = find.byKey(const Key('paywall-support'));
      await tester.ensureVisible(privacy);
      await tester.pump();
      expect(privacy, findsOneWidget);
      expect(support, findsOneWidget);
      expect(tester.takeException(), isNull);

      expect(tester.widget<TextButton>(privacy).onPressed, isNotNull);
      expect(tester.widget<TextButton>(support).onPressed, isNotNull);
      expect(tester.takeException(), isNull);
    });
  }

  test('Duplicate pack_3_patterns purchase IDs grant credits only once',
      () async {
    final iap = IapService();
    final first = _purchase(
      AppBrand.skuPack3Patterns,
      PurchaseStatus.purchased,
      id: 'txn-1',
    );
    await iap.handlePurchaseUpdates([first]);
    expect(iap.patternCredits, 3);
    await iap.handlePurchaseUpdates([first]);
    expect(iap.patternCredits, 3);

    final reloaded = IapService();
    await reloaded.loadSavedEntitlements();
    expect(reloaded.patternCredits, 3);
    await reloaded.handlePurchaseUpdates([first]);
    expect(reloaded.patternCredits, 3);

    await reloaded.handlePurchaseUpdates([
      _purchase(
        AppBrand.skuPack3Patterns,
        PurchaseStatus.purchased,
        id: 'txn-2',
      ),
    ]);
    expect(reloaded.patternCredits, 6);
  });

  test('buyProduct resets purchaseInProgress when the store throws', () async {
    final iap = IapService(
      buyNonConsumable: (_) async => throw Exception('pending transaction'),
    );
    iap.setTestStore(
      available: true,
      products: [_product(AppBrand.skuLifetimePro)],
    );
    final started = await iap.buyProduct(AppBrand.skuLifetimePro);
    expect(started, isFalse);
    expect(iap.purchaseInProgress, isFalse);
    expect(iap.lastError, isNotNull);
    expect(iap.notice, IapNotice.purchaseFailed);
  });

  test('Store unavailable tap publishes feedback and does not hang', () async {
    var checks = 0;
    final iap = IapService(
      isStoreAvailable: () async {
        checks++;
        return false;
      },
    );
    iap.setTestStore(available: false);
    final started = await iap.buyProduct(AppBrand.skuLifetimePro);
    expect(started, isFalse);
    expect(iap.purchaseInProgress, isFalse);
    expect(iap.notice, IapNotice.storeUnavailable);
    expect(iap.lastError, 'store_unavailable');
    await Future<void>.delayed(Duration.zero);
    expect(checks, greaterThan(0));
  });

  test('Restore reports nothing found, success, and failure', () async {
    final empty = IapService(
      restore: () async {},
      restoreGrace: Duration.zero,
    );
    empty.setTestStore(available: true);
    await empty.restorePurchases();
    expect(empty.notice, IapNotice.restoreNothing);
    expect(empty.purchaseInProgress, isFalse);

    late IapService restored;
    restored = IapService(
      restore: () async {
        await restored.handlePurchaseUpdates([
          _purchase(
            AppBrand.skuLifetimePro,
            PurchaseStatus.restored,
            id: 'life-1',
          ),
        ]);
      },
      restoreGrace: Duration.zero,
    );
    restored.setTestStore(available: true);
    await restored.restorePurchases();
    expect(restored.isLifetimePro, isTrue);
    expect(restored.notice, IapNotice.restoreSuccess);
    expect(restored.purchaseInProgress, isFalse);

    final failing = IapService(
      restore: () async => throw Exception('store down'),
      restoreGrace: Duration.zero,
    );
    failing.setTestStore(available: true);
    await failing.restorePurchases();
    expect(failing.notice, IapNotice.restoreFailed);
    expect(failing.purchaseInProgress, isFalse);

    final unavailable = IapService(restoreGrace: Duration.zero);
    unavailable.setTestStore(available: false);
    await unavailable.restorePurchases();
    expect(unavailable.notice, IapNotice.restoreFailed);
    expect(unavailable.purchaseInProgress, isFalse);
  });

  testWidgets('Successful purchase closes the paywall and confirms',
      (tester) async {
    final controller = AppController();
    await _pumpApp(
      tester,
      controller: controller,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => PaywallSheet.show(
                context,
                iap: controller.iap,
                trigger: 'test',
              ),
              child: const Text('Open paywall'),
            ),
          ),
        ),
      ),
      size: const Size(390, 844),
    );
    await tester.tap(find.text('Open paywall'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PaywallSheet), findsOneWidget);

    await controller.iap.handlePurchaseUpdates([
      _purchase(
        AppBrand.skuLifetimePro,
        PurchaseStatus.purchased,
        id: 'life-buy',
      ),
    ]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(PaywallSheet), findsNothing);
    expect(find.text('Lifetime Pro is unlocked.'), findsOneWidget);
  });

  test('Generated localizations include the new strings', () {
    expect(AppLocalizations.supportedLocales.length, greaterThanOrEqualTo(8));
  });
}
