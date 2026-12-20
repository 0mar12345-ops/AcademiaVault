import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/chem_formula.dart';

void main() {
  group('formulaToLatex', () {
    test('a plain hydrocarbon chain subscripts every digit after a letter', () {
      expect(
        formulaToLatex('CH3CH2CH2Br'),
        '\\mathrm{CH_{3}CH_{2}CH_{2}Br}',
      );
    });

    test('a single-charge cation superscripts the charge', () {
      expect(formulaToLatex('Na^+'), '\\mathrm{Na^{+}}');
    });

    test('a polyatomic anion subscripts the count and superscripts the charge', () {
      expect(formulaToLatex('SO4^2-'), '\\mathrm{SO_{4}^{2-}}');
    });

    test('a parenthesised group subscripts the count after the closing paren', () {
      expect(formulaToLatex('Ca(OH)2'), '\\mathrm{Ca(OH)_{2}}');
    });

    test(
      'a bracketed complex ion subscripts after the closing paren inside '
      'the brackets and superscripts the charge after the closing bracket',
      () {
        expect(
          formulaToLatex('[Fe(CN)6]^3-'),
          '\\mathrm{[Fe(CN)_{6}]^{3-}}',
        );
      },
    );

    test(
      'a state symbol in parentheses is left as plain text next to the '
      'subscripted count, since a letter inside parentheses never '
      'triggers the subscript rule',
      () {
        expect(formulaToLatex('H2O(l)'), '\\mathrm{H_{2}O(l)}');
      },
    );

    test('a semicolon-separated statement is rejected', () {
      expect(formulaToLatex('x;y'), isNull);
    });

    test('a dollar sign is rejected', () {
      expect(formulaToLatex(r'$'), isNull);
    });

    test('an empty string is rejected', () {
      expect(formulaToLatex(''), isNull);
    });

    test('a caret with nothing valid after it is rejected', () {
      expect(formulaToLatex('Na^'), isNull);
      expect(formulaToLatex('Na^a'), isNull);
    });

    test('a caret charge longer than 3 characters only takes the first 3', () {
      // Not a realistic formula, but confirms the cap rather than an
      // unbounded scan: "1234" after the caret only takes "123".
      expect(formulaToLatex('X^1234'), '\\mathrm{X^{123}4}');
    });

    test('the middle dot becomes a LaTeX \\cdot', () {
      expect(formulaToLatex('CuSO4·5H2O'), contains('\\cdot'));
    });
  });
}
