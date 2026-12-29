import 'dart:convert';

import 'package:flutter/services.dart';

import '../config/app_brand.dart';
import '../models/pattern_models.dart';
import 'color_science.dart';

/// Loads and caches the bundled offline DMC (454) and Anchor (444) palettes.
class PaletteRepository {
  PaletteRepository._();

  static final Map<ThreadBrand, List<ThreadColor>> _cache = {};

  static Future<List<ThreadColor>> loadPalette(ThreadBrand brand) async {
    final cached = _cache[brand];
    if (cached != null) return cached;

    final assetPath = brand == ThreadBrand.dmc
        ? AppBrand.dmcPaletteAsset
        : AppBrand.anchorPaletteAsset;
    final raw = await rootBundle.loadString(assetPath);
    final list = parsePaletteJson(raw, brand);
    _cache[brand] = list;
    return list;
  }

  static List<ThreadColor> parsePaletteJson(String rawJson, ThreadBrand brand) {
    final decoded = jsonDecode(rawJson) as List<dynamic>;
    return List<ThreadColor>.unmodifiable(
      decoded.map((item) {
        final map = item as Map<String, dynamic>;
        final r = (map['r'] as num).toInt();
        final g = (map['g'] as num).toInt();
        final b = (map['b'] as num).toInt();
        return ThreadColor(
          brand: brand,
          code: map['code'].toString(),
          name: map['name'].toString(),
          hex: map['hex'].toString(),
          r: r,
          g: g,
          b: b,
          lab: ColorScience.rgbToLab(r, g, b),
        );
      }),
    );
  }
}
