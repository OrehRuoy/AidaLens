import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../config/app_brand.dart';
import '../engine/color_science.dart';
import '../engine/fabric_calculator.dart';
import '../engine/symbol_catalog.dart';
import '../models/pattern_models.dart';

class PdfExportResult {
  const PdfExportResult({
    required this.bytes,
    required this.totalPages,
    required this.chartPagesIncluded,
    required this.totalChartPages,
    required this.isSampleOnly,
  });

  final Uint8List bytes;
  final int totalPages;
  final int chartPagesIncluded;
  final int totalChartPages;
  final bool isSampleOnly;
}

/// Generates crisp printable multi-page vector symbol PDFs with zero font-glyph issues.
class PatternPdfExporter {
  PatternPdfExporter._();

  static const int _tileCols = 40;
  static const int _tileRows = 50;
  static const int _overlap = 2;

  static const PdfColor _linenBg = PdfColor.fromInt(0xFFFAF6F0);
  static const PdfColor _sage = PdfColor.fromInt(0xFF2E5E4E);
  static const PdfColor _terracotta = PdfColor.fromInt(0xFFC45C3E);
  static const PdfColor _charcoal = PdfColor.fromInt(0xFF23201D);
  static const PdfColor _border = PdfColor.fromInt(0xFFD9CEBE);
  static const PdfColor _overlapShade = PdfColor.fromInt(0xFFEFE8DC);

  /// Calculates whether a pattern is eligible for free full export (small grid <= 60x60)
  /// or requires Pro/credit for full multi-page export.
  static bool canExportFullForFree(CrossStitchPattern pattern) {
    return pattern.width <= AppBrand.maxFreeSmallGrid &&
        pattern.height <= AppBrand.maxFreeSmallGrid;
  }

  /// Generates the vector PDF.
  /// If [fullExport] is false and the pattern is larger than [AppBrand.maxFreeSmallGrid],
  /// exports Cover + Page 1 Chart Sample + Thread Legend so users can verify print quality.
  static Future<PdfExportResult> export(
    CrossStitchPattern pattern, {
    required bool fullExport,
    bool colorCells = true,
  }) async {
    final doc = pw.Document(
      title: pattern.title,
      author: AppBrand.displayName,
    );

    final dims = FabricCalculator.finishedDimensions(
      gridWidth: pattern.width,
      gridHeight: pattern.height,
      fabricCount: pattern.fabricCount,
    );
    final skeins = FabricCalculator.calculateSkeins(
      palette: pattern.palette,
      fabricCount: pattern.fabricCount,
    );
    final totalSkeins = FabricCalculator.totalSkeins(skeins);

    final pagesX = (pattern.width / _tileCols).ceil();
    final pagesY = (pattern.height / _tileRows).ceil();
    final totalChartPages = pagesX * pagesY;
    final allowFull = fullExport || canExportFullForFree(pattern);
    final isSampleOnly = !allowFull && totalChartPages > 1;
    final chartPagesToRender = isSampleOnly ? 1 : totalChartPages;

    // 1. Cover Page
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(36),
        build: (context) => _buildCoverPage(
          pattern: pattern,
          dims: dims,
          totalSkeins: totalSkeins,
          pagesX: pagesX,
          pagesY: pagesY,
          isSampleOnly: isSampleOnly,
        ),
      ),
    );

    // 2. Tiled Vector Symbol Chart Page(s)
    int rendered = 0;
    for (int py = 0; py < pagesY; py++) {
      for (int px = 0; px < pagesX; px++) {
        if (rendered >= chartPagesToRender) break;
        rendered++;
        final pageIndex = py * pagesX + px + 1;
        final startX = px * _tileCols;
        final startY = py * _tileRows;
        final endX = math.min(pattern.width, startX + _tileCols);
        final endY = math.min(pattern.height, startY + _tileRows);

        final overlapLeft = px > 0 ? math.min(_overlap, startX) : 0;
        final overlapTop = py > 0 ? math.min(_overlap, startY) : 0;

        doc.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.letter,
            margin: const pw.EdgeInsets.fromLTRB(28, 26, 28, 26),
            build: (context) => _buildChartTilePage(
              pattern: pattern,
              pageIndex: pageIndex,
              totalChartPages: totalChartPages,
              px: px,
              py: py,
              pagesX: pagesX,
              pagesY: pagesY,
              startX: startX - overlapLeft,
              startY: startY - overlapTop,
              endX: endX,
              endY: endY,
              overlapLeft: overlapLeft,
              overlapTop: overlapTop,
              colorCells: colorCells,
              isSampleOnly: isSampleOnly,
            ),
          ),
        );
      }
    }

    // 3. Thread Legend & Skein Shopping Page(s)
    const rowsPerLegendPage = 24;
    final legendPageCount = math.max(1, (skeins.length / rowsPerLegendPage).ceil());
    for (int lp = 0; lp < legendPageCount; lp++) {
      final slice = skeins.skip(lp * rowsPerLegendPage).take(rowsPerLegendPage).toList();
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.letter,
          margin: const pw.EdgeInsets.all(32),
          build: (context) => _buildLegendPage(
            pattern: pattern,
            slice: slice,
            legendPage: lp + 1,
            legendPageCount: legendPageCount,
            totalSkeins: totalSkeins,
          ),
        ),
      );
    }

    final bytes = await doc.save();
    return PdfExportResult(
      bytes: bytes,
      totalPages: 1 + chartPagesToRender + legendPageCount,
      chartPagesIncluded: chartPagesToRender,
      totalChartPages: totalChartPages,
      isSampleOnly: isSampleOnly,
    );
  }

  static pw.Widget _buildCoverPage({
    required CrossStitchPattern pattern,
    required FinishedDimensions dims,
    required int totalSkeins,
    required int pagesX,
    required int pagesY,
    required bool isSampleOnly,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: pw.BoxDecoration(
            color: _linenBg,
            border: pw.Border.all(color: _border),
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    pattern.title,
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: _charcoal,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    '${AppBrand.displayName}  |  ${pattern.brand.displayName} Thread Chart',
                    style: pw.TextStyle(fontSize: 10, color: _sage),
                  ),
                ],
              ),
              if (isSampleOnly)
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: pw.BoxDecoration(
                    color: _terracotta,
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Text(
                    'PAGE 1 SAMPLE',
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
        pw.SizedBox(height: 18),
        pw.Expanded(
          child: pw.Center(
            child: pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: PdfColors.white,
                border: pw.Border.all(color: _border),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.CustomPaint(
                size: const PdfPoint(380, 380),
                painter: (canvas, size) {
                  final cellSize = math.min(
                    size.x / pattern.width,
                    size.y / pattern.height,
                  );
                  final drawW = cellSize * pattern.width;
                  final drawH = cellSize * pattern.height;
                  final ox = (size.x - drawW) * 0.5;
                  final oy = (size.y - drawH) * 0.5;

                  for (int y = 0; y < pattern.height; y++) {
                    for (int x = 0; x < pattern.width; x++) {
                      final idx = pattern.grid[y * pattern.width + x];
                      if (idx < 0 || idx >= pattern.palette.length) continue;
                      final t = pattern.palette[idx].thread;
                      canvas
                        ..setFillColor(PdfColor.fromInt(t.argb))
                        ..drawRect(
                          ox + x * cellSize,
                          oy + (pattern.height - 1 - y) * cellSize,
                          cellSize + 0.15,
                          cellSize + 0.15,
                        )
                        ..fillPath();
                    }
                  }
                },
              ),
            ),
          ),
        ),
        pw.SizedBox(height: 18),
        pw.Container(
          padding: const pw.EdgeInsets.all(14),
          decoration: pw.BoxDecoration(
            color: _linenBg,
            border: pw.Border.all(color: _border),
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _statCol('Grid Size', '${pattern.width} x ${pattern.height}'),
              _statCol('Fabric', pattern.fabricCount.label),
              _statCol(
                'Finished Size',
                '${dims.widthInches.toStringAsFixed(1)}" x ${dims.heightInches.toStringAsFixed(1)}" (${dims.widthCm.toStringAsFixed(1)} x ${dims.heightCm.toStringAsFixed(1)} cm)',
              ),
              _statCol('Colors / Skeins', '${pattern.palette.length} / $totalSkeins'),
              _statCol('Chart Tiles', '$pagesX x $pagesY'),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _statCol(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
        pw.SizedBox(height: 2),
        pw.Text(
          value,
          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: _charcoal),
        ),
      ],
    );
  }

  static pw.Widget _buildChartTilePage({
    required CrossStitchPattern pattern,
    required int pageIndex,
    required int totalChartPages,
    required int px,
    required int py,
    required int pagesX,
    required int pagesY,
    required int startX,
    required int startY,
    required int endX,
    required int endY,
    required int overlapLeft,
    required int overlapTop,
    required bool colorCells,
    required bool isSampleOnly,
  }) {
    final cols = endX - startX;
    final rows = endY - startY;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              '${pattern.title}  -  Chart Page $pageIndex of $totalChartPages (Row ${py + 1}/$pagesY, Col ${px + 1}/$pagesX)',
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: _charcoal),
            ),
            pw.Text(
              'Cols ${startX + 1}-$endX  |  Rows ${startY + 1}-$endY',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
          ],
        ),
        pw.SizedBox(height: 6),
        if (overlapLeft > 0 || overlapTop > 0)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 4),
            child: pw.Text(
              'Shaded 2-stitch margin marks overlap with the adjacent page.',
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
            ),
          ),
        pw.Expanded(
          child: pw.LayoutBuilder(
            builder: (context, constraints) {
              final availW = (constraints?.maxWidth ?? 540) - 24;
              final availH = (constraints?.maxHeight ?? 680) - 24;
              final cellSize = math.min(availW / cols, availH / rows).clamp(4.0, 14.0);
              final gridW = cellSize * cols;
              final gridH = cellSize * rows;

              return pw.Center(
                child: pw.SizedBox(
                  width: gridW + 24,
                  height: gridH + 20,
                  child: pw.Stack(
                    children: [
                      // Top column coordinate labels every 10 stitches
                      for (int x = startX; x <= endX; x++)
                        if (x % 10 == 0 && x > startX)
                          pw.Positioned(
                            left: 20 + (x - startX) * cellSize - 8,
                            top: 0,
                            child: pw.Text(
                              '$x',
                              style: const pw.TextStyle(fontSize: 6.5, color: PdfColors.grey700),
                            ),
                          ),
                      // Left row coordinate labels every 10 stitches
                      for (int y = startY; y <= endY; y++)
                        if (y % 10 == 0 && y > startY)
                          pw.Positioned(
                            left: 0,
                            top: 12 + (y - startY) * cellSize - 3.5,
                            child: pw.Text(
                              '$y',
                              style: const pw.TextStyle(fontSize: 6.5, color: PdfColors.grey700),
                            ),
                          ),
                      // Vector grid & symbols
                      pw.Positioned(
                        left: 20,
                        top: 12,
                        child: pw.CustomPaint(
                          size: PdfPoint(gridW, gridH),
                          painter: (canvas, size) {
                            for (int ry = 0; ry < rows; ry++) {
                              final gy = startY + ry;
                              final pdfY = (rows - 1 - ry) * cellSize;
                              for (int rx = 0; rx < cols; rx++) {
                                final gx = startX + rx;
                                final pdfX = rx * cellSize;
                                final isOverlap = rx < overlapLeft || ry < overlapTop;

                                final idx = pattern.grid[gy * pattern.width + gx];
                                if (idx >= 0 && idx < pattern.palette.length) {
                                  final entry = pattern.palette[idx];
                                  final t = entry.thread;
                                  if (colorCells) {
                                    // Softened tint for clean printed symbol legibility
                                    final r = isOverlap ? (t.r * 0.45 + 239 * 0.55).round() : (t.r * 0.72 + 255 * 0.28).round();
                                    final g = isOverlap ? (t.g * 0.45 + 232 * 0.55).round() : (t.g * 0.72 + 255 * 0.28).round();
                                    final b = isOverlap ? (t.b * 0.45 + 220 * 0.55).round() : (t.b * 0.72 + 255 * 0.28).round();
                                    canvas
                                      ..setFillColor(PdfColor(r / 255.0, g / 255.0, b / 255.0))
                                      ..drawRect(pdfX, pdfY, cellSize, cellSize)
                                      ..fillPath();
                                    final lum = ColorScience.relativeLuminance(r, g, b);
                                    final symColor = lum > 0.36 ? _charcoal : PdfColors.white;
                                    SymbolCatalog.drawOnPdf(
                                      canvas,
                                      x: pdfX,
                                      y: pdfY,
                                      size: cellSize,
                                      symbolId: entry.symbolId,
                                      color: symColor,
                                    );
                                  } else {
                                    if (isOverlap) {
                                      canvas
                                        ..setFillColor(_overlapShade)
                                        ..drawRect(pdfX, pdfY, cellSize, cellSize)
                                        ..fillPath();
                                    }
                                    SymbolCatalog.drawOnPdf(
                                      canvas,
                                      x: pdfX,
                                      y: pdfY,
                                      size: cellSize,
                                      symbolId: entry.symbolId,
                                      color: _charcoal,
                                    );
                                  }
                                } else if (isOverlap) {
                                  canvas
                                    ..setFillColor(_overlapShade)
                                    ..drawRect(pdfX, pdfY, cellSize, cellSize)
                                    ..fillPath();
                                }
                              }
                            }

                            // Minor grid lines
                            canvas
                              ..setStrokeColor(PdfColors.grey400)
                              ..setLineWidth(0.3);
                            for (int rx = 0; rx <= cols; rx++) {
                              final gx = startX + rx;
                              if (gx % 10 == 0) continue;
                              canvas
                                ..moveTo(rx * cellSize, 0)
                                ..lineTo(rx * cellSize, gridH)
                                ..strokePath();
                            }
                            for (int ry = 0; ry <= rows; ry++) {
                              final gy = startY + ry;
                              if (gy % 10 == 0) continue;
                              final pyPos = (rows - ry) * cellSize;
                              canvas
                                ..moveTo(0, pyPos)
                                ..lineTo(gridW, pyPos)
                                ..strokePath();
                            }

                            // Bold 10x10 major grid lines + outer border
                            canvas
                              ..setStrokeColor(_charcoal)
                              ..setLineWidth(1.0);
                            for (int rx = 0; rx <= cols; rx++) {
                              final gx = startX + rx;
                              if (gx % 10 == 0 || rx == 0 || rx == cols) {
                                canvas
                                  ..moveTo(rx * cellSize, 0)
                                  ..lineTo(rx * cellSize, gridH)
                                  ..strokePath();
                              }
                            }
                            for (int ry = 0; ry <= rows; ry++) {
                              final gy = startY + ry;
                              if (gy % 10 == 0 || ry == 0 || ry == rows) {
                                final pyPos = (rows - ry) * cellSize;
                                canvas
                                  ..moveTo(0, pyPos)
                                  ..lineTo(gridW, pyPos)
                                  ..strokePath();
                              }
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (isSampleOnly)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 6),
            child: pw.Text(
              'Page-1 Sample Export - Unlock full multi-page PDF in ${AppBrand.displayName} for all $totalChartPages pages.',
              style: pw.TextStyle(fontSize: 8.5, color: _terracotta, fontWeight: pw.FontWeight.bold),
            ),
          ),
      ],
    );
  }

  static pw.Widget _buildLegendPage({
    required CrossStitchPattern pattern,
    required List<SkeinRequirement> slice,
    required int legendPage,
    required int legendPageCount,
    required int totalSkeins,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              '${pattern.brand.displayName} Thread Legend & Shopping List',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: _charcoal),
            ),
            pw.Text(
              'Page $legendPage/$legendPageCount  |  $totalSkeins skeins total (${pattern.fabricCount.label})',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          color: _linenBg,
          child: pw.Row(
            children: [
              pw.SizedBox(width: 28, child: pw.Text('Sym', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold))),
              pw.SizedBox(width: 28, child: pw.Text('Hex', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold))),
              pw.SizedBox(width: 56, child: pw.Text('Code', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold))),
              pw.Expanded(child: pw.Text('Thread Name', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold))),
              pw.SizedBox(width: 60, child: pw.Text('Stitches', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold))),
              pw.SizedBox(width: 54, child: pw.Text('Skeins', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold))),
            ],
          ),
        ),
        for (final req in slice)
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 8),
            decoration: const pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(color: _border, width: 0.5)),
            ),
            child: pw.Row(
              children: [
                pw.SizedBox(
                  width: 28,
                  height: 16,
                  child: pw.CustomPaint(
                    size: const PdfPoint(16, 16),
                    painter: (canvas, size) {
                      SymbolCatalog.drawOnPdf(
                        canvas,
                        x: 0,
                        y: 0,
                        size: 16,
                        symbolId: req.entry.symbolId,
                        color: _charcoal,
                      );
                    },
                  ),
                ),
                pw.SizedBox(
                  width: 28,
                  child: pw.Container(
                    width: 14,
                    height: 14,
                    decoration: pw.BoxDecoration(
                      color: PdfColor.fromInt(req.entry.thread.argb),
                      border: pw.Border.all(color: PdfColors.grey500, width: 0.5),
                      borderRadius: pw.BorderRadius.circular(2),
                    ),
                  ),
                ),
                pw.SizedBox(
                  width: 56,
                  child: pw.Text(
                    '${pattern.brand.displayName} ${req.entry.thread.code}',
                    style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: _charcoal),
                  ),
                ),
                pw.Expanded(
                  child: pw.Text(
                    req.entry.thread.name,
                    style: const pw.TextStyle(fontSize: 9, color: _charcoal),
                  ),
                ),
                pw.SizedBox(
                  width: 60,
                  child: pw.Text(
                    '${req.entry.stitchCount}',
                    textAlign: pw.TextAlign.right,
                    style: const pw.TextStyle(fontSize: 9, color: _charcoal),
                  ),
                ),
                pw.SizedBox(
                  width: 54,
                  child: pw.Text(
                    '${req.skeins}',
                    textAlign: pw.TextAlign.right,
                    style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: _sage),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
