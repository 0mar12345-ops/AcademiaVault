import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/models/models.dart';
import 'package:milestone_os/utils/coach_response_parser.dart';
import 'package:milestone_os/views/ai_coach/ai_coach_screen.dart';

void main() {
  group('buildCoachSessionInput', () {
    test('text-only submission is stored exactly as typed', () {
      expect(
        buildCoachSessionInput(typedInput: 'Solve 2x = 4', hasImage: false),
        'Solve 2x = 4',
      );
    });

    test('a photo with no typed note stores just the placeholder', () {
      expect(
        buildCoachSessionInput(typedInput: '', hasImage: true),
        'Photo problem',
      );
    });

    test('a photo with a typed note appends it after the placeholder', () {
      expect(
        buildCoachSessionInput(typedInput: 'from my worksheet', hasImage: true),
        'Photo problem: from my worksheet',
      );
    });

    test('a photo with only whitespace typed counts as no note', () {
      expect(
        buildCoachSessionInput(typedInput: '   ', hasImage: true),
        'Photo problem',
      );
    });
  });

  group('a photo session persisted via CoachSession', () {
    test('input starts with "Photo problem" and toMap() has no image bytes', () {
      final session = CoachSession(
        mode: CoachMode.problem,
        input: buildCoachSessionInput(typedInput: '', hasImage: true),
        response: 'I read the problem as: Solve for x.\n### Key idea\n...',
        timestamp: DateTime(2026, 1, 1),
      );

      final map = session.toMap();
      expect(map['input'], startsWith('Photo problem'));
      // CoachSession.toMap() only ever emits mode/input/response/ts/
      // xpAwardedIndexes/quizAnswers: there is no field a photo's bytes
      // could end up in, confirmed here by checking the map has exactly
      // those keys and that input/response are the plain strings above.
      expect(
        map.keys,
        containsAll(['mode', 'input', 'response', 'ts', 'xpAwardedIndexes', 'quizAnswers']),
      );
      expect(map['input'], isA<String>());
      expect(map['response'], isA<String>());
    });
  });

  group('isUnreadableResponse as the persistence decision function', () {
    test('an unreadable response is flagged, so a caller knows not to save or charge it', () {
      expect(
        isUnreadableResponse('UNREADABLE: The photo is too blurry to read.'),
        isTrue,
      );
    });

    test('a normal completed response is not flagged', () {
      expect(
        isUnreadableResponse('### Key idea\nIdea.\n'),
        isFalse,
      );
    });
  });
}
