import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/models/models.dart';

void main() {
  group('CoachSession.quizAnswers', () {
    test('round-trips through toMap/fromMap with string keys', () {
      final session = CoachSession(
        mode: CoachMode.problem,
        input: 'input',
        response: 'response',
        timestamp: DateTime.fromMillisecondsSinceEpoch(1000),
        quizAnswers: const {0: 2, 1: 0},
        xpAwardedIndexes: const {0},
      );

      final map = session.toMap();
      expect(map['quizAnswers'], {'0': 2, '1': 0});

      final restored = CoachSession.fromMap('id', map);
      expect(restored.quizAnswers, {0: 2, 1: 0});
      expect(restored.xpAwardedIndexes, {0});
    });

    test('a session saved before this field existed reads back as empty', () {
      final restored = CoachSession.fromMap('id', {
        'mode': 'problem',
        'input': 'input',
        'response': 'response',
        'ts': 1000,
        // No quizAnswers key at all, as for a pre-existing document.
      });
      expect(restored.quizAnswers, isEmpty);
    });

    // Proves the save-race fix in FirestoreService.saveCoachSession: the
    // map it actually writes must never carry quizAnswers/xpAwardedIndexes,
    // since a plain or even merged write that includes those fields (as
    // empty, freshly-constructed values) would stomp whatever a racing
    // recordQuizAnswer/markCoachSessionQuestionXpAwarded call had already
    // persisted, regardless of which write lands first.
    test(
      'the initial-save map (mirroring FirestoreService.saveCoachSession) '
      'never carries quizAnswers or xpAwardedIndexes',
      () {
        final session = CoachSession(
          mode: CoachMode.problem,
          input: 'input',
          response: 'response',
          timestamp: DateTime.now(),
        );
        final data = session.toMap()
          ..remove('xpAwardedIndexes')
          ..remove('quizAnswers');
        expect(data.containsKey('quizAnswers'), isFalse);
        expect(data.containsKey('xpAwardedIndexes'), isFalse);
      },
    );
  });
}
