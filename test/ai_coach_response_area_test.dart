import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/models/models.dart';
import 'package:milestone_os/providers/providers.dart';
import 'package:milestone_os/utils/coach_response_parser.dart';
import 'package:milestone_os/views/ai_coach/ai_coach_screen.dart';

void main() {
  Widget wrap(Widget child, {List<Override> overrides = const []}) =>
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(home: Scaffold(body: child)),
      );

  AICoachResponseArea buildArea({
    required String text,
    required bool isStreaming,
    required bool isInitializing,
    CoachParsedResponse? parsed,
    String? error,
  }) {
    return AICoachResponseArea(
      text: text,
      mode: CoachMode.problem,
      isInitializing: isInitializing,
      isStreaming: isStreaming,
      error: error,
      saved: false,
      parsed: parsed,
      answerSeq: 0,
      sessionId: null,
      quizAnswers: const {},
      awardedIndexes: const {},
      onQuizAnswered: (questionIndex, chosenIndex) {},
      onQuizAwarded: (_) {},
      originalProblem: 'original problem text',
      truncated: false,
    );
  }

  testWidgets(
    'shows the loading skeleton (not raw markdown) for Problem Breakdown '
    'while the answer is still streaming',
    (tester) async {
      await tester.pumpWidget(
        wrap(
          buildArea(
            text: '## Key idea\nSome partial markdown...',
            isStreaming: true,
            isInitializing: false,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Building your steps...'), findsOneWidget);
      // The raw partial markdown must not flash on screen underneath it.
      expect(find.textContaining('Some partial markdown'), findsNothing);

      // Cleanly dispose the skeleton's AnimationController.
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'shows the colourful cards once streaming has finished and the '
    'answer parsed into a Problem Breakdown',
    (tester) async {
      const breakdown = ProblemBreakdown(
        keyIdea: 'The key idea text.',
        steps: [BreakdownStep(title: 'Step one', body: 'Step one body.')],
        result: 'The final result.',
        summary: 'A short summary.',
      );
      final parsed = CoachParsedResponse(
        displayMarkdown: 'unused once breakdown is present',
        breakdown: breakdown,
      );

      await tester.pumpWidget(
        wrap(
          buildArea(
            text: 'full streamed text',
            isStreaming: false,
            isInitializing: false,
            parsed: parsed,
          ),
          overrides: [
            entitlementPlanProvider.overrideWith((ref) => Stream.value(null)),
            limitsConfigProvider.overrideWith((ref) => Stream.value(null)),
            stepHelpUsageCountProvider.overrideWith((ref) => Stream.value(0)),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('Key idea'), findsOneWidget);
      expect(find.text('The key idea text.'), findsOneWidget);
      expect(find.text('Result'), findsOneWidget);
      expect(find.text('Building your steps...'), findsNothing);
    },
  );

  testWidgets(
    'falls back to plain markdown once finished when the answer could not '
    'be parsed into a Problem Breakdown',
    (tester) async {
      final parsed = CoachParsedResponse(
        displayMarkdown: 'Just a plain unparsed answer, no headings.',
      );

      await tester.pumpWidget(
        wrap(
          buildArea(
            text: 'full streamed text',
            isStreaming: false,
            isInitializing: false,
            parsed: parsed,
          ),
        ),
      );
      await tester.pump();

      expect(
        find.textContaining('Just a plain unparsed answer'),
        findsOneWidget,
      );
      expect(find.text('Building your steps...'), findsNothing);
      expect(find.text('Key idea'), findsNothing);
    },
  );
}
