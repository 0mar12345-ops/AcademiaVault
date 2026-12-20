import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/coach_finish_reason.dart';

void main() {
  group('classifyCoachFinish', () {
    test('stop with text is complete', () {
      expect(
        classifyCoachFinish(FinishReason.stop, 'A full answer.'),
        CoachFinishOutcome.complete,
      );
    });

    test('null finish reason with text is complete', () {
      expect(
        classifyCoachFinish(null, 'A full answer.'),
        CoachFinishOutcome.complete,
      );
    });

    test('maxTokens with text is truncated, not complete or empty', () {
      expect(
        classifyCoachFinish(FinishReason.maxTokens, 'A partial answer cut'),
        CoachFinishOutcome.truncated,
      );
    });

    test('maxTokens with no text at all is empty', () {
      expect(classifyCoachFinish(FinishReason.maxTokens, ''), CoachFinishOutcome.empty);
      expect(classifyCoachFinish(FinishReason.maxTokens, null), CoachFinishOutcome.empty);
    });

    test('maxTokens with only whitespace text is empty', () {
      expect(
        classifyCoachFinish(FinishReason.maxTokens, '   \n  '),
        CoachFinishOutcome.empty,
      );
    });

    test('stop with empty text is empty', () {
      expect(classifyCoachFinish(FinishReason.stop, ''), CoachFinishOutcome.empty);
    });

    test('null finish reason with null text is empty', () {
      expect(classifyCoachFinish(null, null), CoachFinishOutcome.empty);
    });

    test('other finish reasons with text are still complete', () {
      expect(
        classifyCoachFinish(FinishReason.other, 'Some text'),
        CoachFinishOutcome.complete,
      );
    });
  });
}
