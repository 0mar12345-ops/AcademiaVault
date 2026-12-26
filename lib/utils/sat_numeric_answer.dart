/// Parses and checks a student's typed numeric answer for a SAT
/// "numeric" question (see [SatQuestion.isNumeric] in sat_models.dart).
/// Pure functions, no widget or provider dependency, so they are unit
/// tested directly (see test/sat_numeric_answer_test.dart).
library;

final RegExp _decimalPattern = RegExp(r'^[+-]?(\d+\.?\d*|\.\d+)$');

/// Parses a single decimal number: optional sign, then either digits with
/// an optional "." and more digits (so "3", "3.", "3.5" all work), or a
/// leading-dot form like ".5". Returns null for anything else (letters,
/// units, empty text, multiple dots).
double? _parseDecimal(String text) {
  if (text.isEmpty) return null;
  if (!_decimalPattern.hasMatch(text)) return null;
  return double.tryParse(text);
}

/// Parses what a student typed into a numeric-answer box: an integer, a
/// decimal (including a leading-dot form like ".5"), or a fraction like
/// "3/5" or "-7/2". Surrounding and internal whitespace around the "/" is
/// ignored. Returns null for anything that is not exactly one of those
/// forms, including empty input, more than one "/", units or other
/// letters, or a zero denominator.
double? parseNumericAnswerInput(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return null;

  final slashCount = '/'.allMatches(text).length;
  if (slashCount == 0) return _parseDecimal(text);
  if (slashCount > 1) return null;

  final parts = text.split('/');
  final numerator = _parseDecimal(parts[0].trim());
  final denominator = _parseDecimal(parts[1].trim());
  if (numerator == null || denominator == null || denominator == 0) {
    return null;
  }
  return numerator / denominator;
}

/// Whether [value] matches [expected] within [tolerance] (default 1e-9,
/// generous enough for any rounding from the fraction/decimal parsing
/// above, tight enough to still reject a genuinely different answer).
bool numericAnswersMatch(
  double value,
  double expected, {
  double tolerance = 1e-9,
}) {
  return (value - expected).abs() <= tolerance;
}

/// Whether the student's raw input is correct for a numeric question whose
/// primary answer is [answer] and whose other accepted values (if any) are
/// [alsoAccept]. Returns false for input that does not parse at all.
bool isCorrectNumericAnswer(
  String raw,
  double answer, {
  List<double> alsoAccept = const [],
}) {
  final value = parseNumericAnswerInput(raw);
  if (value == null) return false;
  if (numericAnswersMatch(value, answer)) return true;
  return alsoAccept.any((accepted) => numericAnswersMatch(value, accepted));
}
