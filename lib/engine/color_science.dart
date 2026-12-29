import 'dart:math' as math;

import '../models/pattern_models.dart';

/// Deterministic sRGB -> linear RGB -> CIE XYZ (D65) -> CIELAB -> CIEDE2000.
class ColorScience {
  ColorScience._();

  static const double _xn = 95.047;
  static const double _yn = 100.000;
  static const double _zn = 108.883;

  static double _srgbToLinear(int channel) {
    final c = channel / 255.0;
    if (c <= 0.04045) {
      return c / 12.92;
    }
    return math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  static double _labF(double t) {
    const delta = 6.0 / 29.0;
    const delta3 = delta * delta * delta;
    if (t > delta3) {
      return math.pow(t, 1.0 / 3.0).toDouble();
    }
    return t / (3.0 * delta * delta) + (4.0 / 29.0);
  }

  /// Converts sRGB (0..255) to CIE L*a*b* under D65 standard illuminant.
  static LabColor rgbToLab(int r, int g, int b) {
    final rl = _srgbToLinear(r);
    final gl = _srgbToLinear(g);
    final bl = _srgbToLinear(b);

    // sRGB to XYZ (D65) scaled to Yn = 100
    final x = (rl * 0.4124564 + gl * 0.3575761 + bl * 0.1804375) * 100.0;
    final y = (rl * 0.2126729 + gl * 0.7151522 + bl * 0.0721750) * 100.0;
    final z = (rl * 0.0193339 + gl * 0.1191920 + bl * 0.9503041) * 100.0;

    final fx = _labF(x / _xn);
    final fy = _labF(y / _yn);
    final fz = _labF(z / _zn);

    final l = 116.0 * fy - 16.0;
    final a = 500.0 * (fx - fy);
    final bVal = 200.0 * (fy - fz);
    return LabColor(l, a, bVal);
  }

  /// Computes the Sharma et al. (2005) CIEDE2000 color difference between two Lab colors.
  static double deltaE2000(LabColor c1, LabColor c2) {
    const kL = 1.0;
    const kC = 1.0;
    const kH = 1.0;
    const radToDeg = 180.0 / math.pi;
    const degToRad = math.pi / 180.0;
    const pow25To7 = 6103515625.0; // 25^7

    final c1Mag = math.sqrt(c1.a * c1.a + c1.b * c1.b);
    final c2Mag = math.sqrt(c2.a * c2.a + c2.b * c2.b);
    final cBar = 0.5 * (c1Mag + c2Mag);
    final cBar7 = math.pow(cBar, 7).toDouble();
    final g = 0.5 * (1.0 - math.sqrt(cBar7 / (cBar7 + pow25To7)));

    final a1Prime = (1.0 + g) * c1.a;
    final a2Prime = (1.0 + g) * c2.a;
    final c1Prime = math.sqrt(a1Prime * a1Prime + c1.b * c1.b);
    final c2Prime = math.sqrt(a2Prime * a2Prime + c2.b * c2.b);

    double h1Prime = 0.0;
    if (c1.b != 0.0 || a1Prime != 0.0) {
      h1Prime = math.atan2(c1.b, a1Prime) * radToDeg;
      if (h1Prime < 0.0) h1Prime += 360.0;
    }

    double h2Prime = 0.0;
    if (c2.b != 0.0 || a2Prime != 0.0) {
      h2Prime = math.atan2(c2.b, a2Prime) * radToDeg;
      if (h2Prime < 0.0) h2Prime += 360.0;
    }

    final dLPrime = c2.l - c1.l;
    final dCPrime = c2Prime - c1Prime;

    double dhPrime = 0.0;
    final cProd = c1Prime * c2Prime;
    if (cProd != 0.0) {
      final diff = h2Prime - h1Prime;
      if (diff.abs() <= 180.0) {
        dhPrime = diff;
      } else if (diff > 180.0) {
        dhPrime = diff - 360.0;
      } else {
        dhPrime = diff + 360.0;
      }
    }

    final dHPrime = 2.0 * math.sqrt(cProd) * math.sin(0.5 * dhPrime * degToRad);

    final lBarPrime = 0.5 * (c1.l + c2.l);
    final cBarPrime = 0.5 * (c1Prime + c2Prime);

    double hBarPrime;
    if (cProd == 0.0) {
      hBarPrime = h1Prime + h2Prime;
    } else if ((h1Prime - h2Prime).abs() <= 180.0) {
      hBarPrime = 0.5 * (h1Prime + h2Prime);
    } else if (h1Prime + h2Prime < 360.0) {
      hBarPrime = 0.5 * (h1Prime + h2Prime + 360.0);
    } else {
      hBarPrime = 0.5 * (h1Prime + h2Prime - 360.0);
    }

    final t = 1.0 -
        0.17 * math.cos((hBarPrime - 30.0) * degToRad) +
        0.24 * math.cos((2.0 * hBarPrime) * degToRad) +
        0.32 * math.cos((3.0 * hBarPrime + 6.0) * degToRad) -
        0.20 * math.cos((4.0 * hBarPrime - 63.0) * degToRad);

    final dTheta = 30.0 * math.exp(-math.pow((hBarPrime - 275.0) / 25.0, 2));
    final cBarPrime7 = math.pow(cBarPrime, 7).toDouble();
    final rC = 2.0 * math.sqrt(cBarPrime7 / (cBarPrime7 + pow25To7));

    final lBarMinus50Sq = (lBarPrime - 50.0) * (lBarPrime - 50.0);
    final sL = 1.0 + (0.015 * lBarMinus50Sq) / math.sqrt(20.0 + lBarMinus50Sq);
    final sC = 1.0 + 0.045 * cBarPrime;
    final sH = 1.0 + 0.015 * cBarPrime * t;
    final rT = -math.sin(2.0 * dTheta * degToRad) * rC;

    final lTerm = dLPrime / (kL * sL);
    final cTerm = dCPrime / (kC * sC);
    final hTerm = dHPrime / (kH * sH);

    final val = lTerm * lTerm + cTerm * cTerm + hTerm * hTerm + rT * cTerm * hTerm;
    return val <= 0.0 ? 0.0 : math.sqrt(val);
  }

  /// Fast Euclidean squared distance in Lab for pre-filtering, followed by exact CIEDE2000.
  static ThreadColor findNearestThread(LabColor target, List<ThreadColor> palette) {
    ThreadColor best = palette.first;
    double bestDe = double.infinity;
    for (final thread in palette) {
      final de = deltaE2000(target, thread.lab);
      if (de < bestDe) {
        bestDe = de;
        best = thread;
      }
    }
    return best;
  }

  /// Relative luminance (0..1) for choosing crisp dark vs light foreground symbols.
  static double relativeLuminance(int r, int g, int b) {
    return 0.2126 * _srgbToLinear(r) +
        0.7152 * _srgbToLinear(g) +
        0.0722 * _srgbToLinear(b);
  }
}
