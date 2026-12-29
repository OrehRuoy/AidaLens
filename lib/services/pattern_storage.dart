import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../engine/color_science.dart';
import '../models/pattern_models.dart';

/// Persists saved CrossStitchPatterns and their tracker / shopping progress locally as JSON.
class PatternStorage {
  PatternStorage._();

  static const String _fileName = 'saved_patterns_v1.json';

  static Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  static Future<List<CrossStitchPattern>> loadAll() async {
    try {
      final file = await _file();
      if (!await file.exists()) return [];
      final raw = await file.readAsString();
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => fromJson(e as Map<String, dynamic>))
          .toList(growable: true);
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveAll(List<CrossStitchPattern> patterns) async {
    try {
      final file = await _file();
      final encoded = jsonEncode(patterns.map((p) => p.toJson()).toList());
      await file.writeAsString(encoded);
    } catch (_) {}
  }

  static CrossStitchPattern fromJson(Map<String, dynamic> map) {
    final brand = ThreadBrand.fromId(map['brand'].toString());
    final paletteRaw = map['palette'] as List<dynamic>;
    final palette = paletteRaw.map((e) {
      final em = e as Map<String, dynamic>;
      final tm = em['thread'] as Map<String, dynamic>;
      final r = (tm['r'] as num).toInt();
      final g = (tm['g'] as num).toInt();
      final b = (tm['b'] as num).toInt();
      return PatternPaletteEntry(
        index: (em['index'] as num).toInt(),
        symbolId: (em['symbolId'] as num).toInt(),
        stitchCount: (em['stitchCount'] as num).toInt(),
        thread: ThreadColor(
          brand: ThreadBrand.fromId(tm['brand'].toString()),
          code: tm['code'].toString(),
          name: tm['name'].toString(),
          hex: tm['hex'].toString(),
          r: r,
          g: g,
          b: b,
          lab: ColorScience.rgbToLab(r, g, b),
        ),
      );
    }).toList(growable: false);

    final gridList = (map['grid'] as List<dynamic>)
        .map((v) => (v as num).toInt())
        .toList(growable: false);
    final completed = (map['completedStitches'] as List<dynamic>? ?? const [])
        .map((v) => (v as num).toInt())
        .toSet();
    final checked = (map['checkedShoppingCodes'] as List<dynamic>? ?? const [])
        .map((v) => v.toString())
        .toSet();

    return CrossStitchPattern(
      id: map['id'].toString(),
      title: map['title'].toString(),
      width: (map['width'] as num).toInt(),
      height: (map['height'] as num).toInt(),
      brand: brand,
      fabricCount: FabricCount.fromCount((map['fabricCount'] as num).toInt()),
      palette: palette,
      grid: Int16List.fromList(gridList),
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      antiConfettiApplied: (map['antiConfettiApplied'] as num?)?.toDouble() ?? 0.0,
      completedStitches: completed,
      checkedShoppingCodes: checked,
    );
  }
}
