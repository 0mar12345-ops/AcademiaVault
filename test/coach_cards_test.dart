import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/coach_response_parser.dart';
import 'package:milestone_os/widgets/coach_cards.dart';

void main() {
  // A step body with a very long displayed equation, long enough that a
  // naive layout would overflow a narrow phone width.
  final longEquationBreakdown = ProblemBreakdown(
    keyIdea:
        'Even numbers always split evenly into pairs, the way a box of '
        'shoes always splits into left and right.',
    steps: [
      BreakdownStep(
        title: 'Expand the long expression',
        body:
            r'$$a^2 + 2ab + b^2 + c^2 + 2cd + d^2 + e^2 + 2ef + f^2 + g^2 '
            r'+ 2gh + h^2 + i^2 + 2ij + j^2 + k^2 + 2kl + l^2 = '
            r'(a+b)^2 + (c+d)^2 + (e+f)^2 + (g+h)^2 + (i+j)^2 + (k+l)^2$$',
      ),
    ],
    result: 'The sum factors into six perfect squares.',
    summary: 'Grouping terms in pairs reveals six squares, one per pair.',
  );

  final multiStepBreakdown = ProblemBreakdown(
    keyIdea: longEquationBreakdown.keyIdea,
    steps: [
      ...longEquationBreakdown.steps,
      const BreakdownStep(title: 'Second step', body: 'A short second step.'),
      const BreakdownStep(title: 'Third step', body: 'A short third step.'),
    ],
    result: longEquationBreakdown.result,
    summary: longEquationBreakdown.summary,
  );

  const quickCheck = QuickCheckSet(
    questions: [
      QuickCheck(
        question: 'What does grouping terms in pairs reveal?',
        choices: ['Six squares', 'Two squares', 'No pattern', 'An error'],
        correctIndex: 0,
        explanation: 'Each pair of terms forms a perfect square.',
      ),
    ],
  );

  Future<void> pumpAt(
    WidgetTester tester,
    Size size, {
    required bool isHistory,
    ProblemBreakdown? breakdown,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProblemBreakdownView(
              breakdown: breakdown ?? longEquationBreakdown,
              quickCheck: quickCheck,
              isHistory: isHistory,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'a long displayed equation does not overflow at a narrow (360px) width',
    (tester) async {
      await pumpAt(tester, const Size(360, 2400), isHistory: true);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a long displayed equation does not overflow at a wide (1024px) width',
    (tester) async {
      await pumpAt(tester, const Size(1024, 1600), isHistory: true);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'the live (non-history) narrow layout with a collapsed Steps card does not overflow',
    (tester) async {
      await pumpAt(
        tester,
        const Size(360, 1200),
        isHistory: false,
        breakdown: multiStepBreakdown,
      );
      expect(tester.takeException(), isNull);
      // Only the first step shown; Result/Summary wait for full reveal.
      expect(find.text('Result'), findsNothing);
      expect(find.text('Next step'), findsOneWidget);
    },
  );
}
