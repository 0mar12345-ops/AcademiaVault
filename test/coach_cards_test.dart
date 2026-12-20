import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/coach_response_parser.dart';
import 'package:milestone_os/utils/usage_limits.dart';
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

  final mathTitleBreakdown = ProblemBreakdown(
    keyIdea: longEquationBreakdown.keyIdea,
    steps: [
      const BreakdownStep(
        title: r'Subtract $4$ from both sides',
        body: 'A short step body.',
      ),
    ],
    result: longEquationBreakdown.result,
    summary: longEquationBreakdown.summary,
  );

  final longMathTitleBreakdown = ProblemBreakdown(
    keyIdea: longEquationBreakdown.keyIdea,
    steps: [
      const BreakdownStep(
        title:
            r'Expand the long expression $a^2 + 2ab + b^2$ and simplify '
            r'every single term carefully before moving to the next step',
        body: 'A short step body.',
      ),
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
              stepHelpPaid: false,
              stepHelpRemaining: 10,
              stepHelpLimit: 10,
              onRequestStepHelp: (title, body) async => 'Another way to see it.',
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
    'a step title with a valid \$-pair renders as math, with no raw dollar '
    'signs visible',
    (tester) async {
      await pumpAt(
        tester,
        const Size(400, 1200),
        isHistory: true,
        breakdown: mathTitleBreakdown,
      );
      expect(tester.takeException(), isNull);

      for (final widget in tester.widgetList<Text>(find.byType(Text))) {
        final data = widget.data ?? widget.textSpan?.toPlainText() ?? '';
        expect(data.contains(r'$'), isFalse, reason: 'found literal "\$" in: $data');
      }
    },
  );

  testWidgets(
    'a long step title containing math does not overflow at a narrow '
    '(360px) width, wraps onto more than one line, and is never truncated',
    (tester) async {
      await pumpAt(
        tester,
        const Size(360, 1200),
        isHistory: true,
        breakdown: longMathTitleBreakdown,
      );
      expect(tester.takeException(), isNull);

      final buffer = StringBuffer();
      for (final widget in tester.widgetList<Text>(find.byType(Text))) {
        buffer.write(widget.data ?? widget.textSpan?.toPlainText() ?? '');
      }
      for (final widget in tester.widgetList<RichText>(
        find.byType(RichText),
      )) {
        buffer.write(widget.text.toPlainText());
      }
      final rendered = buffer.toString();
      expect(
        rendered,
        contains('every single term carefully before moving to the next step'),
        reason: 'the tail of the long title must still be present, not cut '
            'off by a line/overflow limit',
      );

      final titleHeight = tester.getSize(find.byKey(const Key('stepTitle'))).height;
      expect(
        titleHeight,
        greaterThan(32),
        reason: 'a title this long at 360px must wrap onto more than one '
            'line, not be forced onto a single line',
      );
    },
  );

  testWidgets(
    'a long step title containing math does not overflow at a wide '
    '(1024px) width',
    (tester) async {
      await pumpAt(
        tester,
        const Size(1024, 1200),
        isHistory: true,
        breakdown: longMathTitleBreakdown,
      );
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

  group('StepHelpBlock', () {
    Widget wrap(Widget child) =>
        MaterialApp(home: Scaffold(body: Center(child: child)));

    testWidgets('shows the button and a remaining count on the free plan', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          StepHelpBlock(
            stepTitle: 'Step 1',
            stepBody: 'Body',
            accent: Colors.blue,
            paid: false,
            remaining: 7,
            limit: 10,
            onRequest: (t, b) async => 'explanation',
          ),
        ),
      );

      expect(find.text("I still don't get it"), findsOneWidget);
      expect(find.text('7 left this month'), findsOneWidget);
    });

    testWidgets('shows the button with no remaining count on Strategic', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          StepHelpBlock(
            stepTitle: 'Step 1',
            stepBody: 'Body',
            accent: Colors.blue,
            paid: true,
            remaining: 0,
            limit: 10,
            onRequest: (t, b) async => 'explanation',
          ),
        ),
      );

      expect(find.text("I still don't get it"), findsOneWidget);
      expect(find.textContaining('left this month'), findsNothing);
    });

    testWidgets(
      'tapping the button replaces it with the explanation box, no second tap',
      (tester) async {
        var calls = 0;
        await tester.pumpWidget(
          wrap(
            StepHelpBlock(
              stepTitle: 'Step 1',
              stepBody: 'Body',
              accent: Colors.blue,
              paid: false,
              remaining: 5,
              limit: 10,
              onRequest: (t, b) async {
                calls++;
                return 'Here is another way to see it.';
              },
            ),
          ),
        );

        await tester.tap(find.text("I still don't get it"));
        await tester.pump(); // enters the loading phase
        await tester.pump(); // resolves the awaited future

        expect(find.text('Another way to see it'), findsOneWidget);
        expect(find.text('Here is another way to see it.'), findsOneWidget);
        expect(find.text("I still don't get it"), findsNothing);
        expect(calls, 1);

        // The box replaced the button, so there's nothing left to tap
        // that could trigger a second request for this step.
        expect(find.byType(GestureDetector), findsNothing);
      },
    );

    testWidgets(
      'shows the gate message instead of the button when the limit is '
      'already reached, with truthful wording and no "Upgrade"',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            StepHelpBlock(
              stepTitle: 'Step 1',
              stepBody: 'Body',
              accent: Colors.blue,
              paid: false,
              remaining: 0,
              limit: 10,
              onRequest: (t, b) async => 'explanation',
            ),
          ),
        );

        expect(
          find.text("You've used your 10 step explanations this month."),
          findsOneWidget,
        );
        expect(
          find.text('Strategic is planned and waitlist only.'),
          findsOneWidget,
        );
        expect(find.text("I still don't get it"), findsNothing);
        expect(find.textContaining('Upgrade'), findsNothing);
      },
    );

    testWidgets(
      'a FeatureLimitReachedException from onRequest shows the gate message '
      'instead of a generic retry, guarding a stale-rebuild race',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            StepHelpBlock(
              stepTitle: 'Step 1',
              stepBody: 'Body',
              accent: Colors.blue,
              paid: false,
              remaining: 3, // looked ungated when this frame was built...
              limit: 10,
              // ...but the screen's fresh re-check at tap time says the
              // limit was reached in between, exactly like the other four
              // features' "checked again in case of a stale rebuild".
              onRequest: (t, b) async => throw FeatureLimitReachedException(),
            ),
          ),
        );

        await tester.tap(find.text("I still don't get it"));
        await tester.pump();
        await tester.pump();

        expect(
          find.text("You've used your 10 step explanations this month."),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'a failed request shows a short retry message, consumes nothing, and '
      'lets the student try again',
      (tester) async {
        var calls = 0;
        await tester.pumpWidget(
          wrap(
            StepHelpBlock(
              stepTitle: 'Step 1',
              stepBody: 'Body',
              accent: Colors.blue,
              paid: false,
              remaining: 5,
              limit: 10,
              onRequest: (t, b) async {
                calls++;
                if (calls == 1) throw Exception('network error');
                return 'Here is another way to see it.';
              },
            ),
          ),
        );

        await tester.tap(find.text("I still don't get it"));
        await tester.pump();
        await tester.pump();

        expect(find.text('Could not get another explanation.'), findsOneWidget);
        expect(calls, 1);

        await tester.tap(find.text('Try again'));
        await tester.pump();
        await tester.pump();

        expect(find.text('Another way to see it'), findsOneWidget);
        expect(calls, 2);
      },
    );

    testWidgets(
      'the idle pill stays intrinsically sized on a wide (1024px) card, '
      'not stretched to the card width',
      (tester) async {
        tester.view.physicalSize = const Size(1024, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          wrap(
            StepHelpBlock(
              stepTitle: 'Step 1',
              stepBody: 'Body',
              accent: Colors.blue,
              paid: false,
              remaining: 7,
              limit: 10,
              onRequest: (t, b) async => 'explanation',
            ),
          ),
        );

        final pill = find.ancestor(
          of: find.text("I still don't get it"),
          matching: find.byType(Container),
        );
        expect(pill, findsOneWidget);
        // Well under the 1024px card width (its actual intrinsic width is
        // roughly 300-350px depending on font metrics): the pill wraps its
        // icon and label instead of stretching to fill the card.
        expect(tester.getSize(pill).width, lessThan(500));
      },
    );
  });
}
