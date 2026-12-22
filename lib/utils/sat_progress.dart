// Pure logic for SAT Math Center lesson progress (score/attempts/xp).
// Kept Firestore-free and BuildContext-free so it is directly unit testable,
// following the same separation as usage_limits.dart.

/// The result of recording one attempt at a lesson, computed from the
/// previously stored progress plus this attempt's [score]/[total]. A lesson
/// counts as completed the moment a student finishes a full attempt
/// (mirrors quiz_screen.dart/lesson_screen.dart, which award XP on reaching
/// the end rather than on a perfect score) — so [completed] is true from the
/// very first recorded attempt onward, and [shouldAwardXp] is true only when
/// no prior attempt has already been credited with XP.
class SatAttemptDecision {
  final int attempts;
  final int bestScore;
  final int lastScore;
  final bool completed;
  final bool xpAwarded;
  final bool shouldAwardXp;

  const SatAttemptDecision({
    required this.attempts,
    required this.bestScore,
    required this.lastScore,
    required this.completed,
    required this.xpAwarded,
    required this.shouldAwardXp,
  });
}

/// Computes the next progress state after a student submits an attempt
/// scoring [score] out of [total] questions, given the previously stored
/// progress fields. Never resets [bestScore] downward, and never re-flags
/// [shouldAwardXp] once [previousXpAwarded] is already true, so calling this
/// twice for the same attempt (for example two quick submissions racing
/// each other) can never result in XP being granted more than once, as long
/// as the caller persists the result atomically (see
/// FirestoreService.recordSatAttempt's transaction).
SatAttemptDecision computeSatAttemptDecision({
  required int previousAttempts,
  required int previousBestScore,
  required bool previousXpAwarded,
  required int score,
  required int total,
}) {
  final shouldAwardXp = !previousXpAwarded;
  return SatAttemptDecision(
    attempts: previousAttempts + 1,
    bestScore: score > previousBestScore ? score : previousBestScore,
    lastScore: score,
    completed: true,
    xpAwarded: previousXpAwarded || shouldAwardXp,
    shouldAwardXp: shouldAwardXp,
  );
}
