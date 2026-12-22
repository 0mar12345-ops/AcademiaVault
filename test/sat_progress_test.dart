import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/sat_progress.dart';

void main() {
  group('computeSatAttemptDecision', () {
    test('first ever attempt completes the lesson and should award XP', () {
      final decision = computeSatAttemptDecision(
        previousAttempts: 0,
        previousBestScore: 0,
        previousXpAwarded: false,
        score: 5,
        total: 8,
      );
      expect(decision.attempts, 1);
      expect(decision.bestScore, 5);
      expect(decision.lastScore, 5);
      expect(decision.completed, isTrue);
      expect(decision.xpAwarded, isTrue);
      expect(decision.shouldAwardXp, isTrue);
    });

    test('a repeat attempt never re-awards XP', () {
      final decision = computeSatAttemptDecision(
        previousAttempts: 1,
        previousBestScore: 5,
        previousXpAwarded: true,
        score: 8,
        total: 8,
      );
      expect(decision.attempts, 2);
      expect(decision.xpAwarded, isTrue);
      expect(decision.shouldAwardXp, isFalse);
    });

    test('a repeat attempt with a higher score raises bestScore', () {
      final decision = computeSatAttemptDecision(
        previousAttempts: 1,
        previousBestScore: 5,
        previousXpAwarded: true,
        score: 8,
        total: 8,
      );
      expect(decision.bestScore, 8);
    });

    test('a repeat attempt with a lower score never lowers bestScore', () {
      final decision = computeSatAttemptDecision(
        previousAttempts: 2,
        previousBestScore: 8,
        previousXpAwarded: true,
        score: 3,
        total: 8,
      );
      expect(decision.bestScore, 8);
      expect(decision.lastScore, 3);
    });

    test('lastScore always reflects this attempt, even if lower than best', () {
      final decision = computeSatAttemptDecision(
        previousAttempts: 4,
        previousBestScore: 8,
        previousXpAwarded: true,
        score: 1,
        total: 8,
      );
      expect(decision.lastScore, 1);
      expect(decision.bestScore, 8);
    });

    test(
      'a low score on the first attempt still completes and awards XP once',
      () {
        final decision = computeSatAttemptDecision(
          previousAttempts: 0,
          previousBestScore: 0,
          previousXpAwarded: false,
          score: 0,
          total: 8,
        );
        expect(decision.completed, isTrue);
        expect(decision.shouldAwardXp, isTrue);
      },
    );

    test('two quick submissions racing: the second sees xpAwarded already true', () {
      // Simulates what the Firestore transaction in
      // FirestoreService.recordSatAttempt guarantees: the second call only
      // ever observes the first call's committed state, never a stale
      // pre-attempt state, so it cannot also decide to award XP.
      final first = computeSatAttemptDecision(
        previousAttempts: 0,
        previousBestScore: 0,
        previousXpAwarded: false,
        score: 4,
        total: 8,
      );
      final second = computeSatAttemptDecision(
        previousAttempts: first.attempts,
        previousBestScore: first.bestScore,
        previousXpAwarded: first.xpAwarded,
        score: 6,
        total: 8,
      );
      expect(first.shouldAwardXp, isTrue);
      expect(second.shouldAwardXp, isFalse);
    });
  });
}
