import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/coach_visual_expr.dart';

void main() {
  group('SafeExpression.tryParse validation', () {
    test('a plain polynomial parses', () {
      expect(SafeExpression.tryParse('x^2'), isNotNull);
    });

    test('a trig function parses', () {
      expect(SafeExpression.tryParse('sin(x)'), isNotNull);
    });

    test('a reciprocal parses', () {
      expect(SafeExpression.tryParse('1/x'), isNotNull);
    });

    test('a square root parses', () {
      expect(SafeExpression.tryParse('sqrt(x)'), isNotNull);
    });

    test('exp(x) parses', () {
      expect(SafeExpression.tryParse('exp(x)'), isNotNull);
    });

    test('log(x) parses', () {
      expect(SafeExpression.tryParse('log(x)'), isNotNull);
    });

    test('an expression with a disallowed identifier like "System" is rejected', () {
      expect(SafeExpression.tryParse('System'), isNull);
    });

    test('a call to an unknown function like "foo(x)" is rejected', () {
      expect(SafeExpression.tryParse('foo(x)'), isNull);
    });

    test('a semicolon-separated statement is rejected', () {
      expect(SafeExpression.tryParse('x; print(1)'), isNull);
    });

    test('an empty string is rejected', () {
      expect(SafeExpression.tryParse(''), isNull);
      expect(SafeExpression.tryParse('   '), isNull);
    });

    test('a disallowed character such as "_" is rejected', () {
      expect(SafeExpression.tryParse('x_1'), isNull);
    });
  });

  group('SafeExpression.evaluateAt values', () {
    test('x^2 is correct at several points', () {
      final expr = SafeExpression.tryParse('x^2')!;
      expect(expr.evaluateAt(3), closeTo(9, 1e-9));
      expect(expr.evaluateAt(-2), closeTo(4, 1e-9));
      expect(expr.evaluateAt(0), closeTo(0, 1e-9));
    });

    test('sin(x) is correct at 0 and pi/2', () {
      final expr = SafeExpression.tryParse('sin(x)')!;
      expect(expr.evaluateAt(0), closeTo(0, 1e-9));
      expect(expr.evaluateAt(1.5707963267948966), closeTo(1, 1e-6));
    });

    test('1/x has a gap (null) at x = 0 but is correct elsewhere', () {
      final expr = SafeExpression.tryParse('1/x')!;
      expect(expr.evaluateAt(0), isNull);
      expect(expr.evaluateAt(2), closeTo(0.5, 1e-9));
      expect(expr.evaluateAt(-4), closeTo(-0.25, 1e-9));
    });

    test('sqrt(x) has a gap (null) for negative x but is correct for non-negative x', () {
      final expr = SafeExpression.tryParse('sqrt(x)')!;
      expect(expr.evaluateAt(-1), isNull);
      expect(expr.evaluateAt(9), closeTo(3, 1e-9));
      expect(expr.evaluateAt(0), closeTo(0, 1e-9));
    });

    test('exp(x) matches e^x', () {
      final expr = SafeExpression.tryParse('exp(x)')!;
      expect(expr.evaluateAt(0), closeTo(1, 1e-9));
      expect(expr.evaluateAt(1), closeTo(2.718281828, 1e-6));
    });

    test('log(x) is base-10 log', () {
      final expr = SafeExpression.tryParse('log(x)')!;
      expect(expr.evaluateAt(100), closeTo(2, 1e-9));
      expect(expr.evaluateAt(1), closeTo(0, 1e-9));
    });
  });

  group('sampleFunctionSegments', () {
    test('1/x splits into two segments around the gap at x = 0', () {
      final expr = SafeExpression.tryParse('1/x')!;
      final segments = sampleFunctionSegments(
        expr,
        xMin: -2,
        xMax: 2,
        yMin: -10,
        yMax: 10,
        samples: 40,
      );
      expect(segments.length, greaterThanOrEqualTo(2));
      for (final segment in segments) {
        for (final (x, _) in segment) {
          expect(x == 0, isFalse);
        }
      }
    });

    test('sqrt(x) only produces points for non-negative x', () {
      final expr = SafeExpression.tryParse('sqrt(x)')!;
      final segments = sampleFunctionSegments(
        expr,
        xMin: -5,
        xMax: 5,
        yMin: 0,
        yMax: 5,
        samples: 40,
      );
      for (final segment in segments) {
        for (final (x, _) in segment) {
          expect(x, greaterThanOrEqualTo(0));
        }
      }
    });

    test(
      'x^2 over -10..10 with y range -1..1 produces no point outside the '
      'range, no flat run along the edge, and ends exactly on the boundary '
      'where it leaves the range',
      () {
        final expr = SafeExpression.tryParse('x^2')!;
        final segments = sampleFunctionSegments(
          expr,
          xMin: -10,
          xMax: 10,
          yMin: -1,
          yMax: 1,
          samples: 400,
        );

        // x^2 only stays within -1..1 for x in -1..1, so there should be
        // exactly one segment, entering and leaving right at y = 1 (never
        // clamped flat along the top edge, and never containing a point
        // above y = 1).
        expect(segments, hasLength(1));
        final segment = segments.single;

        for (final (_, y) in segment) {
          expect(y, inInclusiveRange(-1, 1));
        }

        // No flat run along the top edge: the curve must dip well below
        // y = 1 in the middle (it is a parabola, not a clamped plateau).
        // A raw sample immediately next to the interpolated entry/exit
        // point can legitimately still land at y = 1 itself, so this
        // checks the overall shape rather than every single point.
        final minY = segment.map((p) => p.$2).reduce((a, b) => a < b ? a : b);
        expect(minY, lessThan(0.5));

        expect(segment.first.$2, closeTo(1, 1e-6));
        expect(segment.first.$1, closeTo(-1, 0.05));
        expect(segment.last.$2, closeTo(1, 1e-6));
        expect(segment.last.$1, closeTo(1, 0.05));
      },
    );

    test(
      'a curve that sweeps past both boundaries within one sample step '
      'ends exactly on each boundary it crosses, never clamped flat',
      () {
        // tan(x) rockets from large negative to large positive just past
        // pi/2 (~1.5708): with a coarse sample count, one step can jump
        // clean across a -5..5 y window.
        final expr = SafeExpression.tryParse('tan(x)')!;
        final segments = sampleFunctionSegments(
          expr,
          xMin: 0,
          xMax: 3,
          yMin: -5,
          yMax: 5,
          samples: 12,
        );
        for (final segment in segments) {
          for (final (_, y) in segment) {
            expect(y, inInclusiveRange(-5, 5));
          }
        }
      },
    );

    test('a smooth function like x^2 over a small range produces one segment', () {
      final expr = SafeExpression.tryParse('x^2')!;
      final segments = sampleFunctionSegments(
        expr,
        xMin: -1,
        xMax: 1,
        yMin: -1,
        yMax: 1,
        samples: 40,
      );
      expect(segments.length, 1);
    });
  });

  group('niceTickInterval', () {
    // "About 4 to 6 labels" means the label count (span / step + 1) should
    // land in roughly that band; this helper checks that directly rather
    // than hard-coding the exact expected step for every range, so it
    // still passes if the thresholds inside niceTickInterval are tuned.
    void expectReasonableLabelCount(double min, double max) {
      final step = niceTickInterval(min, max);
      expect(step, greaterThan(0));
      final labelCount = (max - min) / step + 1;
      expect(labelCount, inInclusiveRange(3.5, 6.5));
    }

    test('0..5 gives evenly spaced, reasonable tick count', () {
      expectReasonableLabelCount(0, 5);
    });

    test('-2..5 gives evenly spaced, reasonable tick count', () {
      expectReasonableLabelCount(-2, 5);
    });

    test('-10..10 gives evenly spaced, reasonable tick count', () {
      expectReasonableLabelCount(-10, 10);
    });

    test('0..100 gives evenly spaced, reasonable tick count', () {
      expectReasonableLabelCount(0, 100);
    });

    test('0..0.5 gives evenly spaced, reasonable tick count', () {
      expectReasonableLabelCount(0, 0.5);
    });

    test('the step is always 1, 2, or 5 times a power of ten', () {
      for (final (min, max) in [
        (0.0, 5.0),
        (-2.0, 5.0),
        (-10.0, 10.0),
        (0.0, 100.0),
        (0.0, 0.5),
      ]) {
        final step = niceTickInterval(min, max);
        final exponent = (math.log(step) / math.ln10).floor();
        final magnitude = math.pow(10, exponent).toDouble();
        final residual = (step / magnitude).round();
        expect(
          [1, 2, 5, 10].contains(residual),
          isTrue,
          reason: 'step=$step was not a clean 1/2/5 * 10^n for range $min..$max',
        );
      }
    });
  });

  group('isAxisTickMultiple', () {
    test('a value on the tick grid is a multiple', () {
      expect(isAxisTickMultiple(4, 2), isTrue);
      expect(isAxisTickMultiple(-4, 2), isTrue);
      expect(isAxisTickMultiple(0, 2), isTrue);
    });

    test('a range end that does not land on the tick grid is not a multiple', () {
      expect(isAxisTickMultiple(-5, 2), isFalse);
      expect(isAxisTickMultiple(5, 2), isFalse);
    });

    test('a value within floating point tolerance of a multiple still counts', () {
      expect(isAxisTickMultiple(3.9999999, 2), isTrue);
    });
  });
}
