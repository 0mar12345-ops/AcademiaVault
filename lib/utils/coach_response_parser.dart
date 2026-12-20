import 'dart:convert';

import 'coach_visual_expr.dart';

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

  /// The validated `milestone-visual` picture, or null if none was
  /// present or it failed validation (see [parseVisual]). A picture whose
  /// [VisualSpec.step] does not match any real step in [steps] is still
  /// non-null here: the caller decides placement with [visualBelongsToStep]
  /// and [visualShowsAfterResult], which both treat that case the same
  /// as no step number at all.
  final VisualSpec? visual;

  const ProblemBreakdown({
    required this.keyIdea,
    required this.steps,
    required this.result,
    required this.summary,
    this.visual,
  });
}

/// A validated `milestone-visual` picture description from a Problem
/// Breakdown answer. The model never draws anything itself: it only ever
/// emits JSON describing one of the known types below, and [parseVisual]
/// is the sole gate between that JSON and a renderer, so any field that
/// does not validate drops the whole picture (returns null) rather than
/// ever letting bad data reach a widget.
sealed class VisualSpec {
  /// Plain-words accessibility label shown under the picture, and used
  /// directly as its `Semantics` label.
  final String caption;

  /// The 1-based step this picture belongs to, or null to show it
  /// directly after the Result card. A value that does not match any
  /// real step is treated the same as null by [visualShowsAfterResult]
  /// and [visualBelongsToStep], the only two places that interpret it.
  final int? step;

  const VisualSpec({required this.caption, this.step});
}

/// One labelled or unlabelled point on a [NumberLineVisual].
class NumberLinePoint {
  final double value;
  final String? label;
  final bool filled;
  const NumberLinePoint({
    required this.value,
    this.label,
    this.filled = true,
  });
}

/// One shaded interval on a [NumberLineVisual]. [from] or [to] may be
/// null to mean the interval continues forever in that direction (drawn
/// as an arrow rather than an end cap).
class NumberLineInterval {
  final double? from;
  final double? to;
  final bool fromOpen;
  final bool toOpen;
  const NumberLineInterval({
    this.from,
    this.to,
    this.fromOpen = false,
    this.toOpen = false,
  });
}

/// A number line picture: a line from [min] to [max], ticked every
/// [tickStep], with optional marked [points] and shaded [intervals].
class NumberLineVisual extends VisualSpec {
  final double min;
  final double max;
  final double tickStep;
  final List<NumberLinePoint> points;
  final List<NumberLineInterval> intervals;

  const NumberLineVisual({
    required super.caption,
    super.step,
    required this.min,
    required this.max,
    required this.tickStep,
    this.points = const [],
    this.intervals = const [],
  });
}

/// One plotted curve on a [FunctionGraphVisual]. [expr] is validated by
/// [parseVisual] at parse time via [SafeExpression.tryParse]; by the time
/// a [GraphFunction] exists, it is already known to parse and evaluate.
class GraphFunction {
  final String expr;
  final String? label;
  const GraphFunction({required this.expr, this.label});
}

/// One labelled point drawn on a [FunctionGraphVisual]. Never checked
/// against the functions it is claimed to lie on: that check is too
/// fragile to run reliably, so the point is simply drawn as given.
class GraphPoint {
  final double x;
  final double y;
  final String? label;
  const GraphPoint({required this.x, required this.y, this.label});
}

/// A function graph picture: axes spanning `xMin..xMax` by `yMin..yMax`,
/// with up to 3 plotted [functions] and up to 5 labelled [points].
class FunctionGraphVisual extends VisualSpec {
  final double xMin;
  final double xMax;
  final double yMin;
  final double yMax;
  final List<GraphFunction> functions;
  final List<GraphPoint> points;

  const FunctionGraphVisual({
    required super.caption,
    super.step,
    required this.xMin,
    required this.xMax,
    required this.yMin,
    required this.yMax,
    this.functions = const [],
    this.points = const [],
  });
}

/// Whether [visual] should show directly under the Key idea card rather
/// than inside any step: true whenever there is a visual but its step
/// number (if any) does not land on a real step in `1..totalSteps`. Shown
/// after the Result card, with the same reveal rule as Result/Summary
/// (hidden until every step has been revealed), rather than under Key
/// idea: a picture with no step is usually a picture OF the final answer
/// (a solution set, a solved graph), so showing it immediately after Key
/// idea would spoil the answer before the student works through the
/// steps.
bool visualShowsAfterResult(VisualSpec? visual, int totalSteps) {
  if (visual == null) return false;
  final step = visual.step;
  if (step == null) return true;
  return step < 1 || step > totalSteps;
}

/// Whether [visual] should show inside step [stepNumber] (1-based) of
/// [totalSteps].
bool visualBelongsToStep(VisualSpec? visual, int stepNumber, int totalSteps) {
  if (visual == null) return false;
  final step = visual.step;
  if (step == null || step < 1 || step > totalSteps) return false;
  return step == stepNumber;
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
final RegExp _visualFence = RegExp(r'```milestone-visual\s*\n([\s\S]*?)```');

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

  final afterQuickCheck =
      fullText.substring(0, match.start) + fullText.substring(match.end);

  QuickCheckSet? quickCheck;
  try {
    final decoded = jsonDecode(match.group(1)!.trim());
    if (decoded is Map<String, dynamic>) {
      quickCheck = _validateQuickCheckPayload(decoded);
    }
  } catch (_) {
    quickCheck = null;
  }

  // The model may add at most one `milestone-visual` fence right after
  // the quick check fence (see parseVisual). A complete fence is always
  // removed from the displayed text, whether its JSON validates or not,
  // exactly like the quick check fence above; a dangling/truncated one
  // (still streaming, or cut off mid-JSON) is stripped the same generic
  // way as any other "```milestone-" marker.
  VisualSpec? visual;
  String displayMarkdown;
  final visualMatch = _visualFence.firstMatch(afterQuickCheck);
  if (visualMatch != null) {
    try {
      final decoded = jsonDecode(visualMatch.group(1)!.trim());
      if (decoded is Map<String, dynamic>) {
        visual = parseVisual(decoded);
      }
    } catch (_) {
      visual = null;
    }
    displayMarkdown =
        (afterQuickCheck.substring(0, visualMatch.start) +
                afterQuickCheck.substring(visualMatch.end))
            .trim();
  } else {
    displayMarkdown = stripOpenMilestoneFence(afterQuickCheck).trim();
  }

  return CoachParsedResponse(
    displayMarkdown: displayMarkdown,
    quickCheck: quickCheck,
    breakdown: parseProblemBreakdown(displayMarkdown, visual: visual),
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
ProblemBreakdown? parseProblemBreakdown(
  String displayMarkdown, {
  VisualSpec? visual,
}) {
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
    visual: visual,
  );
}

const int _maxVisualCaptionLength = 140;
const int _maxExprLength = 80;
const int _maxNumberLinePoints = 6;
const int _maxNumberLineIntervals = 3;
const int _maxGraphFunctions = 3;
const int _maxGraphPoints = 5;
const double _maxVisualSpan = 1000;
const int _maxTicks = 50;

double? _asFiniteNum(dynamic v) {
  if (v is int) return v.toDouble();
  if (v is double) return v.isFinite ? v : null;
  return null;
}

/// Validates a decoded `milestone-visual` fence payload. Returns null on
/// any validation failure at all: a missing or unknown type, a wrong
/// field type, an out-of-range count or value, a span or tick count that
/// is too large, a point or interval endpoint far outside the picture's
/// own min/max (more than 10% of the span beyond either end), or (for
/// function_graph) any function `expr` that fails to parse under
/// [SafeExpression]. There is no partial result: either the whole
/// picture is trustworthy enough to draw, or it is dropped entirely and
/// the rest of the answer renders exactly as if no picture had been
/// requested.
VisualSpec? parseVisual(Map<String, dynamic> json) {
  final type = json['type'];
  if (type is! String) return null;

  final captionRaw = json['caption'];
  if (captionRaw is! String) return null;
  final caption = captionRaw.trim();
  if (caption.isEmpty || caption.length > _maxVisualCaptionLength) {
    return null;
  }

  int? step;
  final stepRaw = json['step'];
  if (stepRaw != null) {
    if (stepRaw is! int || stepRaw < 1) return null;
    step = stepRaw;
  }

  switch (type) {
    case 'number_line':
      return _parseNumberLine(json, caption: caption, step: step);
    case 'function_graph':
      return _parseFunctionGraph(json, caption: caption, step: step);
    default:
      return null;
  }
}

NumberLineVisual? _parseNumberLine(
  Map<String, dynamic> json, {
  required String caption,
  required int? step,
}) {
  final min = _asFiniteNum(json['min']);
  final max = _asFiniteNum(json['max']);
  final tickStep = _asFiniteNum(json['tickStep']);
  if (min == null || max == null || tickStep == null) return null;
  if (min >= max) return null;
  final span = max - min;
  if (span > _maxVisualSpan) return null;
  if (tickStep <= 0) return null;
  if (span / tickStep > _maxTicks + 0.0001) return null;

  // A point or interval endpoint may sit slightly outside min/max (for
  // example a filled circle exactly at an axis boundary), but anything
  // much further out than that means the model's numbers and its
  // picture's scale have drifted apart, so the whole picture is dropped
  // rather than drawn wrong.
  final tolerance = span * 0.1;
  final loOk = min - tolerance;
  final hiOk = max + tolerance;

  final points = <NumberLinePoint>[];
  final pointsRaw = json['points'];
  if (pointsRaw != null) {
    if (pointsRaw is! List || pointsRaw.length > _maxNumberLinePoints) {
      return null;
    }
    for (final raw in pointsRaw) {
      if (raw is! Map<String, dynamic>) return null;
      final value = _asFiniteNum(raw['value']);
      if (value == null) return null;
      if (value < loOk || value > hiOk) return null;
      final labelRaw = raw['label'];
      String? label;
      if (labelRaw != null) {
        if (labelRaw is! String || labelRaw.length > 12) return null;
        label = labelRaw;
      }
      final filledRaw = raw['filled'];
      if (filledRaw != null && filledRaw is! bool) return null;
      points.add(
        NumberLinePoint(
          value: value,
          label: label,
          filled: (filledRaw as bool?) ?? true,
        ),
      );
    }
  }

  final intervals = <NumberLineInterval>[];
  final intervalsRaw = json['intervals'];
  if (intervalsRaw != null) {
    if (intervalsRaw is! List ||
        intervalsRaw.length > _maxNumberLineIntervals) {
      return null;
    }
    for (final raw in intervalsRaw) {
      if (raw is! Map<String, dynamic>) return null;
      double? from;
      double? to;
      final fromRaw = raw['from'];
      if (fromRaw != null) {
        from = _asFiniteNum(fromRaw);
        if (from == null) return null;
        if (from < loOk || from > hiOk) return null;
      }
      final toRaw = raw['to'];
      if (toRaw != null) {
        to = _asFiniteNum(toRaw);
        if (to == null) return null;
        if (to < loOk || to > hiOk) return null;
      }
      if (from != null && to != null && from > to) return null;
      final fromOpenRaw = raw['fromOpen'];
      if (fromOpenRaw != null && fromOpenRaw is! bool) return null;
      final toOpenRaw = raw['toOpen'];
      if (toOpenRaw != null && toOpenRaw is! bool) return null;
      intervals.add(
        NumberLineInterval(
          from: from,
          to: to,
          fromOpen: (fromOpenRaw as bool?) ?? false,
          toOpen: (toOpenRaw as bool?) ?? false,
        ),
      );
    }
  }

  return NumberLineVisual(
    caption: caption,
    step: step,
    min: min,
    max: max,
    tickStep: tickStep,
    points: points,
    intervals: intervals,
  );
}

FunctionGraphVisual? _parseFunctionGraph(
  Map<String, dynamic> json, {
  required String caption,
  required int? step,
}) {
  final xMin = _asFiniteNum(json['xMin']);
  final xMax = _asFiniteNum(json['xMax']);
  final yMin = _asFiniteNum(json['yMin']);
  final yMax = _asFiniteNum(json['yMax']);
  if (xMin == null || xMax == null || yMin == null || yMax == null) {
    return null;
  }
  if (xMin >= xMax || yMin >= yMax) return null;
  if (xMax - xMin > _maxVisualSpan || yMax - yMin > _maxVisualSpan) {
    return null;
  }

  final functions = <GraphFunction>[];
  final functionsRaw = json['functions'];
  if (functionsRaw != null) {
    if (functionsRaw is! List || functionsRaw.length > _maxGraphFunctions) {
      return null;
    }
    for (final raw in functionsRaw) {
      if (raw is! Map<String, dynamic>) return null;
      final exprRaw = raw['expr'];
      if (exprRaw is! String ||
          exprRaw.trim().isEmpty ||
          exprRaw.length > _maxExprLength) {
        return null;
      }
      if (SafeExpression.tryParse(exprRaw) == null) return null;
      final labelRaw = raw['label'];
      String? label;
      if (labelRaw != null) {
        if (labelRaw is! String || labelRaw.length > 16) return null;
        label = labelRaw;
      }
      functions.add(GraphFunction(expr: exprRaw, label: label));
    }
  }

  final points = <GraphPoint>[];
  final pointsRaw = json['points'];
  if (pointsRaw != null) {
    if (pointsRaw is! List || pointsRaw.length > _maxGraphPoints) {
      return null;
    }
    for (final raw in pointsRaw) {
      if (raw is! Map<String, dynamic>) return null;
      final x = _asFiniteNum(raw['x']);
      final y = _asFiniteNum(raw['y']);
      if (x == null || y == null) return null;
      final labelRaw = raw['label'];
      String? label;
      if (labelRaw != null) {
        if (labelRaw is! String || labelRaw.length > 16) return null;
        label = labelRaw;
      }
      points.add(GraphPoint(x: x, y: y, label: label));
    }
  }

  return FunctionGraphVisual(
    caption: caption,
    step: step,
    xMin: xMin,
    xMax: xMax,
    yMin: yMin,
    yMax: yMax,
    functions: functions,
    points: points,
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
