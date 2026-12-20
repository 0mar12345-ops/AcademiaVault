import 'dart:math' as math;

import 'package:math_expressions/math_expressions.dart';

/// Identifiers the model's `function_graph` expr field is allowed to use:
/// the variable x, and these function names. Any other letter run at all,
/// such as "System" or "foo", is rejected before math_expressions ever
/// sees the string (see [SafeExpression.tryParse]), so this can never
/// execute arbitrary code, only build a plain arithmetic expression tree.
const List<String> allowedExpressionIdentifiers = [
  'x',
  'sin',
  'cos',
  'tan',
  'sqrt',
  'abs',
  'ln',
  'log',
  'exp',
];

final RegExp _letterRun = RegExp(r'[a-zA-Z]+');
final RegExp _allowedOtherChars = RegExp(r'^[0-9.+\-*/^()\s]*$');

/// A validated, side-effect-free expression in the single variable `x`,
/// built from a strict allowlist rather than any kind of eval. See
/// [tryParse] for everything this must pass before it can be constructed.
class SafeExpression {
  final Expression _expr;
  const SafeExpression._(this._expr);

  /// Returns null if [source] contains any identifier outside
  /// [allowedExpressionIdentifiers], any character outside digits, `.`,
  /// whitespace, or `+ - * / ^ ( )`, or does not parse and evaluate as a
  /// well-formed expression in `x`. This never runs [source] as code:
  /// math_expressions only ever builds an [Expression] tree out of the
  /// allowed operators and functions, the same as a calculator.
  static SafeExpression? tryParse(String source) {
    final trimmed = source.trim();
    if (trimmed.isEmpty) return null;

    for (final run in _letterRun.allMatches(trimmed)) {
      if (!allowedExpressionIdentifiers.contains(run.group(0))) return null;
    }
    final withoutLetters = trimmed.replaceAll(_letterRun, '');
    if (!_allowedOtherChars.hasMatch(withoutLetters)) return null;

    try {
      // "log" and "exp" cannot be used directly: this package's built-in
      // "log" keyword takes two arguments (a base and a value), and "exp"
      // is not a keyword at all (only the constant "e", meant for e^x).
      // Both are renamed here to custom single-argument functions
      // registered just below, so the model's one-argument log(x) and
      // exp(x) (exactly what the prompt asks it to write) mean base-10
      // log and e^x, like a calculator's LOG and EXP keys. This textual
      // rename is safe only because every letter run already passed the
      // allowlist above, so "log(" and "exp(" can only ever be the
      // function calls they look like, never part of another identifier.
      final renamed = trimmed
          .replaceAll('log(', '_log10(')
          .replaceAll('exp(', '_exp(');
      final parser = Parser();
      parser.addFunction('_exp', (List<double> a) => math.exp(a[0]));
      parser.addFunction(
        '_log10',
        (List<double> a) => math.log(a[0]) / math.ln10,
      );
      final expr = parser.parse(renamed);

      // Smoke-test with a real value so a syntactically valid but
      // malformed expression (for example a function given the wrong
      // number of arguments) fails here, at validation time, rather than
      // as an uncaught exception later while sampling.
      final context = ContextModel();
      context.bindVariable(Variable('x'), Number(1));
      final value = expr.evaluate(EvaluationType.REAL, context);
      if (value is! num) return null;

      return SafeExpression._(expr);
    } catch (_) {
      return null;
    }
  }

  /// Evaluates this expression at [x]. Returns null for anything that is
  /// not a finite real number (for example `1/x` at `x = 0`, or `sqrt(x)`
  /// for a negative `x`), so the caller can treat it as a gap in the
  /// plotted line rather than a false connection or a crash.
  double? evaluateAt(double x) {
    try {
      final context = ContextModel();
      context.bindVariable(Variable('x'), Number(x));
      final value = _expr.evaluate(EvaluationType.REAL, context);
      if (value is! num) return null;
      final d = value.toDouble();
      if (!d.isFinite) return null;
      return d;
    } catch (_) {
      return null;
    }
  }
}

/// Samples [expr] at [samples] + 1 evenly spaced points across
/// `xMin..xMax`, split into separate segments at every gap: a point where
/// [SafeExpression.evaluateAt] returns null, a jump between consecutive
/// samples bigger than the full `yMax - yMin` range (the signature of an
/// asymptote, which must never be drawn as a false vertical line), or the
/// curve leaving `yMin..yMax` entirely. Every returned point lies inside
/// `yMin..yMax` (inclusive): a sample outside that range is never
/// included, and a segment that leaves the range ends exactly on the
/// boundary it crossed (found by linearly interpolating between the last
/// inside sample and the first outside one), never clamped to a flat
/// line along the edge. A segment of fewer than 2 points is dropped,
/// since a single point cannot draw a line.
List<List<(double, double)>> sampleFunctionSegments(
  SafeExpression expr, {
  required double xMin,
  required double xMax,
  required double yMin,
  required double yMax,
  int samples = 200,
}) {
  final yRange = yMax - yMin;
  final segments = <List<(double, double)>>[];
  List<(double, double)>? current;
  double? lastX;
  double? lastRaw;

  bool inRange(double y) => y >= yMin && y <= yMax;

  // The x where the line from (lastX, lastRaw) to (x, raw) crosses y =
  // boundary, by similar triangles. Only ever called with lastRaw and raw
  // on opposite sides of boundary, so the denominator is never zero.
  double crossingX(double lastX, double lastRaw, double x, double raw, double boundary) {
    final t = (boundary - lastRaw) / (raw - lastRaw);
    return lastX + t * (x - lastX);
  }

  for (var i = 0; i <= samples; i++) {
    final x = xMin + (xMax - xMin) * i / samples;
    final raw = expr.evaluateAt(x);
    if (raw == null) {
      current = null;
      lastX = null;
      lastRaw = null;
      continue;
    }

    var hadPrev = lastRaw != null;
    if (hadPrev && (raw - lastRaw).abs() > yRange) {
      // Asymptote-sized jump: break the line, do not interpolate across it.
      current = null;
      hadPrev = false;
    }

    final curIn = inRange(raw);
    if (hadPrev) {
      final px = lastX!;
      final pr = lastRaw!;
      final prevIn = inRange(pr);
      if (prevIn && curIn) {
        current!.add((x, raw));
      } else if (prevIn && !curIn) {
        final boundary = raw > yMax ? yMax : yMin;
        current!.add((crossingX(px, pr, x, raw, boundary), boundary));
        current = null;
      } else if (!prevIn && curIn) {
        final boundary = pr > yMax ? yMax : yMin;
        current = [(crossingX(px, pr, x, raw, boundary), boundary)];
        segments.add(current);
        current.add((x, raw));
      } else if ((pr > yMax && raw > yMax) || (pr < yMin && raw < yMin)) {
        // Both samples are outside on the same side: the curve never
        // entered the visible range in between, nothing to draw.
      } else {
        // Both samples are outside, on opposite sides: the curve swept
        // straight through the whole visible range within one sample
        // step. Draw the short chord between where it crossed each
        // boundary, in x order, then close the segment (the next sample
        // is outside again, same as this one).
        final hi = crossingX(px, pr, x, raw, yMax);
        final lo = crossingX(px, pr, x, raw, yMin);
        current = hi <= lo ? [(hi, yMax), (lo, yMin)] : [(lo, yMin), (hi, yMax)];
        segments.add(current);
        current = null;
      }
    } else if (curIn) {
      current = [(x, raw)];
      segments.add(current);
    } else {
      current = null;
    }

    lastX = x;
    lastRaw = raw;
  }

  return segments.where((s) => s.length > 1).toList();
}

/// Chooses a "nice" axis tick interval (1, 2, or 5 times a power of ten)
/// for the span `max - min`, aiming for roughly [targetTicks] labels so a
/// chart never ends up with uneven spacing like 5, 4, 2, 0, -2. Standard
/// "nice numbers" axis algorithm. Returns 1 for a zero or negative span,
/// since that is already invalid input the caller should never reach.
double niceTickInterval(double min, double max, {int targetTicks = 5}) {
  final span = max - min;
  if (span <= 0) return 1;

  final rawStep = span / targetTicks;
  final magnitude = math.pow(10, (math.log(rawStep) / math.ln10).floor())
      .toDouble();
  final residual = rawStep / magnitude;

  double niceResidual;
  if (residual > 5) {
    niceResidual = 10;
  } else if (residual > 2) {
    niceResidual = 5;
  } else if (residual > 1) {
    niceResidual = 2;
  } else {
    niceResidual = 1;
  }

  return niceResidual * magnitude;
}

/// Whether [value] is a multiple of [interval], within floating-point
/// tolerance. fl_chart always offers a label at both ends of the axis in
/// addition to its evenly spaced ticks, even when an end does not land on
/// the tick grid (for example -1, 0, 2, 4, 5 for an interval of 2); a
/// chart's `getTitlesWidget` callback uses this to hide those extra
/// range-end labels and show only the evenly spaced ones.
bool isAxisTickMultiple(double value, double interval) {
  if (interval <= 0) return true;
  final ratio = value / interval;
  return (ratio - ratio.roundToDouble()).abs() < 1e-6;
}

/// Formats a number for an axis label or tick: no trailing ".0" for a
/// whole number, and at most 1 decimal place otherwise.
String formatAxisNumber(double v) {
  if (v == v.roundToDouble()) return v.toInt().toString();
  return v.toStringAsFixed(1);
}
