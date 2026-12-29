import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:pdf/pdf.dart';

/// 64 distinct, high-contrast, color-blind-friendly geometric vector symbols.
/// Shared between Flutter CustomPainter (on-screen tracker) and PDF vector exporter
/// so on-screen and printed charts always match with zero missing glyphs.
class SymbolCatalog {
  SymbolCatalog._();

  static const int totalSymbols = 64;

  /// Draws symbol [symbolId] (0..63) centered inside a Flutter Canvas cell rect.
  static void drawOnCanvas(
    ui.Canvas canvas,
    ui.Rect cell,
    int symbolId,
    ui.Color color,
  ) {
    final id = symbolId % totalSymbols;
    final strokeWidth = (cell.shortestSide * 0.105).clamp(0.8, 2.4);
    final stroke = ui.Paint()
      ..color = color
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = ui.StrokeCap.round
      ..strokeJoin = ui.StrokeJoin.round;
    final fill = ui.Paint()
      ..color = color
      ..style = ui.PaintingStyle.fill;

    final pad = cell.shortestSide * 0.21;
    final r = ui.Rect.fromLTRB(
      cell.left + pad,
      cell.top + pad,
      cell.right - pad,
      cell.bottom - pad,
    );
    final cx = r.center.dx;
    final cy = r.center.dy;
    final rad = r.shortestSide * 0.5;

    final shapeGroup = id % 16;
    final variant = id ~/ 16; // 0: outline, 1: filled, 2: inner dot/cross, 3: double/rotated

    void drawPoly(List<ui.Offset> pts, {bool filled = false}) {
      final path = ui.Path()..addPolygon(pts, true);
      canvas.drawPath(path, filled ? fill : stroke);
    }

    switch (shapeGroup) {
      case 0: // Circle
        canvas.drawCircle(ui.Offset(cx, cy), rad, variant == 1 ? fill : stroke);
        if (variant == 2) canvas.drawCircle(ui.Offset(cx, cy), rad * 0.35, fill);
        if (variant == 3) canvas.drawCircle(ui.Offset(cx, cy), rad * 0.55, stroke);
      case 1: // Square
        canvas.drawRect(r, variant == 1 ? fill : stroke);
        if (variant == 2) canvas.drawCircle(ui.Offset(cx, cy), rad * 0.32, fill);
        if (variant == 3) canvas.drawRect(r.deflate(rad * 0.38), stroke);
      case 2: // Up Triangle
        drawPoly([
          ui.Offset(cx, r.top),
          ui.Offset(r.right, r.bottom),
          ui.Offset(r.left, r.bottom),
        ], filled: variant == 1);
        if (variant == 2) canvas.drawCircle(ui.Offset(cx, cy + rad * 0.2), rad * 0.25, fill);
        if (variant == 3) canvas.drawLine(ui.Offset(cx, r.top), ui.Offset(cx, r.bottom), stroke);
      case 3: // Down Triangle
        drawPoly([
          ui.Offset(r.left, r.top),
          ui.Offset(r.right, r.top),
          ui.Offset(cx, r.bottom),
        ], filled: variant == 1);
        if (variant == 2) canvas.drawCircle(ui.Offset(cx, cy - rad * 0.2), rad * 0.25, fill);
        if (variant == 3) canvas.drawLine(ui.Offset(cx, r.top), ui.Offset(cx, r.bottom), stroke);
      case 4: // Diamond
        drawPoly([
          ui.Offset(cx, r.top),
          ui.Offset(r.right, cy),
          ui.Offset(cx, r.bottom),
          ui.Offset(r.left, cy),
        ], filled: variant == 1);
        if (variant == 2) canvas.drawCircle(ui.Offset(cx, cy), rad * 0.28, fill);
        if (variant == 3) {
          canvas.drawLine(ui.Offset(cx, r.top), ui.Offset(cx, r.bottom), stroke);
          canvas.drawLine(ui.Offset(r.left, cy), ui.Offset(r.right, cy), stroke);
        }
      case 5: // Plus / Cross
        canvas.drawLine(ui.Offset(cx, r.top), ui.Offset(cx, r.bottom), stroke);
        canvas.drawLine(ui.Offset(r.left, cy), ui.Offset(r.right, cy), stroke);
        if (variant == 1) canvas.drawCircle(ui.Offset(cx, cy), rad * 0.35, fill);
        if (variant == 2) canvas.drawRect(r, stroke);
        if (variant == 3) {
          canvas.drawLine(r.topLeft, r.bottomRight, stroke);
          canvas.drawLine(r.topRight, r.bottomLeft, stroke);
        }
      case 6: // X mark
        canvas.drawLine(r.topLeft, r.bottomRight, stroke);
        canvas.drawLine(r.topRight, r.bottomLeft, stroke);
        if (variant == 1) canvas.drawCircle(ui.Offset(cx, cy), rad * 0.35, fill);
        if (variant == 2) canvas.drawCircle(ui.Offset(cx, cy), rad, stroke);
        if (variant == 3) canvas.drawRect(r, stroke);
      case 7: // Left Triangle
        drawPoly([
          ui.Offset(r.left, cy),
          ui.Offset(r.right, r.top),
          ui.Offset(r.right, r.bottom),
        ], filled: variant == 1);
        if (variant == 2) canvas.drawCircle(ui.Offset(cx + rad * 0.2, cy), rad * 0.24, fill);
        if (variant == 3) canvas.drawLine(ui.Offset(r.left, cy), ui.Offset(r.right, cy), stroke);
      case 8: // Right Triangle
        drawPoly([
          ui.Offset(r.right, cy),
          ui.Offset(r.left, r.top),
          ui.Offset(r.left, r.bottom),
        ], filled: variant == 1);
        if (variant == 2) canvas.drawCircle(ui.Offset(cx - rad * 0.2, cy), rad * 0.24, fill);
        if (variant == 3) canvas.drawLine(ui.Offset(r.left, cy), ui.Offset(r.right, cy), stroke);
      case 9: // Horizontal bars
        canvas.drawLine(ui.Offset(r.left, cy - rad * 0.45), ui.Offset(r.right, cy - rad * 0.45), stroke);
        canvas.drawLine(ui.Offset(r.left, cy + rad * 0.45), ui.Offset(r.right, cy + rad * 0.45), stroke);
        if (variant >= 1) canvas.drawLine(ui.Offset(r.left, cy), ui.Offset(r.right, cy), stroke);
        if (variant == 2) canvas.drawLine(ui.Offset(cx, r.top), ui.Offset(cx, r.bottom), stroke);
        if (variant == 3) canvas.drawRect(r, stroke);
      case 10: // Vertical bars
        canvas.drawLine(ui.Offset(cx - rad * 0.45, r.top), ui.Offset(cx - rad * 0.45, r.bottom), stroke);
        canvas.drawLine(ui.Offset(cx + rad * 0.45, r.top), ui.Offset(cx + rad * 0.45, r.bottom), stroke);
        if (variant >= 1) canvas.drawLine(ui.Offset(cx, r.top), ui.Offset(cx, r.bottom), stroke);
        if (variant == 2) canvas.drawLine(ui.Offset(r.left, cy), ui.Offset(r.right, cy), stroke);
        if (variant == 3) canvas.drawRect(r, stroke);
      case 11: // Hexagon
        final hex = List<ui.Offset>.generate(6, (i) {
          final ang = (i * 60.0 - 90.0) * math.pi / 180.0;
          return ui.Offset(cx + rad * math.cos(ang), cy + rad * math.sin(ang));
        });
        drawPoly(hex, filled: variant == 1);
        if (variant == 2) canvas.drawCircle(ui.Offset(cx, cy), rad * 0.3, fill);
        if (variant == 3) canvas.drawLine(hex[0], hex[3], stroke);
      case 12: // Hourglass
        drawPoly([r.topLeft, r.topRight, r.bottomLeft, r.bottomRight], filled: variant == 1);
        if (variant == 2) canvas.drawCircle(ui.Offset(cx, cy), rad * 0.28, fill);
        if (variant == 3) canvas.drawLine(ui.Offset(r.left, cy), ui.Offset(r.right, cy), stroke);
      case 13: // Bowtie
        drawPoly([r.topLeft, r.bottomLeft, r.topRight, r.bottomRight], filled: variant == 1);
        if (variant == 2) canvas.drawCircle(ui.Offset(cx, cy), rad * 0.28, fill);
        if (variant == 3) canvas.drawLine(ui.Offset(cx, r.top), ui.Offset(cx, r.bottom), stroke);
      case 14: // Diagonal slash / backslash
        if (variant == 0 || variant == 2) {
          canvas.drawLine(r.bottomLeft, r.topRight, stroke);
          if (variant == 2) {
            canvas.drawCircle(r.topLeft + ui.Offset(rad * 0.3, rad * 0.3), rad * 0.22, fill);
            canvas.drawCircle(r.bottomRight - ui.Offset(rad * 0.3, rad * 0.3), rad * 0.22, fill);
          }
        } else {
          canvas.drawLine(r.topLeft, r.bottomRight, stroke);
          if (variant == 3) {
            canvas.drawCircle(r.topRight + ui.Offset(-rad * 0.3, rad * 0.3), rad * 0.22, fill);
            canvas.drawCircle(r.bottomLeft + ui.Offset(rad * 0.3, -rad * 0.3), rad * 0.22, fill);
          }
        }
      case 15: // Chevron / Star
      default:
        final pts = [
          ui.Offset(r.left, cy + rad * 0.3),
          ui.Offset(cx, r.top),
          ui.Offset(r.right, cy + rad * 0.3),
        ];
        final path = ui.Path()
          ..moveTo(pts[0].dx, pts[0].dy)
          ..lineTo(pts[1].dx, pts[1].dy)
          ..lineTo(pts[2].dx, pts[2].dy);
        canvas.drawPath(path, stroke);
        if (variant >= 1) {
          final p2 = ui.Path()
            ..moveTo(r.left, cy - rad * 0.3)
            ..lineTo(cx, r.bottom)
            ..lineTo(r.right, cy - rad * 0.3);
          canvas.drawPath(p2, stroke);
        }
        if (variant == 2) canvas.drawCircle(ui.Offset(cx, cy), rad * 0.28, fill);
        if (variant == 3) canvas.drawRect(r, stroke);
    }
  }

  /// Draws the matching symbol directly onto a PDF vector PdfGraphics canvas.
  /// Coordinates (x, y) are bottom-left of the cell in PDF space.
  static void drawOnPdf(
    PdfGraphics canvas, {
    required double x,
    required double y,
    required double size,
    required int symbolId,
    required PdfColor color,
  }) {
    final id = symbolId % totalSymbols;
    final pad = size * 0.20;
    final left = x + pad;
    final bottom = y + pad;
    final right = x + size - pad;
    final top = y + size - pad;
    final cx = x + size * 0.5;
    final cy = y + size * 0.5;
    final rad = (size - 2 * pad) * 0.5;

    canvas
      ..saveContext()
      ..setStrokeColor(color)
      ..setFillColor(color)
      ..setLineWidth((size * 0.095).clamp(0.45, 1.3))
      ..setLineCap(PdfLineCap.round)
      ..setLineJoin(PdfLineJoin.round);

    final shapeGroup = id % 16;
    final variant = id ~/ 16;

    void poly(List<(double, double)> pts, {bool filled = false}) {
      if (pts.isEmpty) return;
      canvas.moveTo(pts.first.$1, pts.first.$2);
      for (int i = 1; i < pts.length; i++) {
        canvas.lineTo(pts[i].$1, pts[i].$2);
      }
      canvas.closePath();
      if (filled) {
        canvas.fillPath();
      } else {
        canvas.strokePath();
      }
    }

    void line(double x1, double y1, double x2, double y2) {
      canvas
        ..moveTo(x1, y1)
        ..lineTo(x2, y2)
        ..strokePath();
    }

    void circle(double ccx, double ccy, double r, {bool filled = false}) {
      canvas.drawEllipse(ccx, ccy, r, r);
      if (filled) {
        canvas.fillPath();
      } else {
        canvas.strokePath();
      }
    }

    void rect(double l, double b, double w, double h, {bool filled = false}) {
      canvas.drawRect(l, b, w, h);
      if (filled) {
        canvas.fillPath();
      } else {
        canvas.strokePath();
      }
    }

    final w = right - left;
    final h = top - bottom;

    switch (shapeGroup) {
      case 0:
        circle(cx, cy, rad, filled: variant == 1);
        if (variant == 2) circle(cx, cy, rad * 0.35, filled: true);
        if (variant == 3) circle(cx, cy, rad * 0.55);
      case 1:
        rect(left, bottom, w, h, filled: variant == 1);
        if (variant == 2) circle(cx, cy, rad * 0.32, filled: true);
        if (variant == 3) rect(left + rad * 0.35, bottom + rad * 0.35, w - rad * 0.7, h - rad * 0.7);
      case 2:
        poly([(cx, top), (right, bottom), (left, bottom)], filled: variant == 1);
        if (variant == 2) circle(cx, cy - rad * 0.2, rad * 0.25, filled: true);
        if (variant == 3) line(cx, top, cx, bottom);
      case 3:
        poly([(left, top), (right, top), (cx, bottom)], filled: variant == 1);
        if (variant == 2) circle(cx, cy + rad * 0.2, rad * 0.25, filled: true);
        if (variant == 3) line(cx, top, cx, bottom);
      case 4:
        poly([(cx, top), (right, cy), (cx, bottom), (left, cy)], filled: variant == 1);
        if (variant == 2) circle(cx, cy, rad * 0.28, filled: true);
        if (variant == 3) {
          line(cx, top, cx, bottom);
          line(left, cy, right, cy);
        }
      case 5:
        line(cx, top, cx, bottom);
        line(left, cy, right, cy);
        if (variant == 1) circle(cx, cy, rad * 0.35, filled: true);
        if (variant == 2) rect(left, bottom, w, h);
        if (variant == 3) {
          line(left, top, right, bottom);
          line(right, top, left, bottom);
        }
      case 6:
        line(left, top, right, bottom);
        line(right, top, left, bottom);
        if (variant == 1) circle(cx, cy, rad * 0.35, filled: true);
        if (variant == 2) circle(cx, cy, rad);
        if (variant == 3) rect(left, bottom, w, h);
      case 7:
        poly([(left, cy), (right, top), (right, bottom)], filled: variant == 1);
        if (variant == 2) circle(cx + rad * 0.2, cy, rad * 0.24, filled: true);
        if (variant == 3) line(left, cy, right, cy);
      case 8:
        poly([(right, cy), (left, top), (left, bottom)], filled: variant == 1);
        if (variant == 2) circle(cx - rad * 0.2, cy, rad * 0.24, filled: true);
        if (variant == 3) line(left, cy, right, cy);
      case 9:
        line(left, cy + rad * 0.45, right, cy + rad * 0.45);
        line(left, cy - rad * 0.45, right, cy - rad * 0.45);
        if (variant >= 1) line(left, cy, right, cy);
        if (variant == 2) line(cx, top, cx, bottom);
        if (variant == 3) rect(left, bottom, w, h);
      case 10:
        line(cx - rad * 0.45, top, cx - rad * 0.45, bottom);
        line(cx + rad * 0.45, top, cx + rad * 0.45, bottom);
        if (variant >= 1) line(cx, top, cx, bottom);
        if (variant == 2) line(left, cy, right, cy);
        if (variant == 3) rect(left, bottom, w, h);
      case 11:
        final hex = List<(double, double)>.generate(6, (i) {
          final ang = (i * 60.0 + 90.0) * math.pi / 180.0;
          return (cx + rad * math.cos(ang), cy + rad * math.sin(ang));
        });
        poly(hex, filled: variant == 1);
        if (variant == 2) circle(cx, cy, rad * 0.3, filled: true);
        if (variant == 3) line(hex[0].$1, hex[0].$2, hex[3].$1, hex[3].$2);
      case 12:
        poly([(left, top), (right, top), (left, bottom), (right, bottom)], filled: variant == 1);
        if (variant == 2) circle(cx, cy, rad * 0.28, filled: true);
        if (variant == 3) line(left, cy, right, cy);
      case 13:
        poly([(left, top), (left, bottom), (right, top), (right, bottom)], filled: variant == 1);
        if (variant == 2) circle(cx, cy, rad * 0.28, filled: true);
        if (variant == 3) line(cx, top, cx, bottom);
      case 14:
        if (variant == 0 || variant == 2) {
          line(left, bottom, right, top);
          if (variant == 2) {
            circle(left + rad * 0.3, top - rad * 0.3, rad * 0.22, filled: true);
            circle(right - rad * 0.3, bottom + rad * 0.3, rad * 0.22, filled: true);
          }
        } else {
          line(left, top, right, bottom);
          if (variant == 3) {
            circle(right - rad * 0.3, top - rad * 0.3, rad * 0.22, filled: true);
            circle(left + rad * 0.3, bottom + rad * 0.3, rad * 0.22, filled: true);
          }
        }
      case 15:
      default:
        line(left, cy - rad * 0.3, cx, top);
        line(cx, top, right, cy - rad * 0.3);
        if (variant >= 1) {
          line(left, cy + rad * 0.3, cx, bottom);
          line(cx, bottom, right, cy + rad * 0.3);
        }
        if (variant == 2) circle(cx, cy, rad * 0.28, filled: true);
        if (variant == 3) rect(left, bottom, w, h);
    }

    canvas.restoreContext();
  }
}
