import 'dart:typed_data';

import '../models/pattern_models.dart';
import 'color_science.dart';

/// Merges isolated 1-2 stitch outlier pixels ("confetti") into their dominant
/// neighboring thread color while preserving strong edges.
class AntiConfetti {
  AntiConfetti._();

  /// Counts stitches belonging to isolated 4-connected components of size <= 2.
  static int countConfettiStitches(Int16List grid, int width, int height) {
    final visited = Uint8List(grid.length);
    int confetti = 0;
    final stack = <int>[];

    for (int i = 0; i < grid.length; i++) {
      if (visited[i] != 0 || grid[i] < 0) continue;
      final color = grid[i];
      stack.clear();
      stack.add(i);
      visited[i] = 1;
      int size = 0;

      while (stack.isNotEmpty) {
        final idx = stack.removeLast();
        size++;
        final x = idx % width;
        final y = idx ~/ width;

        if (x > 0) {
          final n = idx - 1;
          if (visited[n] == 0 && grid[n] == color) {
            visited[n] = 1;
            stack.add(n);
          }
        }
        if (x + 1 < width) {
          final n = idx + 1;
          if (visited[n] == 0 && grid[n] == color) {
            visited[n] = 1;
            stack.add(n);
          }
        }
        if (y > 0) {
          final n = idx - width;
          if (visited[n] == 0 && grid[n] == color) {
            visited[n] = 1;
            stack.add(n);
          }
        }
        if (y + 1 < height) {
          final n = idx + width;
          if (visited[n] == 0 && grid[n] == color) {
            visited[n] = 1;
            stack.add(n);
          }
        }
      }

      if (size <= 2) {
        confetti += size;
      }
    }
    return confetti;
  }

  /// Applies Anti-Confetti cleanup to a copy of [grid].
  /// [strength] ranges from 0.0 (no change) to 1.0 (full cleanup of 1-3 stitch speckles).
  static Int16List apply({
    required Int16List grid,
    required int width,
    required int height,
    required List<ThreadColor> paletteThreads,
    required double strength,
  }) {
    final out = Int16List.fromList(grid);
    final s = strength.clamp(0.0, 1.0);
    if (s <= 0.001 || width < 3 || height < 3) return out;

    // Max component size to merge scales with strength:
    // 0.01..0.35 -> size 1; 0.35..0.85 -> size <= 2; > 0.85 -> size <= 3.
    final maxClusterSize = s > 0.85 ? 3 : (s >= 0.30 ? 2 : 1);
    // Edge-protection CIEDE2000 threshold: preserves stark highlights at low strength,
    // relaxes smoothly as the user slides Anti-Confetti higher.
    final maxDeltaE = 18.0 + s * 85.0;
    final passes = s >= 0.65 ? 2 : 1;

    for (int pass = 0; pass < passes; pass++) {
      final visited = Uint8List(out.length);
      final component = <int>[];
      final queue = <int>[];

      for (int i = 0; i < out.length; i++) {
        if (visited[i] != 0 || out[i] < 0) continue;
        final color = out[i];
        component.clear();
        queue.clear();
        queue.add(i);
        visited[i] = 1;

        while (queue.isNotEmpty) {
          final idx = queue.removeLast();
          component.add(idx);
          final x = idx % width;
          final y = idx ~/ width;

          void tryPush(int n) {
            if (visited[n] == 0 && out[n] == color) {
              visited[n] = 1;
              queue.add(n);
            }
          }

          if (x > 0) tryPush(idx - 1);
          if (x + 1 < width) tryPush(idx + 1);
          if (y > 0) tryPush(idx - width);
          if (y + 1 < height) tryPush(idx + width);
        }

        if (component.length > maxClusterSize) continue;

        // Collect 8-connected neighbor color frequencies around this tiny component.
        final neighborCounts = <int, int>{};
        for (final idx in component) {
          final cx = idx % width;
          final cy = idx ~/ width;
          for (int dy = -1; dy <= 1; dy++) {
            final ny = cy + dy;
            if (ny < 0 || ny >= height) continue;
            for (int dx = -1; dx <= 1; dx++) {
              if (dx == 0 && dy == 0) continue;
              final nx = cx + dx;
              if (nx < 0 || nx >= width) continue;
              final nColor = out[ny * width + nx];
              if (nColor >= 0 && nColor != color) {
                // Cardinal neighbors weigh slightly more than diagonals.
                final weight = (dx == 0 || dy == 0) ? 2 : 1;
                neighborCounts[nColor] = (neighborCounts[nColor] ?? 0) + weight;
              }
            }
          }
        }

        if (neighborCounts.isEmpty) continue;

        final srcLab = paletteThreads[color].lab;
        int bestNeighbor = -1;
        double bestScore = -1.0;

        for (final entry in neighborCounts.entries) {
          final nColor = entry.key;
          final weight = entry.value;
          final de = ColorScience.deltaE2000(srcLab, paletteThreads[nColor].lab);
          if (de > maxDeltaE) continue;
          // Higher neighbor weight and closer perceptual color win.
          final score = weight / (1.0 + de * 0.08);
          if (score > bestScore) {
            bestScore = score;
            bestNeighbor = nColor;
          }
        }

        if (bestNeighbor >= 0) {
          for (final idx in component) {
            out[idx] = bestNeighbor;
          }
        }
      }
    }

    return out;
  }
}
