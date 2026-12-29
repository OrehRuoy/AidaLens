import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../models/pattern_models.dart';
import 'anti_confetti.dart';
import 'color_science.dart';

class PatternGenerationRequest {
  const PatternGenerationRequest({
    required this.imageBytes,
    required this.title,
    required this.config,
    required this.palette,
    this.id,
  });

  final Uint8List imageBytes;
  final String title;
  final PatternConfig config;
  final List<ThreadColor> palette;
  final String? id;
}

/// 100% offline image-to-cross-stitch engine using CIELAB quantization + CIEDE2000 matching.
class PaletteMatcher {
  PaletteMatcher._();

  /// Runs pattern generation on a background Isolate so UI sliders stay smooth.
  static Future<CrossStitchPattern> generateAsync(
    PatternGenerationRequest request,
  ) {
    return compute(generateSync, request);
  }

  /// Synchronous deterministic pattern generator (safe to call in isolates and tests).
  static CrossStitchPattern generateSync(PatternGenerationRequest request) {
    final decoded = img.decodeImage(request.imageBytes);
    if (decoded == null) {
      throw const FormatException('Could not decode image bytes.');
    }

    final cfg = request.config;
    final srcW = decoded.width;
    final srcH = decoded.height;

    final cropX = (cfg.cropLeft.clamp(0.0, 0.95) * srcW).round();
    final cropY = (cfg.cropTop.clamp(0.0, 0.95) * srcH).round();
    final cropW = math.max(
      1,
      ((cfg.cropRight.clamp(cfg.cropLeft + 0.05, 1.0) - cfg.cropLeft) * srcW)
          .round(),
    );
    final cropH = math.max(
      1,
      ((cfg.cropBottom.clamp(cfg.cropTop + 0.05, 1.0) - cfg.cropTop) * srcH)
          .round(),
    );

    final cropped = img.copyCrop(
      decoded,
      x: cropX,
      y: cropY,
      width: math.min(cropW, srcW - cropX),
      height: math.min(cropH, srcH - cropY),
    );

    final targetW = cfg.gridWidth.clamp(40, 300);
    final aspect = cropped.height / cropped.width;
    final targetH = (targetW * aspect).round().clamp(40, 300);

    final resized = img.copyResize(
      cropped,
      width: targetW,
      height: targetH,
      interpolation: img.Interpolation.average,
    );

    final pixelCount = targetW * targetH;
    final pixelLabs = List<LabColor>.filled(pixelCount, const LabColor(0, 0, 0));

    final brightOffset = cfg.brightness * 255.0;
    final contrast = cfg.contrast;

    for (int y = 0; y < targetH; y++) {
      for (int x = 0; x < targetW; x++) {
        final p = resized.getPixel(x, y);
        int adjust(num c) {
          final v = ((c.toDouble() - 128.0) * contrast + 128.0 + brightOffset)
              .round();
          return v.clamp(0, 255);
        }

        final r = adjust(p.r);
        final g = adjust(p.g);
        final b = adjust(p.b);
        pixelLabs[y * targetW + x] = ColorScience.rgbToLab(r, g, b);
      }
    }

    // Step 1: Deterministic k-means++ quantization in CIELAB space to cfg.maxColors.
    final k = math.min(cfg.maxColors.clamp(8, 64), request.palette.length);
    final centroids = _kMeansLab(pixelLabs, k);

    // Step 2: Snap each centroid to the closest authentic DMC/Anchor thread via CIEDE2000.
    final uniqueThreads = <String, ThreadColor>{};
    for (final c in centroids) {
      final matched = ColorScience.findNearestThread(c, request.palette);
      uniqueThreads[matched.code] = matched;
    }
    final activeThreads = uniqueThreads.values.toList(growable: false);

    // Step 3: Assign every stitch cell to its closest active thread via CIEDE2000.
    final rawGrid = Int16List(pixelCount);
    for (int i = 0; i < pixelCount; i++) {
      final lab = pixelLabs[i];
      int bestIdx = 0;
      double bestDe = double.infinity;
      for (int t = 0; t < activeThreads.length; t++) {
        final de = ColorScience.deltaE2000(lab, activeThreads[t].lab);
        if (de < bestDe) {
          bestDe = de;
          bestIdx = t;
        }
      }
      rawGrid[i] = bestIdx;
    }

    // Step 4: Apply Anti-Confetti cleanup if enabled.
    final cleanedGrid = AntiConfetti.apply(
      grid: rawGrid,
      width: targetW,
      height: targetH,
      paletteThreads: activeThreads,
      strength: cfg.antiConfetti,
    );

    // Step 5: Count stitches, drop unused colors, sort by stitchCount descending.
    final counts = List<int>.filled(activeThreads.length, 0);
    for (int i = 0; i < cleanedGrid.length; i++) {
      final c = cleanedGrid[i];
      if (c >= 0) counts[c]++;
    }

    final usedIndices = <int>[];
    for (int i = 0; i < counts.length; i++) {
      if (counts[i] > 0) usedIndices.add(i);
    }
    usedIndices.sort((a, b) => counts[b].compareTo(counts[a]));

    final remap = List<int>.filled(activeThreads.length, -1);
    final entries = <PatternPaletteEntry>[];
    for (int newIdx = 0; newIdx < usedIndices.length; newIdx++) {
      final oldIdx = usedIndices[newIdx];
      remap[oldIdx] = newIdx;
      entries.add(
        PatternPaletteEntry(
          index: newIdx,
          symbolId: newIdx,
          thread: activeThreads[oldIdx],
          stitchCount: counts[oldIdx],
        ),
      );
    }

    final finalGrid = Int16List(pixelCount);
    for (int i = 0; i < pixelCount; i++) {
      final old = cleanedGrid[i];
      finalGrid[i] = old >= 0 ? remap[old] : -1;
    }

    return CrossStitchPattern(
      id: request.id ?? 'pat_${DateTime.now().microsecondsSinceEpoch}',
      title: request.title,
      width: targetW,
      height: targetH,
      brand: cfg.brand,
      fabricCount: cfg.fabricCount,
      palette: entries,
      grid: finalGrid,
      createdAt: DateTime.now(),
      antiConfettiApplied: cfg.antiConfetti,
    );
  }

  /// Deterministic farthest-point seeding + Lloyd iterations in CIELAB space.
  static List<LabColor> _kMeansLab(List<LabColor> pixels, int k) {
    // Subsample evenly if image is huge so k-means stays fast on 300x300 grids.
    final stride = math.max(1, pixels.length ~/ 4000);
    final samples = <LabColor>[];
    for (int i = 0; i < pixels.length; i += stride) {
      samples.add(pixels[i]);
    }
    if (samples.isEmpty) return const [LabColor(50, 0, 0)];

    final effectiveK = math.min(k, samples.length);
    final centroids = <LabColor>[samples.first];
    final minDistSq = List<double>.filled(samples.length, double.infinity);

    double distSq(LabColor a, LabColor b) {
      final dl = a.l - b.l;
      final da = a.a - b.a;
      final db = a.b - b.b;
      return dl * dl + da * da + db * db;
    }

    for (int c = 1; c < effectiveK; c++) {
      final last = centroids.last;
      int farthestIdx = 0;
      double farthestDist = -1.0;
      for (int i = 0; i < samples.length; i++) {
        final d = distSq(samples[i], last);
        if (d < minDistSq[i]) minDistSq[i] = d;
        if (minDistSq[i] > farthestDist) {
          farthestDist = minDistSq[i];
          farthestIdx = i;
        }
      }
      if (farthestDist <= 0.0001) break;
      centroids.add(samples[farthestIdx]);
    }

    final nClusters = centroids.length;
    final assignments = Int32List(samples.length);

    for (int iter = 0; iter < 8; iter++) {
      bool changed = false;
      final sumL = Float64List(nClusters);
      final sumA = Float64List(nClusters);
      final sumB = Float64List(nClusters);
      final count = Int32List(nClusters);

      for (int i = 0; i < samples.length; i++) {
        final p = samples[i];
        int best = 0;
        double bestD = double.infinity;
        for (int c = 0; c < nClusters; c++) {
          final d = distSq(p, centroids[c]);
          if (d < bestD) {
            bestD = d;
            best = c;
          }
        }
        if (assignments[i] != best) {
          assignments[i] = best;
          changed = true;
        }
        sumL[best] += p.l;
        sumA[best] += p.a;
        sumB[best] += p.b;
        count[best]++;
      }

      for (int c = 0; c < nClusters; c++) {
        if (count[c] > 0) {
          centroids[c] = LabColor(
            sumL[c] / count[c],
            sumA[c] / count[c],
            sumB[c] / count[c],
          );
        }
      }
      if (!changed) break;
    }

    return centroids;
  }
}
