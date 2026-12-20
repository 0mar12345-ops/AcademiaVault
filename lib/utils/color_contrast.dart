import 'dart:math' as math;

import 'package:flutter/material.dart';

double _linearize(double c) =>
    c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

/// WCAG relative luminance (0 to 1) of an opaque colour. Alpha is ignored,
/// so a translucent colour should be flattened with [blendOver] first.
double relativeLuminance(Color c) =>
    0.2126 * _linearize(c.r) + 0.7152 * _linearize(c.g) + 0.0722 * _linearize(c.b);

/// WCAG contrast ratio (1 to 21) between two opaque colours.
double contrastRatio(Color a, Color b) {
  final la = relativeLuminance(a);
  final lb = relativeLuminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

/// Flattens [foreground]'s alpha onto an opaque [background], returning the
/// fully opaque colour it actually renders as once composited.
Color blendOver(Color foreground, Color background) {
  final alpha = foreground.a;
  double mix(double fg, double bg) => fg * alpha + bg * (1 - alpha);
  return Color.from(
    alpha: 1.0,
    red: mix(foreground.r, background.r),
    green: mix(foreground.g, background.g),
    blue: mix(foreground.b, background.b),
  );
}
