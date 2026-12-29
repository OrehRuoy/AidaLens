import 'dart:typed_data';

import 'package:xml/xml.dart';

import '../models/pattern_models.dart';
import 'color_science.dart';

/// Clean XML parser for standard .OXS (Open Cross Stitch) chart files.
/// Supports properties, palette / palette_item, and fullstitches / stitch XML nodes.
class OxsImporter {
  OxsImporter._();

  static CrossStitchPattern parse({
    required String xmlContent,
    required List<ThreadColor> dmcPalette,
    required List<ThreadColor> anchorPalette,
    String fallbackTitle = 'Imported Chart',
  }) {
    final doc = XmlDocument.parse(xmlContent);
    final root = doc.rootElement;

    final props = root.getElement('properties');
    final title = props?.getAttribute('charttitle')?.trim();
    final width = int.tryParse(props?.getAttribute('chartwidth') ?? '') ?? 0;
    final height = int.tryParse(props?.getAttribute('chartheight') ?? '') ?? 0;
    final fabricStr = props?.getAttribute('stitchesperinch') ?? '14';
    final fabricCount = FabricCount.fromCount(int.tryParse(fabricStr) ?? 14);

    if (width <= 0 || height <= 0 || width > 500 || height > 500) {
      throw const FormatException(
        'Invalid or unsupported .oxs chart dimensions.',
      );
    }

    final dmcByCode = {for (final t in dmcPalette) t.code.toUpperCase(): t};
    final anchorByCode = {for (final t in anchorPalette) t.code.toUpperCase(): t};

    final oxsIndexToThread = <int, ThreadColor>{};
    bool sawAnchor = false;
    bool sawDmc = false;

    final paletteEl = root.getElement('palette');
    if (paletteEl != null) {
      for (final item in paletteEl.findElements('palette_item')) {
        final idx = int.tryParse(item.getAttribute('index') ?? '');
        if (idx == null) continue;
        final rawNum = (item.getAttribute('number') ?? '').trim();
        final name = (item.getAttribute('name') ?? 'Thread $idx').trim();
        final hexRaw = (item.getAttribute('color') ?? '888888')
            .replaceAll('#', '')
            .trim()
            .toUpperCase();

        final parsedRgb = _parseHex(hexRaw);
        final lab = ColorScience.rgbToLab(parsedRgb.$1, parsedRgb.$2, parsedRgb.$3);

        ThreadColor? resolved;
        final upper = rawNum.toUpperCase();
        if (upper.startsWith('ANCHOR')) {
          sawAnchor = true;
          final code = upper.replaceFirst('ANCHOR', '').trim();
          resolved = anchorByCode[code];
        } else if (upper.startsWith('DMC')) {
          sawDmc = true;
          final code = upper.replaceFirst('DMC', '').trim();
          resolved = dmcByCode[code];
        } else if (dmcByCode.containsKey(upper)) {
          sawDmc = true;
          resolved = dmcByCode[upper];
        } else if (anchorByCode.containsKey(upper)) {
          sawAnchor = true;
          resolved = anchorByCode[upper];
        }

        resolved ??= ThreadColor(
          brand: sawAnchor && !sawDmc ? ThreadBrand.anchor : ThreadBrand.dmc,
          code: rawNum.isEmpty ? '$idx' : rawNum,
          name: name,
          hex: '#${hexRaw.padLeft(6, '0').substring(0, 6)}',
          r: parsedRgb.$1,
          g: parsedRgb.$2,
          b: parsedRgb.$3,
          lab: lab,
        );
        oxsIndexToThread[idx] = resolved;
      }
    }

    final grid = Int16List(width * height)..fillRange(0, width * height, -1);
    final rawCounts = <int, int>{};

    final fullStitches = root.getElement('fullstitches');
    if (fullStitches != null) {
      for (final st in fullStitches.findElements('stitch')) {
        final x = int.tryParse(st.getAttribute('x') ?? '');
        final y = int.tryParse(st.getAttribute('y') ?? '');
        final palIdx = int.tryParse(st.getAttribute('palindex') ?? '');
        if (x == null || y == null || palIdx == null) continue;
        if (x < 0 || x >= width || y < 0 || y >= height) continue;
        if (!oxsIndexToThread.containsKey(palIdx)) continue;
        grid[y * width + x] = palIdx;
        rawCounts[palIdx] = (rawCounts[palIdx] ?? 0) + 1;
      }
    }

    // Compact palette indices to 0..N-1 sorted by stitch count descending.
    final usedKeys = rawCounts.keys.toList()
      ..sort((a, b) => (rawCounts[b] ?? 0).compareTo(rawCounts[a] ?? 0));
    final remap = <int, int>{};
    final paletteEntries = <PatternPaletteEntry>[];

    for (int i = 0; i < usedKeys.length; i++) {
      final oxsIdx = usedKeys[i];
      remap[oxsIdx] = i;
      paletteEntries.add(
        PatternPaletteEntry(
          index: i,
          symbolId: i,
          thread: oxsIndexToThread[oxsIdx]!,
          stitchCount: rawCounts[oxsIdx] ?? 0,
        ),
      );
    }

    for (int i = 0; i < grid.length; i++) {
      final old = grid[i];
      grid[i] = old >= 0 ? (remap[old] ?? -1) : -1;
    }

    return CrossStitchPattern(
      id: 'oxs_${DateTime.now().microsecondsSinceEpoch}',
      title: (title != null && title.isNotEmpty) ? title : fallbackTitle,
      width: width,
      height: height,
      brand: sawAnchor && !sawDmc ? ThreadBrand.anchor : ThreadBrand.dmc,
      fabricCount: fabricCount,
      palette: paletteEntries,
      grid: grid,
      createdAt: DateTime.now(),
    );
  }

  static (int, int, int) _parseHex(String hex) {
    final clean = hex.padLeft(6, '0');
    final r = int.tryParse(clean.substring(0, 2), radix: 16) ?? 128;
    final g = int.tryParse(clean.substring(2, 4), radix: 16) ?? 128;
    final b = int.tryParse(clean.substring(4, 6), radix: 16) ?? 128;
    return (r, g, b);
  }
}
