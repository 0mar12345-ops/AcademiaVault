import 'dart:convert';

/// A validated "Quick check" multiple choice question extracted from a
/// Problem Breakdown answer. Answering it is local-only: it never calls
/// Gemini again and never touches the usage counters.
class QuickCheck {
  final String question;
  final List<String> choices;
  final int correctIndex;
  final String explanation;

  const QuickCheck({
    required this.question,
    required this.choices,
    required this.correctIndex,
    required this.explanation,
  });
}

/// A validated set of one or more [QuickCheck] questions from a single
/// `milestone-quickcheck` fence. Always has at least one question; an
/// empty result is represented as a null [CoachParsedResponse.quickCheck]
/// instead of an empty set.
class QuickCheckSet {
  final List<QuickCheck> questions;
  const QuickCheckSet({required this.questions});
}

/// One "### Step N: title" section of a [ProblemBreakdown].
class BreakdownStep {
  final String title;
  final String body;
  const BreakdownStep({required this.title, required this.body});
}

/// A Problem Breakdown answer split into its named sections, for the
/// colourful card rendering. Only produced when the model followed the
/// exact heading structure the prompt asks for; any deviation (a missing
/// section, no headings at all, a still-streaming/truncated answer)
/// falls back to null so the caller can render the plain markdown
/// instead, never losing or hiding content.
class ProblemBreakdown {
  final String keyIdea;
  final List<BreakdownStep> steps;
  final String result;
  final String summary;

  const ProblemBreakdown({
    required this.keyIdea,
    required this.steps,
    required this.result,
    required this.summary,
  });
}

/// The result of parsing a finished coach answer.
class CoachParsedResponse {
  /// The markdown to render, with any `milestone-quickcheck` fence removed.
  final String displayMarkdown;

  /// The validated quick check question(s), or null if none were present
  /// or none validated. A null value must never surface an error to the
  /// student; the explanation above still renders normally.
  final QuickCheckSet? quickCheck;

  /// The structured Problem Breakdown sections, or null if [displayMarkdown]
  /// does not follow the expected heading structure (Essay Feedback answers
  /// never do, so this is always null for that mode).
  final ProblemBreakdown? breakdown;

  const CoachParsedResponse({
    required this.displayMarkdown,
    this.quickCheck,
    this.breakdown,
  });
}

const String _fenceMarkerPrefix = '```milestone-';

final RegExp _quickCheckFence = RegExp(
  r'```milestone-quickcheck\s*\n([\s\S]*?)```',
);

/// Strips everything from the first open "```milestone-" fence marker
/// onward. Use this while an answer is still streaming in, so a
/// half-written fence or JSON blob never flashes on screen before the
/// stream finishes and [parseCoachResponse] can run on the complete text.
String stripOpenMilestoneFence(String text) {
  final idx = text.indexOf(_fenceMarkerPrefix);
  if (idx == -1) return text;
  return text.substring(0, idx).trimRight();
}

/// Parses a finished coach answer. Only call this once streaming has
/// ended; partial JSON produced mid-stream is never valid to parse.
///
/// Any malformed JSON, a missing fence, or a fence whose content fails
/// validation (wrong field types, not exactly 4 choices, an
/// out-of-range index) silently falls back to showing the explanation
/// with no quick check, never an error. An answer cut off mid-fence
/// (for example by a token limit) is handled the same way: the dangling
/// fence text is stripped from what is shown, and the explanation above
/// it still displays normally.
CoachParsedResponse parseCoachResponse(String fullText) {
  final match = _quickCheckFence.firstMatch(fullText);

  if (match == null) {
    // No complete fence. Still strip any dangling, unclosed fence marker
    // (a truncated answer) so broken fence syntax never reaches the UI.
    return CoachParsedResponse(
      displayMarkdown: stripOpenMilestoneFence(fullText).trim(),
    );
  }

  final displayMarkdown =
      (fullText.substring(0, match.start) + fullText.substring(match.end))
          .trim();

  QuickCheckSet? quickCheck;
  try {
    final decoded = jsonDecode(match.group(1)!.trim());
    if (decoded is Map<String, dynamic>) {
      quickCheck = _validateQuickCheckPayload(decoded);
    }
  } catch (_) {
    quickCheck = null;
  }

  return CoachParsedResponse(
    displayMarkdown: displayMarkdown,
    quickCheck: quickCheck,
    breakdown: parseProblemBreakdown(displayMarkdown),
  );
}

/// Strips a single stray, unpaired dollar sign from a step title so raw
/// "$" text never shows (step titles render as plain text, not through the
/// math-aware $-delimited LaTeX renderer the step body uses). A title with
/// an even number of dollar signs is assumed to be made of valid $...$
/// pairs and is left untouched, so a genuine inline formula like "Subtract
/// $4$ from both sides" still renders correctly. An odd count means
/// exactly one sign has no partner: pairing dollar signs left to right
/// always leaves the last one unmatched, so that is the one removed.
String stripStrayDollarSigns(String title) {
  final dollarCount = title.split('\$').length - 1;
  if (dollarCount.isEven) return title;
  final lastIndex = title.lastIndexOf('\$');
  return title.substring(0, lastIndex) + title.substring(lastIndex + 1);
}

final RegExp _headingPattern = RegExp(
  r'^###[ \t]+(.+?)[ \t]*$',
  multiLine: true,
);
final RegExp _stepHeadingPattern = RegExp(
  r'^step\s*(\d+)\s*[:.\-]?\s*(.*)$',
  caseSensitive: false,
);

/// Splits [displayMarkdown] (the fence already stripped by
/// [parseCoachResponse]) into [ProblemBreakdown] sections, tolerating minor
/// formatting variation in the headings (extra blank lines, "Step 1 - title"
/// vs "Step 1: title" vs "Step 1. title"). Returns null unless a non-empty
/// Key idea, at least one step, a Result, and a Summary are all present:
/// anything less means the model did not follow the structure (or the
/// answer was cut off mid-stream), and the caller should fall back to
/// plain markdown rendering rather than show a broken or partial card set.
ProblemBreakdown? parseProblemBreakdown(String displayMarkdown) {
  final matches = _headingPattern.allMatches(displayMarkdown).toList();
  if (matches.isEmpty) return null;

  String? keyIdea;
  String? result;
  String? summary;
  final steps = <BreakdownStep>[];

  for (var i = 0; i < matches.length; i++) {
    final heading = matches[i].group(1)!.trim();
    final bodyStart = matches[i].end;
    final bodyEnd = i + 1 < matches.length
        ? matches[i + 1].start
        : displayMarkdown.length;
    final body = displayMarkdown.substring(bodyStart, bodyEnd).trim();

    final lower = heading.toLowerCase();
    if (lower == 'key idea') {
      keyIdea = body;
    } else if (lower == 'result') {
      result = body;
    } else if (lower == 'summary') {
      summary = body;
    } else {
      final stepMatch = _stepHeadingPattern.firstMatch(heading);
      if (stepMatch != null) {
        steps.add(
          BreakdownStep(
            title: stripStrayDollarSigns(stepMatch.group(2)?.trim() ?? ''),
            body: body,
          ),
        );
      }
    }
  }

  if (keyIdea == null || keyIdea.isEmpty) return null;
  if (steps.isEmpty) return null;
  if (result == null || result.isEmpty) return null;
  if (summary == null || summary.isEmpty) return null;

  return ProblemBreakdown(
    keyIdea: keyIdea,
    steps: steps,
    result: result,
    summary: summary,
  );
}

/// Accepts the new `{"questions": [...]}` payload (up to a few questions,
/// each validated independently) as well as the old single-question
/// `{"question": ..., "choices": ...}` payload so history items saved
/// before this format existed still render. Invalid questions are
/// dropped rather than failing the whole set; returns null only if no
/// valid question remains.
QuickCheckSet? _validateQuickCheckPayload(Map<String, dynamic> json) {
  final questionsRaw = json['questions'];
  if (questionsRaw is List) {
    final valid = <QuickCheck>[];
    for (final q in questionsRaw) {
      if (q is Map<String, dynamic>) {
        final parsed = _validateQuickCheck(q);
        if (parsed != null) valid.add(parsed);
      }
    }
    if (valid.isEmpty) return null;
    return QuickCheckSet(questions: valid);
  }

  final single = _validateQuickCheck(json);
  if (single == null) return null;
  return QuickCheckSet(questions: [single]);
}

QuickCheck? _validateQuickCheck(Map<String, dynamic> json) {
  final question = json['question'];
  final choicesRaw = json['choices'];
  final correctIndex = json['correctIndex'];
  final explanation = json['explanation'];

  if (question is! String || question.trim().isEmpty) return null;
  if (choicesRaw is! List || choicesRaw.length != 4) return null;

  final choices = <String>[];
  for (final choice in choicesRaw) {
    if (choice is! String || choice.trim().isEmpty) return null;
    choices.add(choice);
  }

  if (correctIndex is! int || correctIndex < 0 || correctIndex >= 4) {
    return null;
  }
  if (explanation is! String || explanation.trim().isEmpty) return null;

  return QuickCheck(
    question: question,
    choices: choices,
    correctIndex: correctIndex,
    explanation: explanation,
  );
}
