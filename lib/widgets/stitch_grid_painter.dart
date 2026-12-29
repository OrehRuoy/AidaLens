import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../engine/color_science.dart';
import '../engine/symbol_catalog.dart';
import '../models/pattern_models.dart';

/// 60fps zoomable CustomPainter for cross-stitch previews and the Tap-to-Mark Tracker.
/// Uses strict viewport culling so 300x300 grids (90,000 stitches) pan and zoom smoothly.
class StitchGridPainter extends CustomPainter {
  StitchGridPainter({
    required this.pattern,
    required this.cellSize,
    required this.offset,
    this.highlightedPaletteIndex,
    this.showSymbols = true,
    this.showCompletedOverlay = true,
    this.showGridLines = true,
    this.warmNightMode = false,
    this.revision = 0,
  });

  final CrossStitchPattern pattern;
  final double cellSize;
  final Offset offset;
  final int? highlightedPaletteIndex;
  final bool showSymbols;
  final bool showCompletedOverlay;
  final bool showGridLines;
  final bool warmNightMode;
  final int revision;

  @override
  void paint(Canvas canvas, Size size) {
    final fabricColor =
        warmNightMode ? const Color(0xFF2C2925) : const Color(0xFFF6F1E8);
    canvas.drawRect(Offset.zero & size, Paint()..color = fabricColor);

    final gridW = pattern.width * cellSize;
    final gridH = pattern.height * cellSize;

    // Viewport culling: only iterate visible stitch cells
    final startX = math.max(0, ((-offset.dx) / cellSize).floor());
    final endX = math.min(pattern.width, ((size.width - offset.dx) / cellSize).ceil());
    final startY = math.max(0, ((-offset.dy) / cellSize).floor());
    final endY = math.min(pattern.height, ((size.height - offset.dy) / cellSize).ceil());

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final doneOverlayPaint = Paint()
      ..color = (warmNightMode ? const Color(0xFF1E1C1A) : const Color(0xFFFAF6F0))
          .withValues(alpha: 0.62)
      ..style = PaintingStyle.fill;
    final doneCheckPaint = Paint()
      ..color = warmNightMode ? const Color(0xFF6EA994) : const Color(0xFF2E5E4E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (cellSize * 0.12).clamp(1.0, 2.6)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final drawSymbolsNow = showSymbols && cellSize >= 13.0;
    final drawStitchTexture = !drawSymbolsNow && cellSize >= 6.0;

    final stitchShadow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = (cellSize * 0.16).clamp(0.8, 2.4);

    for (int y = startY; y < endY; y++) {
      final top = offset.dy + y * cellSize;
      final rowOffset = y * pattern.width;
      for (int x = startX; x < endX; x++) {
        final cellIdx = rowOffset + x;
        final palIdx = pattern.grid[cellIdx];
        if (palIdx < 0 || palIdx >= pattern.palette.length) continue;

        final entry = pattern.palette[palIdx];
        final thread = entry.thread;
        final left = offset.dx + x * cellSize;
        final rect = Rect.fromLTWH(left, top, cellSize, cellSize);

        final isDimmed = highlightedPaletteIndex != null &&
            highlightedPaletteIndex != palIdx;
        final isCompleted =
            showCompletedOverlay && pattern.completedStitches.contains(cellIdx);

        if (isDimmed) {
          fillPaint.color = Color.fromARGB(
            255,
            ((thread.r * 0.25) + (warmNightMode ? 44 : 242) * 0.75).round(),
            ((thread.g * 0.25) + (warmNightMode ? 41 : 237) * 0.75).round(),
            ((thread.b * 0.25) + (warmNightMode ? 37 : 228) * 0.75).round(),
          );
        } else {
          fillPaint.color = Color(thread.argb);
        }

        canvas.drawRect(rect, fillPaint);

        if (drawStitchTexture && !isDimmed && !isCompleted) {
          final lum = ColorScience.relativeLuminance(thread.r, thread.g, thread.b);
          stitchShadow.color = (lum > 0.45 ? Colors.black : Colors.white)
              .withValues(alpha: 0.14);
          final inset = cellSize * 0.2;
          canvas.drawLine(
            Offset(left + inset, top + inset),
            Offset(left + cellSize - inset, top + cellSize - inset),
            stitchShadow,
          );
          canvas.drawLine(
            Offset(left + cellSize - inset, top + inset),
            Offset(left + inset, top + cellSize - inset),
            stitchShadow,
          );
        }

        if (drawSymbolsNow && !isCompleted) {
          final lum = ColorScience.relativeLuminance(thread.r, thread.g, thread.b);
          final symColor = isDimmed
              ? (warmNightMode ? Colors.white24 : Colors.black26)
              : (lum > 0.36 ? const Color(0xFF1F1C19) : Colors.white);
          SymbolCatalog.drawOnCanvas(canvas, rect, entry.symbolId, symColor);
        }

        if (isCompleted) {
          canvas.drawRect(rect, doneOverlayPaint);
          if (cellSize >= 10.0) {
            final p = Path()
              ..moveTo(left + cellSize * 0.24, top + cellSize * 0.52)
              ..lineTo(left + cellSize * 0.43, top + cellSize * 0.71)
              ..lineTo(left + cellSize * 0.76, top + cellSize * 0.31);
            canvas.drawPath(p, doneCheckPaint);
          }
        }
      }
    }

    // Grid lines (minor when zoomed in, bold 10x10 major always when visible)
    if (showGridLines) {
      if (cellSize >= 8.0) {
        final minorPaint = Paint()
          ..color = (warmNightMode ? Colors.white : const Color(0xFF23201D))
              .withValues(alpha: 0.14)
          ..strokeWidth = 0.6;
        for (int x = startX; x <= endX; x++) {
          if (x % 10 == 0) continue;
          final dx = offset.dx + x * cellSize;
          canvas.drawLine(
            Offset(dx, math.max(0, offset.dy)),
            Offset(dx, math.min(size.height, offset.dy + gridH)),
            minorPaint,
          );
        }
        for (int y = startY; y <= endY; y++) {
          if (y % 10 == 0) continue;
          final dy = offset.dy + y * cellSize;
          canvas.drawLine(
            Offset(math.max(0, offset.dx), dy),
            Offset(math.min(size.width, offset.dx + gridW), dy),
            minorPaint,
          );
        }
      }

      if (cellSize >= 3.2) {
        final majorPaint = Paint()
          ..color = (warmNightMode
                  ? const Color(0xFFE6DDD0)
                  : const Color(0xFF23201D))
              .withValues(alpha: 0.55)
          ..strokeWidth = cellSize >= 10 ? 1.4 : 0.9;
        for (int x = (startX ~/ 10) * 10; x <= endX; x += 10) {
          if (x < 0 || x > pattern.width) continue;
          final dx = offset.dx + x * cellSize;
          canvas.drawLine(
            Offset(dx, math.max(0, offset.dy)),
            Offset(dx, math.min(size.height, offset.dy + gridH)),
            majorPaint,
          );
        }
        for (int y = (startY ~/ 10) * 10; y <= endY; y += 10) {
          if (y < 0 || y > pattern.height) continue;
          final dy = offset.dy + y * cellSize;
          canvas.drawLine(
            Offset(math.max(0, offset.dx), dy),
            Offset(math.min(size.width, offset.dx + gridW), dy),
            majorPaint,
          );
        }
      }
    }

    // Outer chart border
    final borderPaint = Paint()
      ..color = warmNightMode ? const Color(0xFF6B6258) : const Color(0xFF23201D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawRect(Rect.fromLTWH(offset.dx, offset.dy, gridW, gridH), borderPaint);
  }

  @override
  bool shouldRepaint(covariant StitchGridPainter old) {
    return old.pattern != pattern ||
        old.cellSize != cellSize ||
        old.offset != offset ||
        old.highlightedPaletteIndex != highlightedPaletteIndex ||
        old.showSymbols != showSymbols ||
        old.showCompletedOverlay != showCompletedOverlay ||
        old.showGridLines != showGridLines ||
        old.warmNightMode != warmNightMode ||
        old.revision != revision;
  }
}

/// Small vector symbol badge widget for thread legend rows & swatch chips.
class ThreadSymbolBadge extends StatelessWidget {
  const ThreadSymbolBadge({
    super.key,
    required this.symbolId,
    required this.thread,
    this.size = 28,
  });

  final int symbolId;
  final ThreadColor thread;
  final double size;

  @override
  Widget build(BuildContext context) {
    final lum = ColorScience.relativeLuminance(thread.r, thread.g, thread.b);
    final symColor = lum > 0.36 ? const Color(0xFF23201D) : Colors.white;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Color(thread.argb),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
          width: 1,
        ),
      ),
      child: CustomPaint(
        painter: _SingleSymbolPainter(symbolId: symbolId, color: symColor),
      ),
    );
  }
}

class _SingleSymbolPainter extends CustomPainter {
  const _SingleSymbolPainter({required this.symbolId, required this.color});

  final int symbolId;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    SymbolCatalog.drawOnCanvas(canvas, Offset.zero & size, symbolId, color);
  }

  @override
  bool shouldRepaint(covariant _SingleSymbolPainter old) =>
      old.symbolId != symbolId || old.color != color;
}
