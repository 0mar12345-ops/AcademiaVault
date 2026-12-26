import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/sat_numeric_answer.dart';

void main() {
  group('parseNumericAnswerInput', () {
    test('parses a plain integer', () {
      expect(parseNumericAnswerInput('7'), 7.0);
    });

    test('parses a negative integer', () {
      expect(parseNumericAnswerInput('-7'), -7.0);
    });

    test('parses a decimal', () {
      expect(parseNumericAnswerInput('3.5'), 3.5);
    });

    test('parses a leading-dot decimal', () {
      expect(parseNumericAnswerInput('.5'), 0.5);
    });

    test('parses a negative leading-dot decimal', () {
      expect(parseNumericAnswerInput('-.5'), -0.5);
    });

    test('parses a fraction', () {
      expect(parseNumericAnswerInput('3/5'), closeTo(0.6, 1e-12));
    });

    test('parses a negative fraction', () {
      expect(parseNumericAnswerInput('-7/2'), closeTo(-3.5, 1e-12));
    });

    test('parses a fraction with a negative numerator', () {
      expect(parseNumericAnswerInput('-7/2'), parseNumericAnswerInput('-7/2'));
    });

    test('ignores surrounding whitespace', () {
      expect(parseNumericAnswerInput('  7  '), 7.0);
    });

    test('ignores whitespace around the fraction slash', () {
      expect(parseNumericAnswerInput('3 / 5'), closeTo(0.6, 1e-12));
    });

    test('rejects empty input', () {
      expect(parseNumericAnswerInput(''), isNull);
      expect(parseNumericAnswerInput('   '), isNull);
    });

    test('rejects letters and units', () {
      expect(parseNumericAnswerInput('5kg'), isNull);
      expect(parseNumericAnswerInput('five'), isNull);
      expect(parseNumericAnswerInput('\$5'), isNull);
    });

    test('rejects more than one slash', () {
      expect(parseNumericAnswerInput('3/5/2'), isNull);
    });

    test('rejects a zero denominator', () {
      expect(parseNumericAnswerInput('3/0'), isNull);
    });

    test('rejects a fraction with a non-numeric part', () {
      expect(parseNumericAnswerInput('3/x'), isNull);
      expect(parseNumericAnswerInput('x/3'), isNull);
    });

    test('rejects multiple decimal points', () {
      expect(parseNumericAnswerInput('3.5.2'), isNull);
    });
  });

  group('numericAnswersMatch', () {
    test('matches an exact value', () {
      expect(numericAnswersMatch(0.5, 0.5), isTrue);
    });

    test('matches within the default tolerance', () {
      expect(numericAnswersMatch(0.1 + 0.2, 0.3), isTrue);
    });

    test('rejects a value outside tolerance', () {
      expect(numericAnswersMatch(0.5, 0.50001), isFalse);
    });

    test('respects a custom tolerance', () {
      expect(numericAnswersMatch(0.5, 0.51, tolerance: 0.02), isTrue);
    });
  });

  group('isCorrectNumericAnswer', () {
    test('accepts input matching the primary answer', () {
      expect(isCorrectNumericAnswer('3/5', 0.6), isTrue);
    });

    test('accepts input matching an alsoAccept value', () {
      expect(
        isCorrectNumericAnswer('-2', 2, alsoAccept: const [-2]),
        isTrue,
      );
    });

    test('rejects a wrong value', () {
      expect(isCorrectNumericAnswer('4', 5), isFalse);
    });

    test('rejects unparsable input', () {
      expect(isCorrectNumericAnswer('abc', 5), isFalse);
    });
  });
}
