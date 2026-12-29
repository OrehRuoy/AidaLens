import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:aidalens/config/app_brand.dart';
import 'package:aidalens/engine/anti_confetti.dart';
import 'package:aidalens/engine/color_science.dart';
import 'package:aidalens/engine/fabric_calculator.dart';
import 'package:aidalens/engine/oxs_importer.dart';
import 'package:aidalens/engine/palette_matcher.dart';
import 'package:aidalens/engine/palette_repository.dart';
import 'package:aidalens/models/pattern_models.dart';
import 'package:aidalens/pdf/pattern_pdf_exporter.dart';
import 'package:aidalens/services/iap_service.dart';
import 'package:aidalens/services/review_prompt_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  late List<ThreadColor> dmcPalette;
  late List<ThreadColor> anchorPalette;

  setUpAll(() {
    final dmcRaw = File('assets/palettes/dmc.json').readAsStringSync();
    final ancRaw = File('assets/palettes/anchor.json').readAsStringSync();
    dmcPalette = PaletteRepository.parsePaletteJson(dmcRaw, ThreadBrand.dmc);
    anchorPalette =
        PaletteRepository.parsePaletteJson(ancRaw, ThreadBrand.anchor);
  });

  test('0. Locked AidaLens Brand & Bundle ID', () {
    expect(AppBrand.displayName, 'AidaLens');
    expect(AppBrand.bundleId, 'com.aidalens.app');
    expect(AppBrand.appStoreId, '6853718820');
    expect(AppBrand.skuLifetimePro, 'lifetime_pro');
    expect(AppBrand.skuPack3Patterns, 'pack_3_patterns');
    expect(AppBrand.allProductIds, {'lifetime_pro', 'pack_3_patterns'});
    expect(AppBrand.sewLensUrl, 'https://apps.apple.com/app/id6830324321');
  });

  group('1. Bundled Offline Palettes', () {
    test('DMC palette has exact 454 valid entries', () {
      expect(dmcPalette.length, 454);
      final codes = <String>{};
      for (final t in dmcPalette) {
        expect(t.code.isNotEmpty, isTrue);
        expect(t.name.isNotEmpty, isTrue);
        expect(RegExp(r'^#[0-9A-F]{6}$').hasMatch(t.hex), isTrue);
        expect(t.r, inInclusiveRange(0, 255));
        expect(t.g, inInclusiveRange(0, 255));
        expect(t.b, inInclusiveRange(0, 255));
        expect(codes.add(t.code), isTrue, reason: 'Duplicate DMC code ${t.code}');
      }
      // Spot-check classic DMC codes
      expect(codes.contains('310'), isTrue);
      expect(codes.contains('B5200'), isTrue);
      expect(codes.contains('321'), isTrue);
    });

    test('Anchor palette has exact 444 valid entries', () {
      expect(anchorPalette.length, 444);
      final codes = <String>{};
      for (final t in anchorPalette) {
        expect(t.code.isNotEmpty, isTrue);
        expect(t.name.isNotEmpty, isTrue);
        expect(RegExp(r'^#[0-9A-F]{6}$').hasMatch(t.hex), isTrue);
        expect(t.r, inInclusiveRange(0, 255));
        expect(t.g, inInclusiveRange(0, 255));
        expect(t.b, inInclusiveRange(0, 255));
        expect(codes.add(t.code), isTrue, reason: 'Duplicate Anchor code ${t.code}');
      }
      expect(codes.contains('403'), isTrue);
      expect(codes.contains('1'), isTrue);
    });
  });

  group('2. CIEDE2000 Color Science', () {
    test('Identical colors have deltaE2000 == 0', () {
      final lab = ColorScience.rgbToLab(196, 92, 62);
      expect(ColorScience.deltaE2000(lab, lab), closeTo(0.0, 1e-9));
    });

    test('Sharma et al. (2005) reference pairs match known CIEDE2000 values', () {
      // Pair 1 from Sharma 2005 Table 1: (50, 2.6772, -79.7751) vs (50, 0, -82.7485) -> 2.0425
      final de1 = ColorScience.deltaE2000(
        const LabColor(50.0, 2.6772, -79.7751),
        const LabColor(50.0, 0.0, -82.7485),
      );
      expect(de1, closeTo(2.0425, 0.002));

      // Pair 2 from Sharma 2005 Table 1: (50, 3.1571, -77.2803) vs (50, 0, -82.7485) -> 2.8615
      final de2 = ColorScience.deltaE2000(
        const LabColor(50.0, 3.1571, -77.2803),
        const LabColor(50.0, 0.0, -82.7485),
      );
      expect(de2, closeTo(2.8615, 0.002));
    });

    test('Nearest DMC thread for pure black is DMC 310', () {
      final blackLab = ColorScience.rgbToLab(0, 0, 0);
      final nearest = ColorScience.findNearestThread(blackLab, dmcPalette);
      expect(nearest.code, '310');
    });
  });

  group('3. Pattern Engine & Anti-Confetti Slider', () {
    test('Anti-Confetti measurably reduces isolated 1-2 stitch outliers', () {
      // Build a synthetic noisy image with clear regions + deliberate 1-2px speckles
      final image = img.Image(width: 60, height: 60);
      for (int y = 0; y < 60; y++) {
        for (int x = 0; x < 60; x++) {
          final isLeft = x < 30;
          int r = isLeft ? 46 : 196;
          int g = isLeft ? 94 : 92;
          int b = isLeft ? 78 : 62;
          // Sprinkle isolated single-pixel speckles
          if ((x * 7 + y * 13) % 19 == 0 && x > 2 && x < 57 && y > 2 && y < 57) {
            r = isLeft ? 80 : 225;
            g = isLeft ? 130 : 130;
            b = isLeft ? 105 : 95;
          }
          image.setPixelRgb(x, y, r, g, b);
        }
      }
      final pngBytes = Uint8List.fromList(img.encodePng(image));

      final rawPattern = PaletteMatcher.generateSync(
        PatternGenerationRequest(
          imageBytes: pngBytes,
          title: 'Speckle Test',
          config: const PatternConfig(
            gridWidth: 60,
            maxColors: 12,
            antiConfetti: 0.0,
          ),
          palette: dmcPalette,
        ),
      );
      final cleanPattern = PaletteMatcher.generateSync(
        PatternGenerationRequest(
          imageBytes: pngBytes,
          title: 'Speckle Test',
          config: const PatternConfig(
            gridWidth: 60,
            maxColors: 12,
            antiConfetti: 0.8,
          ),
          palette: dmcPalette,
        ),
      );

      final rawConfetti = AntiConfetti.countConfettiStitches(
        rawPattern.grid,
        rawPattern.width,
        rawPattern.height,
      );
      final cleanConfetti = AntiConfetti.countConfettiStitches(
        cleanPattern.grid,
        cleanPattern.width,
        cleanPattern.height,
      );

      expect(rawConfetti, greaterThan(0));
      expect(cleanConfetti, lessThan(rawConfetti));
    });

    test('Generates valid pattern from bundled sample_botanical.png', () {
      final bytes = File(AppBrand.sampleBotanicalAsset).readAsBytesSync();
      final pat = PaletteMatcher.generateSync(
        PatternGenerationRequest(
          imageBytes: bytes,
          title: 'Botanical',
          config: const PatternConfig(
            gridWidth: 80,
            maxColors: 20,
            antiConfetti: 0.5,
            brand: ThreadBrand.dmc,
          ),
          palette: dmcPalette,
        ),
      );

      expect(pat.width, 80);
      expect(pat.height, 80);
      expect(pat.palette.length, lessThanOrEqualTo(20));
      expect(pat.palette.length, greaterThanOrEqualTo(4));
      expect(pat.totalStitches, 6400);
    });
  });

  group('4. Fabric Calculator & Skein Shopping List', () {
    test('Calculates exact finished inches & cm for 14ct, 16ct, and 18ct Aida', () {
      final d14 = FabricCalculator.finishedDimensions(
        gridWidth: 140,
        gridHeight: 70,
        fabricCount: FabricCount.aida14,
      );
      expect(d14.widthInches, closeTo(10.0, 1e-6));
      expect(d14.heightInches, closeTo(5.0, 1e-6));
      expect(d14.widthCm, closeTo(25.4, 1e-6));

      final d16 = FabricCalculator.finishedDimensions(
        gridWidth: 160,
        gridHeight: 80,
        fabricCount: FabricCount.aida16,
      );
      expect(d16.widthInches, closeTo(10.0, 1e-6));
      expect(d16.heightInches, closeTo(5.0, 1e-6));

      final d18 = FabricCalculator.finishedDimensions(
        gridWidth: 180,
        gridHeight: 90,
        fabricCount: FabricCount.aida18,
      );
      expect(d18.widthInches, closeTo(10.0, 1e-6));
      expect(d18.heightInches, closeTo(5.0, 1e-6));
    });

    test('Calculates skein counts with safety margin', () {
      final t1 = dmcPalette.first;
      final t2 = dmcPalette[1];
      final entries = [
        PatternPaletteEntry(index: 0, symbolId: 0, thread: t1, stitchCount: 250),
        PatternPaletteEntry(index: 1, symbolId: 1, thread: t2, stitchCount: 3200),
      ];
      final reqs = FabricCalculator.calculateSkeins(
        palette: entries,
        fabricCount: FabricCount.aida14,
      );
      expect(reqs[0].skeins, 1);
      expect(reqs[1].skeins, greaterThanOrEqualTo(2));
      expect(FabricCalculator.totalSkeins(reqs), reqs[0].skeins + reqs[1].skeins);
    });
  });

  group('5. .OXS Open-Format XML Importer', () {
    test('Parses standard .oxs properties, palette, and fullstitches', () {
      const sampleOxs = '''<?xml version="1.0" encoding="UTF-8"?>
<chart>
  <properties charttitle="Mini Rose" chartwidth="10" chartheight="10" stitchesperinch="16" />
  <palette>
    <palette_item index="1" number="DMC 321" name="Red" color="C72B3B" />
    <palette_item index="2" number="DMC 310" name="Black" color="000000" />
  </palette>
  <fullstitches>
    <stitch x="1" y="1" palindex="1" />
    <stitch x="2" y="1" palindex="1" />
    <stitch x="3" y="2" palindex="2" />
  </fullstitches>
</chart>''';

      final pat = OxsImporter.parse(
        xmlContent: sampleOxs,
        dmcPalette: dmcPalette,
        anchorPalette: anchorPalette,
      );
      expect(pat.title, 'Mini Rose');
      expect(pat.width, 10);
      expect(pat.height, 10);
      expect(pat.fabricCount, FabricCount.aida16);
      expect(pat.palette.length, 2);
      expect(pat.totalStitches, 3);
      expect(pat.palette.first.thread.code, '321');
      expect(pat.palette.first.stitchCount, 2);
    });
  });

  group('6. Multi-Page Vector Symbol PDF Export', () {
    test('Generates valid Page-1 sample vs Full multi-page vector PDF', () async {
      final bytes = File(AppBrand.sampleBotanicalAsset).readAsBytesSync();
      // 90x90 grid -> 3x2 = 6 tiled chart pages (> 60x60 free small grid)
      final largePattern = PaletteMatcher.generateSync(
        PatternGenerationRequest(
          imageBytes: bytes,
          title: 'Poppy Sampler',
          config: const PatternConfig(
            gridWidth: 90,
            maxColors: 16,
            antiConfetti: 0.5,
          ),
          palette: dmcPalette,
        ),
      );

      final samplePdf = await PatternPdfExporter.export(
        largePattern,
        fullExport: false,
      );
      final fullPdf = await PatternPdfExporter.export(
        largePattern,
        fullExport: true,
      );

      expect(String.fromCharCodes(samplePdf.bytes.take(5)), '%PDF-');
      expect(String.fromCharCodes(fullPdf.bytes.take(5)), '%PDF-');
      expect(samplePdf.isSampleOnly, isTrue);
      expect(samplePdf.chartPagesIncluded, 1);
      expect(fullPdf.isSampleOnly, isFalse);
      expect(fullPdf.chartPagesIncluded, fullPdf.totalChartPages);
      expect(fullPdf.totalPages, greaterThan(samplePdf.totalPages));
    });
  });

  group('7. Tracker Progress, Review Gate & Free-Tier Gating', () {
    test('Tracks stitch completion %, per-color progress, and review trigger', () {
      final grid = Int16List.fromList([0, 0, 1, 1]);
      final pat = CrossStitchPattern(
        id: 'p1',
        title: 'Test',
        width: 2,
        height: 2,
        brand: ThreadBrand.dmc,
        fabricCount: FabricCount.aida14,
        palette: [
          PatternPaletteEntry(index: 0, symbolId: 0, thread: dmcPalette[0], stitchCount: 2),
          PatternPaletteEntry(index: 1, symbolId: 1, thread: dmcPalette[1], stitchCount: 2),
        ],
        grid: grid,
        createdAt: DateTime(2026, 12, 29),
      );

      expect(pat.progressFraction, 0.0);
      pat.completedStitches.addAll([0, 2]);
      expect(pat.completedCount, 2);
      expect(pat.remainingCount, 2);
      expect(pat.progressFraction, closeTo(0.5, 1e-6));
      expect(pat.completedForColor(0), 1);
      expect(pat.completedForColor(1), 1);

      expect(
        ReviewPromptService.shouldPrompt(
          sessionCount: 2,
          completedExports: 0,
          trackedStitches: 19,
          alreadyPrompted: false,
        ),
        isFalse,
      );
      expect(
        ReviewPromptService.shouldPrompt(
          sessionCount: 2,
          completedExports: 0,
          trackedStitches: 20,
          alreadyPrompted: false,
        ),
        isTrue,
      );
      expect(
        ReviewPromptService.shouldPrompt(
          sessionCount: 2,
          completedExports: 2,
          trackedStitches: 100,
          alreadyPrompted: true,
        ),
        isFalse,
      );
    });

    test('Free-tier gating unlocks small grids & 1 slot, gates large grids until Pro/credit', () async {
      final iap = IapService();
      expect(iap.canAddTrackingSlot(0), isTrue);
      expect(iap.canAddTrackingSlot(1), isFalse);
      expect(iap.isPatternUnlocked('large_1', isSmallGrid: false), isFalse);
      expect(iap.isPatternUnlocked('small_1', isSmallGrid: true), isTrue);

      iap.setTestEntitlements(credits: 1);
      final spent = await iap.spendCreditToUnlock('large_1');
      expect(spent, isTrue);
      expect(iap.patternCredits, 0);
      expect(iap.isPatternUnlocked('large_1', isSmallGrid: false), isTrue);

      iap.setTestEntitlements(lifetimePro: true);
      expect(iap.canAddTrackingSlot(10), isTrue);
      expect(iap.isPatternUnlocked('large_2', isSmallGrid: false), isTrue);
    });
  });

  group('8. 8-Language Localization & Strict Compliance', () {
    test('All 8 required ARB files have identical keys, zero AI wording, zero hardcoded prices, and no Russian', () {
      const requiredArbs = [
        'app_en.arb',
        'app_de.arb',
        'app_fr.arb',
        'app_es.arb',
        'app_pt_BR.arb',
        'app_pt.arb',
        'app_it.arb',
        'app_ko.arb',
        'app_ja.arb',
      ];

      final l10nDir = Directory('lib/l10n');
      final existingArbs = l10nDir
          .listSync()
          .whereType<File>()
          .map((f) => f.uri.pathSegments.last)
          .where((n) => n.endsWith('.arb'))
          .toList();

      // No Russian locale
      expect(existingArbs.any((n) => n.contains('_ru')), isFalse);

      final enMap = jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
          as Map<String, dynamic>;
      final enKeys = enMap.keys.where((k) => !k.startsWith('@')).toSet();

      final aiWordRegex = RegExp(r'\bAI\b|artificial intelligence|künstliche intelligenz|intelligence artificielle|inteligencia artificial|inteligência artificial|intelligenza artificiale|인공지능|人工知能', caseSensitive: false);
      final priceRegex = RegExp(r'[$€£¥₩]|12\.99|2\.99');

      for (final fileName in requiredArbs) {
        final file = File('lib/l10n/$fileName');
        expect(file.existsSync(), isTrue, reason: 'Missing $fileName');
        final map = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        final keys = map.keys.where((k) => !k.startsWith('@')).toSet();
        expect(keys, equals(enKeys), reason: 'Key mismatch in $fileName');

        for (final entry in map.entries) {
          if (entry.key.startsWith('@')) continue;
          final val = entry.value.toString();
          expect(
            aiWordRegex.hasMatch(val),
            isFalse,
            reason: 'Forbidden AI wording in $fileName -> ${entry.key}: $val',
          );
          expect(
            priceRegex.hasMatch(val),
            isFalse,
            reason: 'Hardcoded currency/price in $fileName -> ${entry.key}: $val',
          );
        }
      }
    });
  });
}
