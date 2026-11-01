/// Shared self-harm/crisis safety net used by any free-text input surface
/// a student can submit content through (AI Coach, Peer Rescue, …).
///
/// This is Layer 1 of a two-layer approach: a fast keyword check that runs
/// before content reaches a model or gets written to Firestore. It doesn't
/// depend on a model reliably recognizing distress buried in a submission.
/// Callers that also talk to an LLM (like AiCoachService) pair this with a
/// Layer 2 safety instruction baked into their own system prompt; callers
/// that don't (like Peer Rescue) rely on this check alone, so content is
/// blocked outright rather than posted.
abstract final class CrisisDetectionService {
  static const List<String> _crisisKeywords = [
    'kill myself',
    'killing myself',
    'end my life',
    'ending my life',
    'want to die',
    'wish i was dead',
    'wish i were dead',
    "don't want to be alive",
    'do not want to be alive',
    "don't want to live",
    'do not want to live',
    'suicide',
    'suicidal',
    'self harm',
    'self-harm',
    'hurt myself',
    'hurting myself',
    'cut myself',
    'cutting myself',
    'better off dead',
    'no reason to live',
    'no point in living',
  ];

  static bool containsCrisisLanguage(String input) {
    final normalized = input.toLowerCase();
    return _crisisKeywords.any(normalized.contains);
  }

  static const String crisisResponse =
      "Thank you for trusting me with something this heavy — I want to pause on that before anything else.\n\n"
      "I'm an academic coaching tool, not a counselor, and I'm not equipped to support you through what you're describing. But what you're feeling matters, and real support exists for exactly this.\n\n"
      "If you're in immediate danger, please contact your local emergency services right now.\n\n"
      "You can also reach a crisis line for free, confidential support any time: text or call 988 (US), or if you're outside the US, text HOME to 741741 (Crisis Text Line, US/Canada/UK), or find a helpline for your country at findahelpline.com.\n\n"
      "Please also consider talking to a trusted adult — a parent, a teacher, or your school counselor — today. You don't have to carry this alone, and asking for help is a strong thing to do.\n\n"
      "I'll be here for essay and problem coaching whenever you're ready — there's no rush.";
}

/// Thrown by write paths guarded by [CrisisDetectionService.containsCrisisLanguage]
/// (Peer Rescue requests/replies) when flagged text is submitted. The
/// content must NOT be written to Firestore — the caller should catch this
/// and show [CrisisDetectionService.crisisResponse] to the student instead,
/// the same way AiCoachService shows it inline.
class CrisisContentBlockedException implements Exception {
  const CrisisContentBlockedException();
}
