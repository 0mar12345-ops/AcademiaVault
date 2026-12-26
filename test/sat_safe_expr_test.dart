import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/sat_safe_expr.dart';

void main() {
  group('SatSafeExpression.tryParse / evaluateAt', () {
    test('evaluates a linear expression', () {
      final expr = SatSafeExpression.tryParse('2*x+1');
      expect(expr, isNotNull);
      expect(expr!.evaluateAt(3), 7);
    });

    test('evaluates a quadratic expression', () {
      final expr = SatSafeExpression.tryParse('x**2-4*x+3');
      expect(expr, isNotNull);
      expect(expr!.evaluateAt(0), 3);
      expect(expr.evaluateAt(2), -1);
    });

    test('respects parentheses and unary minus', () {
      final expr = SatSafeExpression.tryParse('-(x-2)**2+5');
      expect(expr, isNotNull);
      expect(expr!.evaluateAt(2), 5);
      expect(expr.evaluateAt(0), 1);
    });

    test('handles division', () {
      final expr = SatSafeExpression.tryParse('x/2-3');
      expect(expr, isNotNull);
      expect(expr!.evaluateAt(10), 2);
    });

    test('rejects an unknown identifier', () {
      expect(SatSafeExpression.tryParse('sin(x)'), isNull);
      expect(SatSafeExpression.tryParse('2*y+1'), isNull);
    });

    test('rejects malformed syntax', () {
      expect(SatSafeExpression.tryParse('2*x+'), isNull);
      expect(SatSafeExpression.tryParse('(2*x+1'), isNull);
      expect(SatSafeExpression.tryParse(''), isNull);
    });

    test('returns null for a result that is not finite', () {
      final expr = SatSafeExpression.tryParse('1/x');
      expect(expr, isNotNull);
      expect(expr!.evaluateAt(0), isNull);
    });

    test('allows extra variables for an explorer curve', () {
      final expr = SatSafeExpression.tryParse(
        'm*x+b',
        allowedVariables: {'x', 'm', 'b'},
      );
      expect(expr, isNotNull);
      expect(expr!.evaluate({'x': 2, 'm': 3, 'b': -1}), 5);
    });
  });
}
