import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/coach_response_parser.dart';
import 'package:milestone_os/widgets/quick_check_card.dart';

/// Mirrors how the real screen drives [QuickCheckCard]: it owns the
/// persisted `alreadyAwardedIndexes` set and decides, via
/// [shouldAwardQuizAnswerXp], whether a tap should grow it — the card
/// itself never awards anything, it only reports taps through [onAnswer].
/// Rebuilding with the same key preserves the card's internal state
/// (answers already given, current question, result tile), exactly as it
/// does for the real widget tree.
class _Harness extends StatefulWidget {
  final QuickCheckSet set;
  const _Harness(this.set);

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  final Set<int> awarded = {};
  final List<int> answered = [];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: QuickCheckCard(
            key: const ValueKey('qc'),
            quickCheckSet: widget.set,
            alreadyAwardedIndexes: awarded,
            onAnswer: (i, chosen) {
              answered.add(i);
              final isCorrect = chosen == widget.set.questions[i].correctIndex;
              if (shouldAwardQuizAnswerXp(
                isCorrect: isCorrect,
                alreadyAwarded: awarded.contains(i),
              )) {
                setState(() => awarded.add(i));
              }
            },
          ),
        ),
      ),
    );
  }
}

void main() {
  const q0 = QuickCheck(
    question: 'What makes a number even?',
    choices: ['Divisible by 2', 'Divisible by 3', 'Odd', 'Prime'],
    correctIndex: 0,
    explanation: 'An even number is exactly divisible by 2.',
  );
  const q1 = QuickCheck(
    question: 'What is 2 + 2?',
    choices: ['3', '4', '5', '6'],
    correctIndex: 1,
    explanation: 'Two plus two is four.',
  );
  const q2 = QuickCheck(
    question: 'Is 7 prime?',
    choices: ['Yes', 'No', 'Only sometimes', 'Undefined'],
    correctIndex: 0,
    explanation: '7 has no divisors other than 1 and itself.',
  );
  const threeQuestions = QuickCheckSet(questions: [q0, q1, q2]);
  const singleQuestion = QuickCheckSet(questions: [q0]);

  const mathQuickCheck = QuickCheck(
    question: r'Is $4n^2$ always even?',
    choices: [r'Yes, $4n^2$ is even', 'No', r'Only if $n$ is even', 'Never'],
    correctIndex: 0,
    explanation: r'$4n^2 = 2(2n^2)$, which is divisible by 2.',
  );
  const mathSet = QuickCheckSet(questions: [mathQuickCheck]);

  Widget wrap(Widget child) =>
      MaterialApp(home: Scaffold(body: Center(child: child)));

  testWidgets('shows question 1 of 3 with all four choices, no feedback yet', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const QuickCheckCard(key: ValueKey('qc'), quickCheckSet: threeQuestions),
      ),
    );

    expect(find.text('Question 1 of 3'), findsOneWidget);
    expect(find.text('What makes a number even?'), findsOneWidget);
    for (final choice in q0.choices) {
      expect(find.text(choice), findsOneWidget);
    }
    expect(find.text(q0.explanation), findsNothing);
  });

  testWidgets('tapping the correct choice locks it, shows the explanation, '
      'and reports the answer exactly once', (tester) async {
    final answers = <(int, int)>[];
    await tester.pumpWidget(
      wrap(
        QuickCheckCard(
          key: const ValueKey('qc'),
          quickCheckSet: singleQuestion,
          onAnswer: (i, chosen) => answers.add((i, chosen)),
        ),
      ),
    );

    await tester.tap(find.text('Divisible by 2'));
    await tester.pump();

    expect(find.text(q0.explanation), findsOneWidget);
    // One on the correct choice tile, one on the explanation banner.
    expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));
    expect(find.byIcon(Icons.cancel_rounded), findsNothing);
    expect(answers, [(0, 0)]);

    // Tapping the (now locked) choice again changes nothing further.
    await tester.tap(find.text('Divisible by 2'));
    await tester.pump();
    expect(answers, [(0, 0)]);
  });

  testWidgets(
    'tapping a wrong choice locks it, shows the correct answer and a hint, '
    'with no retry',
    (tester) async {
      final answers = <(int, int)>[];
      await tester.pumpWidget(
        wrap(
          QuickCheckCard(
            key: const ValueKey('qc'),
            quickCheckSet: singleQuestion,
            onAnswer: (i, chosen) => answers.add((i, chosen)),
          ),
        ),
      );

      await tester.tap(find.text('Odd'));
      await tester.pump();

      // The correct choice is highlighted green, the wrong pick is red.
      // One cancel icon on the wrong choice tile itself, one more on the
      // wrong-answer banner below it.
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.byIcon(Icons.cancel_rounded), findsNWidgets(2));
      expect(find.text(q0.explanation), findsOneWidget);
      expect(answers, [(0, 2)]);

      // The choice is locked: tapping a different one does nothing.
      await tester.tap(find.text('Divisible by 2'));
      await tester.pump();
      expect(answers, [(0, 2)]);
    },
  );

  testWidgets(
    'Next question advances through all 3 questions to a result tile, '
    'XP earned reflects the persisted awarded count',
    (tester) async {
      await tester.pumpWidget(_Harness(threeQuestions));
      final state = tester.state<_HarnessState>(find.byType(_Harness));

      // Q1: correct.
      await tester.tap(find.text('Divisible by 2'));
      await tester.pump();
      await tester.tap(find.text('Next question'));
      await tester.pump();

      expect(find.text('Question 2 of 3'), findsOneWidget);

      // Q2: wrong.
      await tester.tap(find.text('3'));
      await tester.pump();
      await tester.tap(find.text('Next question'));
      await tester.pump();

      expect(find.text('Question 3 of 3'), findsOneWidget);

      // Q3: correct, last question shows "See results".
      await tester.tap(find.text('Yes'));
      await tester.pump();
      expect(find.text('See results'), findsOneWidget);
      await tester.tap(find.text('See results'));
      await tester.pump();

      expect(find.text('You got 2 of 3'), findsOneWidget);
      expect(find.text('+20 XP earned'), findsOneWidget);
      expect(state.answered, [0, 1, 2]);
      expect(state.awarded, {0, 2});
    },
  );

  testWidgets(
    'a question built with its stored answer already covering every '
    'question resolves straight to the locked final tile, with no choice '
    'tile left to tap and no onAnswer call',
    (tester) async {
      final answers = <(int, int)>[];
      await tester.pumpWidget(
        wrap(
          QuickCheckCard(
            key: const ValueKey('qc'),
            quickCheckSet: singleQuestion,
            initialAnswers: const {0: 0},
            alreadyAwardedIndexes: const {0},
            onAnswer: (i, chosen) => answers.add((i, chosen)),
          ),
        ),
      );

      // Rendered already resolved: final tile for a single-question set.
      expect(find.text('You got 1 of 1'), findsOneWidget);
      // The question/choices behind it are gone, so there is nothing left
      // that could accidentally re-trigger an award on a stray tap.
      expect(find.text(q0.question), findsNothing);
      for (final choice in q0.choices) {
        expect(find.text(choice), findsNothing);
      }
      expect(answers, isEmpty);
    },
  );

  testWidgets(
    'a wrong stored answer is reflected correctly in the final tile score',
    (tester) async {
      await tester.pumpWidget(
        wrap(
          const QuickCheckCard(
            key: ValueKey('qc'),
            quickCheckSet: singleQuestion,
            initialAnswers: {0: 2}, // wrong, pre-recorded
          ),
        ),
      );

      expect(find.text('You got 0 of 1'), findsOneWidget);
    },
  );

  testWidgets('resumes at the first unanswered question', (tester) async {
    await tester.pumpWidget(
      wrap(
        const QuickCheckCard(
          key: ValueKey('qc'),
          quickCheckSet: threeQuestions,
          initialAnswers: {0: 0},
        ),
      ),
    );

    expect(find.text('Question 2 of 3'), findsOneWidget);
    expect(find.text('Question 1 of 3'), findsNothing);
  });

  testWidgets(
    'all questions already answered shows the final tile computed from '
    'stored answers, not mount-local state',
    (tester) async {
      await tester.pumpWidget(
        wrap(
          const QuickCheckCard(
            key: ValueKey('qc'),
            quickCheckSet: threeQuestions,
            // Q1 correct (0), Q2 wrong (0, correct is 1), Q3 correct (0).
            initialAnswers: {0: 0, 1: 0, 2: 0},
            alreadyAwardedIndexes: {0, 2},
          ),
        ),
      );

      expect(find.text('You got 2 of 3'), findsOneWidget);
      expect(find.text('+20 XP earned'), findsOneWidget);
    },
  );

  testWidgets('no remaining XP chip when every question is already awarded', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const QuickCheckCard(
          key: ValueKey('qc'),
          quickCheckSet: singleQuestion,
          alreadyAwardedIndexes: {0},
        ),
      ),
    );

    expect(find.textContaining('XP'), findsNothing);
  });

  testWidgets('math in the question and choices renders, not as literal dollar text', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(const QuickCheckCard(key: ValueKey('qc'), quickCheckSet: mathSet)),
    );

    for (final widget in tester.widgetList<Text>(find.byType(Text))) {
      final data = widget.data ?? widget.textSpan?.toPlainText() ?? '';
      expect(data.contains(r'$'), isFalse, reason: 'found literal "\$" in: $data');
    }
  });

  group('shouldAwardQuizAnswerXp', () {
    test('awards a correct answer that has never been awarded', () {
      expect(
        shouldAwardQuizAnswerXp(isCorrect: true, alreadyAwarded: false),
        isTrue,
      );
    });

    test('never awards a wrong answer', () {
      expect(
        shouldAwardQuizAnswerXp(isCorrect: false, alreadyAwarded: false),
        isFalse,
      );
    });

    test('never awards twice', () {
      expect(
        shouldAwardQuizAnswerXp(isCorrect: true, alreadyAwarded: true),
        isFalse,
      );
    });

    test(
      'a resumed session (answers already present) still blocks a correct '
      'answer whose index was already awarded',
      () {
        final alreadyAwardedIndexes = {0, 2};
        expect(
          shouldAwardQuizAnswerXp(
            isCorrect: true,
            alreadyAwarded: alreadyAwardedIndexes.contains(2),
          ),
          isFalse,
        );
        expect(
          shouldAwardQuizAnswerXp(
            isCorrect: true,
            alreadyAwarded: alreadyAwardedIndexes.contains(1),
          ),
          isTrue,
        );
      },
    );
  });
}
