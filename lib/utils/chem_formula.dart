/// Converts a chemistry formula written in a strictly limited plain-text
/// alphabet into a LaTeX string for the app's existing math renderer
/// (GptMarkdown's `$...$` delimited LaTeX, the same renderer already used
/// for every other Coach formula). Returns null if [formula] contains
/// anything outside that alphabet, or uses `^` without a valid charge
/// suffix after it, so the caller can drop the whole picture rather than
/// render a malformed or unsafe string. There is no eval here: this is a
/// pure text transform over a fixed character set, never code execution.
///
/// Rules:
/// - Only letters, digits, `(` `)` `[` `]` `^` `+` `-` `.`, spaces, and the
///   middle dot (`·`) are allowed anywhere in [formula].
/// - A run of digits immediately after a letter, `)`, or `]` becomes a
///   subscript (`_{...}`): `CH3` becomes `CH_{3}`.
/// - `^` followed by up to 3 charge characters (digits, `+`, `-`) becomes
///   a superscript (`^{...}`): `Na^+` becomes `Na^{+}`, `SO4^2-` becomes
///   `SO_{4}^{2-}`.
/// - A state symbol written in parentheses, like `H2O(l)`, is left as
///   plain parenthesised text rather than subscripted: the letter inside
///   the parentheses never matches the digit-run rule, so `(l)` passes
///   through unchanged next to the subscripted `2`, which is exactly how
///   a state symbol is conventionally set (normal size, not subscript).
///   No special-casing was needed to get this right.
/// - The middle dot becomes `\cdot ` (for a hydrate formula such as a
///   middle-dot-separated adduct).
/// - The whole result is wrapped in `\mathrm{...}` so letters render
///   upright rather than in math italic.
final RegExp _allowedFormulaChars = RegExp(
  r'^[A-Za-z0-9()\[\]^+\-. ·]+$',
);
final RegExp _digit = RegExp(r'[0-9]');
final RegExp _chargeChar = RegExp(r'[0-9+\-]');
final RegExp _subscriptTrigger = RegExp(r'[A-Za-z)\]]');

String? formulaToLatex(String formula) {
  if (formula.isEmpty || !_allowedFormulaChars.hasMatch(formula)) {
    return null;
  }

  final out = StringBuffer();
  String? prevChar;
  var i = 0;
  while (i < formula.length) {
    final c = formula[i];

    if (c == '^') {
      final start = i + 1;
      var j = start;
      while (j < formula.length &&
          j - start < 3 &&
          _chargeChar.hasMatch(formula[j])) {
        j++;
      }
      if (j == start) return null;
      out.write('^{${formula.substring(start, j)}}');
      prevChar = formula[j - 1];
      i = j;
      continue;
    }

    if (_digit.hasMatch(c) &&
        prevChar != null &&
        _subscriptTrigger.hasMatch(prevChar)) {
      var j = i;
      while (j < formula.length && _digit.hasMatch(formula[j])) {
        j++;
      }
      out.write('_{${formula.substring(i, j)}}');
      prevChar = formula[j - 1];
      i = j;
      continue;
    }

    if (c == '·') {
      out.write('\\cdot ');
    } else {
      out.write(c);
    }
    prevChar = c;
    i++;
  }

  return '\\mathrm{${out.toString()}}';
}
