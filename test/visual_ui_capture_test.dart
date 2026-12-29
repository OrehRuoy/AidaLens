import 'dart:io';
import 'dart:ui' as ui;

import 'package:aidalens/config/app_brand.dart';
import 'package:aidalens/engine/palette_matcher.dart';
import 'package:aidalens/engine/palette_repository.dart';
import 'package:aidalens/main.dart';
import 'package:aidalens/models/pattern_models.dart';
import 'package:aidalens/screens/home_screen.dart';
import 'package:aidalens/screens/pattern_hub_screen.dart';
import 'package:aidalens/screens/settings_screen.dart';
import 'package:aidalens/screens/skein_list_screen.dart';
import 'package:aidalens/screens/tracker_screen.dart';
import 'package:aidalens/screens/tune_screen.dart';
import 'package:aidalens/state/app_controller.dart';
import 'package:aidalens/widgets/paywall_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _loadRealFonts() async {
  const fontDir = '/home/box/flutter/bin/cache/artifacts/material_fonts';
  if (Directory(fontDir).existsSync()) {
    for (final family in ['Roboto', 'FlutterTest']) {
      final loader = FontLoader(family);
      for (final name in [
        'Roboto-Regular.ttf',
        'Roboto-Medium.ttf',
        'Roboto-Bold.ttf',
      ]) {
        final f = File('$fontDir/$name');
        if (f.existsSync()) {
          final bytes = f.readAsBytesSync();
          loader.addFont(Future.value(ByteData.view(bytes.buffer)));
        }
      }
      await loader.load();
    }

    final iconsFile = File('$fontDir/MaterialIcons-Regular.otf');
    if (iconsFile.existsSync()) {
      final icons = FontLoader('MaterialIcons');
      final bytes = iconsFile.readAsBytesSync();
      icons.addFont(Future.value(ByteData.view(bytes.buffer)));
      await icons.load();
    }
  }
}

Future<void> _captureScreen(
  WidgetTester tester, {
  required Widget child,
  required Size logicalSize,
  required String outPath,
}) async {
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = logicalSize * 2.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: child,
    ),
  );
  await tester.runAsync(() async {
    final ctx = key.currentContext!;
    await precacheImage(const AssetImage(AppBrand.appIconAsset), ctx);
    await precacheImage(const AssetImage(AppBrand.sampleBotanicalAsset), ctx);
    await precacheImage(const AssetImage(AppBrand.sampleCottageCatAsset), ctx);
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 120));

  expect(tester.takeException(), isNull, reason: 'UI exception on $outPath');

  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 2.0));
  final byteData = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.png),
  );
  final outFile = File(outPath);
  outFile.parent.createSync(recursive: true);
  outFile.writeAsBytesSync(byteData!.buffer.asUint8List());
}

void main() {
  late Uint8List botanicalBytes;
  late CrossStitchPattern samplePattern;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadRealFonts();
    final dmcRaw = File('assets/palettes/dmc.json').readAsStringSync();
    final dmc = PaletteRepository.parsePaletteJson(dmcRaw, ThreadBrand.dmc);
    botanicalBytes = File(AppBrand.sampleBotanicalAsset).readAsBytesSync();
    samplePattern = PaletteMatcher.generateSync(
      PatternGenerationRequest(
        id: 'sample_poppy',
        imageBytes: botanicalBytes,
        title: 'Poppy & Eucalyptus',
        config: const PatternConfig(
          gridWidth: 64,
          maxColors: 18,
          antiConfetti: 0.55,
          brand: ThreadBrand.dmc,
          fabricCount: FabricCount.aida14,
        ),
        palette: dmc,
      ),
    );
    for (int i = 0; i < samplePattern.grid.length; i++) {
      if (i % 7 == 0 || i % 11 == 0) {
        samplePattern.completedStitches.add(i);
      }
    }
    for (final entry in samplePattern.palette.take(3)) {
      samplePattern.checkedShoppingCodes.add(entry.thread.code);
    }
  });

  const phone = Size(390, 844);
  const tablet = Size(1024, 768);

  testWidgets('Render & verify all key screens on Phone and Tablet (Light + Night)',
      (tester) async {
    final controller = AppController(initialPatterns: [samplePattern]);

    // 1. Home (Phone & Tablet)
    await _captureScreen(
      tester,
      logicalSize: phone,
      outPath: 'qa-screenshots/01_home_phone.png',
      child: CrossStitchApp(
        controller: controller,
        homeOverride: HomeScreen(controller: controller),
      ),
    );
    await _captureScreen(
      tester,
      logicalSize: tablet,
      outPath: 'qa-screenshots/02_home_tablet.png',
      child: CrossStitchApp(
        controller: controller,
        homeOverride: HomeScreen(controller: controller),
      ),
    );

    // 2. Tune Pattern (Phone & Tablet)
    await _captureScreen(
      tester,
      logicalSize: phone,
      outPath: 'qa-screenshots/03_tune_phone.png',
      child: CrossStitchApp(
        controller: controller,
        homeOverride: TuneScreen(
          controller: controller,
          imageBytes: botanicalBytes,
          initialTitle: 'Poppy & Eucalyptus',
          initialPattern: samplePattern,
        ),
      ),
    );
    await _captureScreen(
      tester,
      logicalSize: tablet,
      outPath: 'qa-screenshots/04_tune_tablet.png',
      child: CrossStitchApp(
        controller: controller,
        homeOverride: TuneScreen(
          controller: controller,
          imageBytes: botanicalBytes,
          initialTitle: 'Poppy & Eucalyptus',
          initialPattern: samplePattern,
        ),
      ),
    );

    // 3. Pattern Hub (Phone & Tablet)
    await _captureScreen(
      tester,
      logicalSize: phone,
      outPath: 'qa-screenshots/05_hub_phone.png',
      child: CrossStitchApp(
        controller: controller,
        homeOverride: PatternHubScreen(
          controller: controller,
          pattern: samplePattern,
        ),
      ),
    );
    await _captureScreen(
      tester,
      logicalSize: tablet,
      outPath: 'qa-screenshots/06_hub_tablet.png',
      child: CrossStitchApp(
        controller: controller,
        homeOverride: PatternHubScreen(
          controller: controller,
          pattern: samplePattern,
        ),
      ),
    );

    // 4. Skein Shopping List (Phone)
    await _captureScreen(
      tester,
      logicalSize: phone,
      outPath: 'qa-screenshots/07_skein_list_phone.png',
      child: CrossStitchApp(
        controller: controller,
        homeOverride: SkeinListScreen(
          controller: controller,
          pattern: samplePattern,
        ),
      ),
    );

    // 5. Tap-to-Mark Tracker (Phone & Tablet)
    await _captureScreen(
      tester,
      logicalSize: phone,
      outPath: 'qa-screenshots/08_tracker_phone.png',
      child: CrossStitchApp(
        controller: controller,
        homeOverride: TrackerScreen(
          controller: controller,
          pattern: samplePattern,
          initialHighlightIndex: 0,
        ),
      ),
    );
    await _captureScreen(
      tester,
      logicalSize: tablet,
      outPath: 'qa-screenshots/09_tracker_tablet.png',
      child: CrossStitchApp(
        controller: controller,
        homeOverride: TrackerScreen(
          controller: controller,
          pattern: samplePattern,
        ),
      ),
    );

    // 6. Paywall Sheet (Phone)
    await _captureScreen(
      tester,
      logicalSize: phone,
      outPath: 'qa-screenshots/10_paywall_phone.png',
      child: CrossStitchApp(
        controller: controller,
        homeOverride: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: PaywallSheet(
              iap: controller.iap,
              trigger: 'preview',
            ),
          ),
        ),
      ),
    );

    // 7. Settings with SewLens cross-link (Phone)
    await _captureScreen(
      tester,
      logicalSize: phone,
      outPath: 'qa-screenshots/11_settings_phone.png',
      child: CrossStitchApp(
        controller: controller,
        homeOverride: SettingsScreen(controller: controller),
      ),
    );

    // 8. Warm Low-Glare Night Mode (Home & Tracker on Phone)
    controller.setNightModeForPreview(true);
    await _captureScreen(
      tester,
      logicalSize: phone,
      outPath: 'qa-screenshots/12_night_home_phone.png',
      child: CrossStitchApp(
        controller: controller,
        homeOverride: HomeScreen(controller: controller),
      ),
    );
    await _captureScreen(
      tester,
      logicalSize: phone,
      outPath: 'qa-screenshots/13_night_tracker_phone.png',
      child: CrossStitchApp(
        controller: controller,
        homeOverride: TrackerScreen(
          controller: controller,
          pattern: samplePattern,
        ),
      ),
    );
  });
}
