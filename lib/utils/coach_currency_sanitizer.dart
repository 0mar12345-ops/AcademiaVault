final RegExp _leadingNumber = RegExp(r'^[0-9]+(\.[0-9]+)?');
const String _currencyTerminatorPunctuation = '.,;)?!';

/// Rewrites a bare currency dollar sign (for example "\$60") into an
/// escaped dollar (\\\$), so it can never collide with gpt_markdown's
/// `\$...\$` LaTeX delimiters when Coach text is rendered. Acts only when
/// confident the dollar sign means money, never math: a dollar sign counts
/// as currency when it is followed immediately by a number and then
/// something that reads as the end of a sentence or clause (the end of
/// the text, whitespace then an ordinary word, or one of `. , ; ) ? !`),
/// and the text up to the next dollar sign (or to the end of the text,
/// when there is no next one) contains at least one run of 2 or more
/// letters that is not part of a backslash command, so this never fires
/// inside a genuine `\$...\$` LaTeX expression. Anywhere that heuristic
/// is not met, the text comes back exactly as given: the worst case is
/// today's unchanged behaviour, never a broken rewrite.
String sanitizeCoachCurrency(String text) {
  final buffer = StringBuffer();
  var i = 0;
  while (i < text.length) {
    final char = text[i];
    if (char == '\$') {
      final numberMatch = _leadingNumber.firstMatch(text.substring(i + 1));
      if (numberMatch != null) {
        final numberEnd = i + 1 + numberMatch.end;
        if (_isCurrencyTerminator(text, numberEnd) &&
            _looksLikeProseBeforeNextDollar(text, numberEnd)) {
          buffer
            ..write('\\\$')
            ..write(numberMatch.group(0));
          i = numberEnd;
          continue;
        }
      }
    }
    buffer.write(char);
    i++;
  }
  return buffer.toString();
}

bool _isCurrencyTerminator(String text, int index) {
  if (index >= text.length) return true;
  if (_currencyTerminatorPunctuation.contains(text[index])) return true;
  if (text[index].trim().isEmpty) {
    var j = index;
    while (j < text.length && text[j].trim().isEmpty) {
      j++;
    }
    return j < text.length && RegExp(r'[A-Za-z]').hasMatch(text[j]);
  }
  return false;
}

bool _looksLikeProseBeforeNextDollar(String text, int fromIndex) {
  final nextDollar = text.indexOf('\$', fromIndex);
  if (nextDollar == -1) return true;
  final between = text.substring(fromIndex, nextDollar);
  for (final match in RegExp(r'[A-Za-z]{2,}').allMatches(between)) {
    final precededByBackslash =
        match.start > 0 && between[match.start - 1] == '\\';
    if (!precededByBackslash) return true;
  }
  return false;
}
