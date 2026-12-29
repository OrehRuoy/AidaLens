import 'dart:typed_data';

enum ThreadBrand {
  dmc,
  anchor;

  String get displayName => this == ThreadBrand.dmc ? 'DMC' : 'Anchor';
  String get id => name;

  static ThreadBrand fromId(String value) {
    return value.toLowerCase() == 'anchor' ? ThreadBrand.anchor : ThreadBrand.dmc;
  }
}

enum FabricCount {
  aida14(14, '14ct Aida'),
  aida16(16, '16ct Aida'),
  aida18(18, '18ct Aida');

  const FabricCount(this.stitchesPerInch, this.label);

  final int stitchesPerInch;
  final String label;

  static FabricCount fromCount(int count) {
    for (final fc in values) {
      if (fc.stitchesPerInch == count) return fc;
    }
    return FabricCount.aida14;
  }
}

class LabColor {
  const LabColor(this.l, this.a, this.b);

  final double l;
  final double a;
  final double b;
}

class ThreadColor {
  const ThreadColor({
    required this.brand,
    required this.code,
    required this.name,
    required this.hex,
    required this.r,
    required this.g,
    required this.b,
    required this.lab,
  });

  final ThreadBrand brand;
  final String code;
  final String name;
  final String hex;
  final int r;
  final int g;
  final int b;
  final LabColor lab;

  int get argb => 0xFF000000 | (r << 16) | (g << 8) | b;

  Map<String, dynamic> toJson() => {
        'brand': brand.id,
        'code': code,
        'name': name,
        'hex': hex,
        'r': r,
        'g': g,
        'b': b,
      };
}

class PatternPaletteEntry {
  const PatternPaletteEntry({
    required this.index,
    required this.symbolId,
    required this.thread,
    required this.stitchCount,
  });

  final int index;
  final int symbolId;
  final ThreadColor thread;
  final int stitchCount;

  PatternPaletteEntry copyWith({
    int? index,
    int? symbolId,
    ThreadColor? thread,
    int? stitchCount,
  }) {
    return PatternPaletteEntry(
      index: index ?? this.index,
      symbolId: symbolId ?? this.symbolId,
      thread: thread ?? this.thread,
      stitchCount: stitchCount ?? this.stitchCount,
    );
  }
}

class PatternConfig {
  const PatternConfig({
    this.gridWidth = 80,
    this.maxColors = 24,
    this.antiConfetti = 0.45,
    this.brand = ThreadBrand.dmc,
    this.fabricCount = FabricCount.aida14,
    this.brightness = 0.0,
    this.contrast = 1.0,
    this.cropLeft = 0.0,
    this.cropTop = 0.0,
    this.cropRight = 1.0,
    this.cropBottom = 1.0,
  });

  /// Target width in stitches (40..300). Height preserves cropped aspect ratio (clamped 40..300).
  final int gridWidth;

  /// Maximum distinct thread colors (8..64).
  final int maxColors;

  /// Anti-Confetti strength (0.0 = off, 1.0 = aggressive cleanup of 1-2 stitch outliers).
  final double antiConfetti;

  final ThreadBrand brand;
  final FabricCount fabricCount;

  /// -0.35..+0.35
  final double brightness;

  /// 0.7..1.4
  final double contrast;

  /// Normalized crop rect (0..1).
  final double cropLeft;
  final double cropTop;
  final double cropRight;
  final double cropBottom;

  PatternConfig copyWith({
    int? gridWidth,
    int? maxColors,
    double? antiConfetti,
    ThreadBrand? brand,
    FabricCount? fabricCount,
    double? brightness,
    double? contrast,
    double? cropLeft,
    double? cropTop,
    double? cropRight,
    double? cropBottom,
  }) {
    return PatternConfig(
      gridWidth: (gridWidth ?? this.gridWidth).clamp(40, 300),
      maxColors: (maxColors ?? this.maxColors).clamp(8, 64),
      antiConfetti: (antiConfetti ?? this.antiConfetti).clamp(0.0, 1.0),
      brand: brand ?? this.brand,
      fabricCount: fabricCount ?? this.fabricCount,
      brightness: (brightness ?? this.brightness).clamp(-0.35, 0.35),
      contrast: (contrast ?? this.contrast).clamp(0.7, 1.4),
      cropLeft: cropLeft ?? this.cropLeft,
      cropTop: cropTop ?? this.cropTop,
      cropRight: cropRight ?? this.cropRight,
      cropBottom: cropBottom ?? this.cropBottom,
    );
  }
}

class CrossStitchPattern {
  CrossStitchPattern({
    required this.id,
    required this.title,
    required this.width,
    required this.height,
    required this.brand,
    required this.fabricCount,
    required this.palette,
    required this.grid,
    required this.createdAt,
    this.antiConfettiApplied = 0.0,
    Set<int>? completedStitches,
    Set<String>? checkedShoppingCodes,
  })  : completedStitches = completedStitches ?? <int>{},
        checkedShoppingCodes = checkedShoppingCodes ?? <String>{};

  final String id;
  final String title;
  final int width;
  final int height;
  final ThreadBrand brand;
  final FabricCount fabricCount;
  final List<PatternPaletteEntry> palette;

  /// Row-major grid of length width * height.
  /// Each value is an index into [palette], or -1 for an empty/unstitched cell.
  final Int16List grid;

  final DateTime createdAt;
  final double antiConfettiApplied;

  /// Cell indices (y * width + x) marked complete by the user.
  final Set<int> completedStitches;

  /// Thread codes checked off in the Skein Shopping List.
  final Set<String> checkedShoppingCodes;

  int get totalStitches {
    int count = 0;
    for (int i = 0; i < grid.length; i++) {
      if (grid[i] >= 0) count++;
    }
    return count;
  }

  int get completedCount => completedStitches.length;

  int get remainingCount => (totalStitches - completedCount).clamp(0, totalStitches);

  double get progressFraction {
    final total = totalStitches;
    if (total == 0) return 0.0;
    return (completedCount / total).clamp(0.0, 1.0);
  }

  int completedForColor(int paletteIndex) {
    int count = 0;
    for (final cell in completedStitches) {
      if (cell >= 0 && cell < grid.length && grid[cell] == paletteIndex) {
        count++;
      }
    }
    return count;
  }

  bool get isSmallGrid => width <= 60 && height <= 60;

  int cellAt(int x, int y) => grid[y * width + x];

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'width': width,
        'height': height,
        'brand': brand.id,
        'fabricCount': fabricCount.stitchesPerInch,
        'antiConfettiApplied': antiConfettiApplied,
        'createdAt': createdAt.toIso8601String(),
        'palette': palette
            .map((e) => {
                  'index': e.index,
                  'symbolId': e.symbolId,
                  'stitchCount': e.stitchCount,
                  'thread': e.thread.toJson(),
                })
            .toList(),
        'grid': grid.toList(),
        'completedStitches': completedStitches.toList(),
        'checkedShoppingCodes': checkedShoppingCodes.toList(),
      };
}

class FinishedDimensions {
  const FinishedDimensions({
    required this.widthInches,
    required this.heightInches,
    required this.widthCm,
    required this.heightCm,
  });

  final double widthInches;
  final double heightInches;
  final double widthCm;
  final double heightCm;
}

class SkeinRequirement {
  const SkeinRequirement({
    required this.entry,
    required this.skeins,
    required this.metersNeeded,
  });

  final PatternPaletteEntry entry;
  final int skeins;
  final double metersNeeded;
}
