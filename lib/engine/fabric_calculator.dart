import 'dart:math' as math;

import '../models/pattern_models.dart';

/// Computes finished fabric dimensions and exact DMC/Anchor skein shopping lists.
class FabricCalculator {
  FabricCalculator._();

  static const double _cmPerInch = 2.54;

  /// Standard 6-strand embroidery floss skein is 8 meters (24 meters of 2-strand thread).
  static const double _twoStrandMetersPerSkein = 24.0;

  /// 20% craft safety margin for starts, ends, and travel on the back.
  static const double _safetyMargin = 1.20;

  /// Approximate 2-strand thread consumed per full cross-stitch in meters.
  static double _metersPerStitch(FabricCount fabric) {
    switch (fabric) {
      case FabricCount.aida14:
        return 0.0132; // ~1,515 stitches per skein with 20% margin
      case FabricCount.aida16:
        return 0.0118; // ~1,695 stitches per skein with 20% margin
      case FabricCount.aida18:
        return 0.0106; // ~1,886 stitches per skein with 20% margin
    }
  }

  static FinishedDimensions finishedDimensions({
    required int gridWidth,
    required int gridHeight,
    required FabricCount fabricCount,
  }) {
    final wIn = gridWidth / fabricCount.stitchesPerInch;
    final hIn = gridHeight / fabricCount.stitchesPerInch;
    return FinishedDimensions(
      widthInches: wIn,
      heightInches: hIn,
      widthCm: wIn * _cmPerInch,
      heightCm: hIn * _cmPerInch,
    );
  }

  static List<SkeinRequirement> calculateSkeins({
    required List<PatternPaletteEntry> palette,
    required FabricCount fabricCount,
  }) {
    final perStitch = _metersPerStitch(fabricCount);
    return palette.map((entry) {
      final meters = entry.stitchCount * perStitch * _safetyMargin;
      final skeins = entry.stitchCount <= 0
          ? 0
          : math.max(1, (meters / _twoStrandMetersPerSkein).ceil());
      return SkeinRequirement(
        entry: entry,
        skeins: skeins,
        metersNeeded: meters,
      );
    }).toList(growable: false);
  }

  static int totalSkeins(List<SkeinRequirement> items) {
    return items.fold(0, (sum, item) => sum + item.skeins);
  }
}
