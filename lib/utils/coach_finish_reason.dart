import 'package:firebase_ai/firebase_ai.dart';

/// Outcome of classifying one Gemini response's finish reason together with
/// whatever text (if any) came back. Pure and Firebase-call-free (it never
/// touches a [GenerativeModel]) so it is directly unit testable, covering
/// max tokens, stop, empty text, and a null finish reason.
enum CoachFinishOutcome {
  /// Finished normally (or finish reason was null/unknown, which the
  /// streaming API can report for an otherwise healthy response) and there
  /// is usable text: safe to show as a finished answer.
  complete,

  /// Hit the maxOutputTokens cap but still produced some text. The text is
  /// a genuine partial answer, not a hallucinated continuation, so callers
  /// may show it, but should flag that it may be cut short.
  truncated,

  /// No usable text: either the response was blocked/empty outright, or it
  /// hit maxOutputTokens with nothing left to show (thinking tokens on
  /// Gemini 3.x count against the same cap, so this can happen with no
  /// visible output at all). Callers should treat this as a failed call.
  empty,
}

/// Classifies [finishReason] and [text] into a [CoachFinishOutcome].
CoachFinishOutcome classifyCoachFinish(FinishReason? finishReason, String? text) {
  final hasText = text != null && text.trim().isNotEmpty;
  if (finishReason == FinishReason.maxTokens) {
    return hasText ? CoachFinishOutcome.truncated : CoachFinishOutcome.empty;
  }
  if (!hasText) return CoachFinishOutcome.empty;
  return CoachFinishOutcome.complete;
}
