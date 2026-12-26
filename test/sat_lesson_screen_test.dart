import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/models/sat_models.dart';
import 'package:milestone_os/providers/providers.dart';
import 'package:milestone_os/views/sat/sat_lesson_screen.dart';

import 'sat_engine_fixture.dart';

const _fakeLesson = SatLesson(
  id: 'l1',
  title: 'Fake Lesson',
  intro: 'An intro card with a worked example: \$x = 1\$.',
  questions: [
    SatQuestion(
      id: 'q1',
      prompt: 'What is \$1 + 1\$?',
      options: [
        SatOption(id: 'a', text: '1'),
        SatOption(id: 'b', text: '2'),
        SatOption(id: 'c', text: '3'),
        SatOption(id: 'd', text: '4'),
      ],
      correctOptionId: 'b',
      hint: 'Count on your fingers.',
      explanation: 'One plus one is two.',
      difficulty: 'easy',
      skill: 'addition',
    ),
    SatQuestion(
      id: 'q2',
      prompt: 'What is \$2 + 2\$?',
      options: [
        SatOption(id: 'a', text: '3'),
        SatOption(id: 'b', text: '4'),
        SatOption(id: 'c', text: '5'),
        SatOption(id: 'd', text: '6'),
      ],
      correctOptionId: 'b',
      hint: 'Count on your fingers again.',
      explanation: 'Two plus two is four.',
      difficulty: 'easy',
      skill: 'addition',
    ),
  ],
);

const _mathOptionLesson = SatLesson(
  id: 'l2',
  title: 'Math Option Lesson',
  intro: 'An intro card with a worked example: \$x = 1\$.',
  questions: [
    SatQuestion(
      id: 'q1',
      prompt: 'Solve the inequality: \$-3x + 5 \\leq 20\$',
      options: [
        SatOption(id: 'a', text: '\$x \\geq -5\$'),
        SatOption(id: 'b', text: '\$x \\leq -5\$'),
        SatOption(id: 'c', text: '\$x \\geq 5\$'),
        SatOption(id: 'd', text: '\$x \\leq 5\$'),
      ],
      correctOptionId: 'a',
      hint: 'Dividing by a negative flips the sign.',
      explanation: 'Subtract 5, then divide by -3 and flip the sign.',
      difficulty: 'easy',
      skill: 'inequalities',
    ),
  ],
);

const _shuffleLesson = SatLesson(
  id: 'l3',
  title: 'Shuffle Lesson',
  intro: 'An intro card for shuffle testing.',
  questions: [
    SatQuestion(
      id: 'q1',
      prompt: 'Which option is correct?',
      options: [
        SatOption(id: 'a', text: '10'),
        SatOption(id: 'b', text: '20'),
        SatOption(id: 'c', text: '30'),
        SatOption(id: 'd', text: '40'),
      ],
      correctOptionId: 'b',
      hint: 'It is the second value in the file.',
      explanation: 'The correct option is 20.',
      difficulty: 'easy',
      skill: 'shuffle-test',
    ),
  ],
);

const _numericLesson = SatLesson(
  id: 'l4',
  title: 'Numeric Lesson',
  intro: 'An intro card for numeric-answer testing.',
  questions: [satFixtureNumericQuestion],
);

const _key = (unitId: 'algebra', lessonId: 'l1');
const _mathOptionKey = (unitId: 'algebra', lessonId: 'l2');
const _shuffleKey = (unitId: 'algebra', lessonId: 'l3');
const _numericKey = (unitId: 'algebra', lessonId: 'l4');

class _RecordedAttempt {
  final String uid;
  final String lessonId;
  final int score;
  final int total;

  const _RecordedAttempt({
    required this.uid,
    required this.lessonId,
    required this.score,
    required this.total,
  });
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  required bool xpAwarded,
  required List<_RecordedAttempt> recorded,
  Size size = const Size(400, 900),
  SatLesson lesson = _fakeLesson,
  ({String unitId, String lessonId}) key = _key,
  Random? random,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentUidProvider.overrideWithValue('test-uid'),
        satLessonProvider(key).overrideWith((ref) async => lesson),
        satRecordAttemptProvider.overrideWithValue((
          String uid,
          String lessonId, {
          required int score,
          required int total,
        }) async {
          recorded.add(
            _RecordedAttempt(
              uid: uid,
              lessonId: lessonId,
              score: score,
              total: total,
            ),
          );
          return xpAwarded;
        }),
        if (random != null) satOptionShuffleRandomProvider.overrideWithValue(random),
      ],
      child: MaterialApp(
        home: SatLessonScreen(unitId: key.unitId, lessonId: key.lessonId),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The order in which [texts] currently appear on screen, top to bottom,
/// read from their rendered position rather than from the model, so it
/// reflects whatever shuffle [SatLessonScreen] applied.
List<String> _displayedOrder(WidgetTester tester, List<String> texts) {
  final entries =
      texts.map((t) => MapEntry(t, tester.getTopLeft(find.text(t)).dy)).toList()
        ..sort((a, b) => a.value.compareTo(b.value));
  return entries.map((e) => e.key).toList();
}

Future<void> _answer(
  WidgetTester tester, {
  required String optionText,
}) async {
  await tester.tap(find.text(optionText));
  await tester.pump();
  await tester.tap(find.text('Check'));
  await tester.pump();
}

void main() {
  testWidgets(
    'full run through a lesson: correct then wrong feedback, score and XP on results',
    (tester) async {
      final recorded = <_RecordedAttempt>[];
      await _pumpScreen(tester, xpAwarded: true, recorded: recorded);

      expect(find.text('Fake Lesson'), findsWidgets);
      expect(find.textContaining('intro card'), findsOneWidget);

      await tester.tap(find.text('Start'));
      await tester.pump();

      // Question 1: answer correctly.
      expect(find.text('Question 1 of 2'), findsOneWidget);
      await _answer(tester, optionText: '2');
      expect(find.text('Correct'), findsOneWidget);
      expect(find.text('Not quite'), findsNothing);

      await tester.tap(find.text('Continue'));
      await tester.pump();

      // Question 2: answer incorrectly.
      expect(find.text('Question 2 of 2'), findsOneWidget);
      await _answer(tester, optionText: '3');
      expect(find.text('Not quite'), findsOneWidget);
      expect(find.text('Two plus two is four.'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Results: 1 out of 2.
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('Lesson complete'), findsOneWidget);
      expect(find.text('+20 XP earned'), findsOneWidget);
      expect(find.textContaining('registered trademark'), findsOneWidget);

      expect(recorded, hasLength(1));
      expect(recorded.single.uid, 'test-uid');
      expect(recorded.single.lessonId, 'l1');
      expect(recorded.single.score, 1);
      expect(recorded.single.total, 2);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('the XP line is hidden when XP was not awarded', (tester) async {
    final recorded = <_RecordedAttempt>[];
    await _pumpScreen(tester, xpAwarded: false, recorded: recorded);

    await tester.tap(find.text('Start'));
    await tester.pump();

    await _answer(tester, optionText: '2');
    await tester.tap(find.text('Continue'));
    await tester.pump();

    await _answer(tester, optionText: '4');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.textContaining('XP earned'), findsNothing);
  });

  testWidgets('the Hint button reveals the hint before checking', (
    tester,
  ) async {
    final recorded = <_RecordedAttempt>[];
    await _pumpScreen(tester, xpAwarded: false, recorded: recorded);

    await tester.tap(find.text('Start'));
    await tester.pump();

    expect(find.text('Count on your fingers.'), findsNothing);
    await tester.tap(find.text('Hint'));
    await tester.pump();
    expect(find.text('Count on your fingers.'), findsOneWidget);
  });

  testWidgets('no overflow at 360px wide through the full flow', (
    tester,
  ) async {
    final recorded = <_RecordedAttempt>[];
    await _pumpScreen(
      tester,
      xpAwarded: true,
      recorded: recorded,
      size: const Size(360, 800),
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await _answer(tester, optionText: '2');
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await _answer(tester, optionText: '3');
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('lesson content is capped at 720px wide on a wide screen', (
    tester,
  ) async {
    final recorded = <_RecordedAttempt>[];
    await _pumpScreen(
      tester,
      xpAwarded: true,
      recorded: recorded,
      size: const Size(1400, 900),
    );

    final capFinder = find.byWidgetPredicate(
      (widget) => widget is ConstrainedBox && widget.constraints.maxWidth == 720,
    );
    expect(capFinder, findsOneWidget);
    expect(tester.getSize(capFinder).width, lessThanOrEqualTo(720));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'satLessonOpenProvider is set while the lesson screen is on screen and '
    'cleared once it is removed, which is what the mascot checks to hide '
    'itself',
    (tester) async {
      final recorded = <_RecordedAttempt>[];
      final container = ProviderContainer(
        overrides: [
          currentUidProvider.overrideWithValue('test-uid'),
          satLessonProvider(_key).overrideWith((ref) async => _fakeLesson),
          satRecordAttemptProvider.overrideWithValue((
            String uid,
            String lessonId, {
            required int score,
            required int total,
          }) async {
            recorded.add(
              _RecordedAttempt(
                uid: uid,
                lessonId: lessonId,
                score: score,
                total: total,
              ),
            );
            return true;
          }),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(satLessonOpenProvider), isFalse);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: SatLessonScreen(unitId: 'algebra', lessonId: 'l1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(container.read(satLessonOpenProvider), isTrue);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: SizedBox.shrink()),
        ),
      );
      await tester.pumpAndSettle();

      expect(container.read(satLessonOpenProvider), isFalse);
    },
  );

  testWidgets(
    'math in an answer option renders as math, not raw dollar-sign text',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUidProvider.overrideWithValue('test-uid'),
            satLessonProvider(
              _mathOptionKey,
            ).overrideWith((ref) async => _mathOptionLesson),
            satRecordAttemptProvider.overrideWithValue((
              String uid,
              String lessonId, {
              required int score,
              required int total,
            }) async => false),
          ],
          child: const MaterialApp(
            home: SatLessonScreen(unitId: 'algebra', lessonId: 'l2'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start'));
      await tester.pump();

      final rawDollarTexts = tester
          .widgetList<Text>(find.byType(Text))
          .where((widget) => widget.data?.contains('\$') ?? false);
      expect(
        rawDollarTexts,
        isEmpty,
        reason: 'option math should render through GptMarkdown, not as a '
            'raw "\$..." string',
      );
      expect(tester.takeException(), isNull);
    },
  );

  const optionTexts = ['10', '20', '30', '40'];

  testWidgets(
    'with a fixed seed the displayed option order differs from file order',
    (tester) async {
      final recorded = <_RecordedAttempt>[];
      await _pumpScreen(
        tester,
        xpAwarded: false,
        recorded: recorded,
        lesson: _shuffleLesson,
        key: _shuffleKey,
        random: Random(42),
      );

      await tester.tap(find.text('Start'));
      await tester.pump();

      final displayed = _displayedOrder(tester, optionTexts);
      expect(displayed, isNot(orderedEquals(optionTexts)));
    },
  );

  testWidgets(
    'the displayed option matching the correct id is marked correct',
    (tester) async {
      final recorded = <_RecordedAttempt>[];
      await _pumpScreen(
        tester,
        xpAwarded: false,
        recorded: recorded,
        lesson: _shuffleLesson,
        key: _shuffleKey,
        random: Random(42),
      );
      await tester.tap(find.text('Start'));
      await tester.pump();
      // '20' is option id b, the lesson's correctOptionId, regardless of
      // where the shuffle placed it on screen.
      await tester.tap(find.text('20'));
      await tester.pump();
      await tester.tap(find.text('Check'));
      await tester.pump();
      expect(find.text('Correct'), findsOneWidget);
      expect(find.text('Not quite'), findsNothing);
    },
  );

  testWidgets(
    'a displayed option whose text is not the correct answer is marked wrong',
    (tester) async {
      final recorded = <_RecordedAttempt>[];
      await _pumpScreen(
        tester,
        xpAwarded: false,
        recorded: recorded,
        lesson: _shuffleLesson,
        key: _shuffleKey,
        random: Random(42),
      );
      await tester.tap(find.text('Start'));
      await tester.pump();
      await tester.tap(find.text('10'));
      await tester.pump();
      await tester.tap(find.text('Check'));
      await tester.pump();
      expect(find.text('Not quite'), findsOneWidget);
      expect(find.text('Correct'), findsNothing);
    },
  );

  testWidgets('Retry produces a fresh shuffle of the options', (
    tester,
  ) async {
    final recorded = <_RecordedAttempt>[];
    await _pumpScreen(
      tester,
      xpAwarded: false,
      recorded: recorded,
      lesson: _shuffleLesson,
      key: _shuffleKey,
      random: Random(42),
    );

    await tester.tap(find.text('Start'));
    await tester.pump();
    final firstOrder = _displayedOrder(tester, optionTexts);

    await tester.tap(find.text('20'));
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Lesson complete'), findsOneWidget);

    await tester.tap(find.text('Retry lesson'));
    await tester.pump();

    final secondOrder = _displayedOrder(tester, optionTexts);
    expect(secondOrder, isNot(orderedEquals(firstOrder)));
  });

  testWidgets('a correctly typed numeric answer is marked correct', (
    tester,
  ) async {
    final recorded = <_RecordedAttempt>[];
    await _pumpScreen(
      tester,
      xpAwarded: false,
      recorded: recorded,
      lesson: _numericLesson,
      key: _numericKey,
    );

    await tester.tap(find.text('Start'));
    await tester.pump();

    await tester.enterText(find.byType(TextField), '9/2');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pump();

    expect(find.text('Correct'), findsOneWidget);
    expect(find.text('Not quite'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an incorrectly typed numeric answer is marked wrong', (
    tester,
  ) async {
    final recorded = <_RecordedAttempt>[];
    await _pumpScreen(
      tester,
      xpAwarded: false,
      recorded: recorded,
      lesson: _numericLesson,
      key: _numericKey,
    );

    await tester.tap(find.text('Start'));
    await tester.pump();

    await tester.enterText(find.byType(TextField), '5');
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pump();

    expect(find.text('Not quite'), findsOneWidget);
    expect(find.text('Correct'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
