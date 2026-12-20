import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/coach_currency_sanitizer.dart';

void main() {
  group('sanitizeCoachCurrency positive cases', () {
    test('a currency dollar followed by a word is escaped', () {
      expect(
        sanitizeCoachCurrency(r'$60 is shared in the ratio $1:2$'),
        r'\$60 is shared in the ratio $1:2$',
      );
    });

    test('two currency dollars in the same sentence are both escaped', () {
      expect(
        sanitizeCoachCurrency(r'costs $60 and $40 in total'),
        r'costs \$60 and \$40 in total',
      );
    });

    test('a currency dollar at the end of a sentence is escaped', () {
      expect(sanitizeCoachCurrency(r'She pays $5.50.'), r'She pays \$5.50.');
    });
  });

  group('sanitizeCoachCurrency negative cases (unchanged)', () {
    test('a bare math variable is left alone', () {
      expect(sanitizeCoachCurrency(r'$x$'), r'$x$');
    });

    test('a bare number with no prose around it is left alone', () {
      expect(sanitizeCoachCurrency(r'$4$'), r'$4$');
    });

    test('a ratio written as math is left alone', () {
      expect(sanitizeCoachCurrency(r'$1:2$'), r'$1:2$');
    });

    test('an inequality is left alone', () {
      expect(
        sanitizeCoachCurrency(r'$180 + 2.40n < 4.20n$'),
        r'$180 + 2.40n < 4.20n$',
      );
    });

    test('a LaTeX \\text command is left alone', () {
      expect(sanitizeCoachCurrency(r'$\text{AED } 5$'), r'$\text{AED } 5$');
    });

    test('a LaTeX \\times expression is left alone', () {
      expect(sanitizeCoachCurrency(r'$2 \times 3$'), r'$2 \times 3$');
    });

    test('a number alone between dollar signs is left alone', () {
      expect(sanitizeCoachCurrency(r'$60$'), r'$60$');
    });

    test('plain text with no dollar signs is left alone', () {
      expect(sanitizeCoachCurrency('Nothing to see here.'), 'Nothing to see here.');
    });
  });
}
