import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/models/sat_models.dart';
import 'package:milestone_os/providers/providers.dart';
import 'package:milestone_os/views/sat/sat_center_screen.dart';

// Four lessons covering every roadmap node state: A completes, B is the
// next (current) lesson, C stays locked behind B, D is marked not yet
// available ("coming soon").
const _fakeRoadmap = SatRoadmap(
  units: [
    SatRoadmapUnit(
      id: 'algebra',
      title: 'Algebra',
      lessons: [
        SatRoadmapLessonSummary(id: 'a', title: 'Lesson A', summary: 'Summary A.'),
        SatRoadmapLessonSummary(id: 'b', title: 'Lesson B', summary: 'Summary B.'),
        SatRoadmapLessonSummary(id: 'c', title: 'Lesson C', summary: 'Summary C.'),
        SatRoadmapLessonSummary(
          id: 'd',
          title: 'Lesson D',
          summary: 'Summary D.',
          available: false,
        ),
      ],
    ),
  ],
);

// Two units, two lessons each: proves the free-plan unlock order flows
// straight from the last lesson of the first unit into the first lesson
// of the second, with no reset in between.
const _twoUnitRoadmap = SatRoadmap(
  units: [
    SatRoadmapUnit(
      id: 'algebra',
      title: 'Algebra',
      lessons: [
        SatRoadmapLessonSummary(id: 'a1', title: 'Algebra 1', summary: 'Summary A1.'),
        SatRoadmapLessonSummary(id: 'a2', title: 'Algebra 2', summary: 'Summary A2.'),
      ],
    ),
    SatRoadmapUnit(
      id: 'advanced-math',
      title: 'Advanced Math',
      lessons: [
        SatRoadmapLessonSummary(id: 'm1', title: 'Advanced 1', summary: 'Summary M1.'),
        SatRoadmapLessonSummary(id: 'm2', title: 'Advanced 2', summary: 'Summary M2.'),
      ],
    ),
  ],
);

// Four units, one lesson each: proves the roadmap screen renders every
// unit banner when the full subject lineup (Algebra, Advanced Math,
// Problem Solving and Data, Geometry and Trigonometry) is present.
const _fourUnitRoadmap = SatRoadmap(
  units: [
    SatRoadmapUnit(
      id: 'algebra',
      title: 'Algebra',
      lessons: [
        SatRoadmapLessonSummary(id: 'alg1', title: 'Algebra 1', summary: 'Summary.'),
      ],
    ),
    SatRoadmapUnit(
      id: 'advanced-math',
      title: 'Advanced Math',
      lessons: [
        SatRoadmapLessonSummary(id: 'adv1', title: 'Advanced 1', summary: 'Summary.'),
      ],
    ),
    SatRoadmapUnit(
      id: 'problem-solving-and-data',
      title: 'Problem Solving and Data Analysis',
      lessons: [
        SatRoadmapLessonSummary(id: 'psd1', title: 'Data 1', summary: 'Summary.'),
      ],
    ),
    SatRoadmapUnit(
      id: 'geometry-and-trigonometry',
      title: 'Geometry and Trigonometry',
      lessons: [
        SatRoadmapLessonSummary(id: 'geo1', title: 'Geometry 1', summary: 'Summary.'),
      ],
    ),
  ],
);

Future<void> _pumpScreen(
  WidgetTester tester, {
  required List<SatProgress> progress,
  bool isStrategic = false,
  Size size = const Size(400, 900),
  SatRoadmap roadmap = _fakeRoadmap,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        satRoadmapProvider.overrideWith((ref) async => roadmap),
        satProgressProvider.overrideWith((ref) => Stream.value(progress)),
        satIsStrategicPlanProvider.overrideWithValue(isStrategic),
      ],
      child: const MaterialApp(home: SatCenterScreen()),
    ),
  );
  // Not pumpAndSettle: the current node's pulse animation repeats
  // forever, so settling never finishes. A couple of bounded pumps is
  // enough for the initial frame plus any one-shot async loads.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('lists the unit banner with its lesson progress count', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      progress: const [SatProgress(lessonId: 'a', completed: true)],
    );

    expect(find.text('Algebra'), findsOneWidget);
    expect(find.text('1 of 4 lessons'), findsOneWidget);
    expect(find.textContaining('registered trademark'), findsOneWidget);
  });

  testWidgets('a completed lesson shows a check icon on its node', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      progress: const [SatProgress(lessonId: 'a', completed: true)],
    );

    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });

  testWidgets(
    'the current lesson is open by default with its Start card showing',
    (tester) async {
      await _pumpScreen(
        tester,
        progress: const [SatProgress(lessonId: 'a', completed: true)],
      );

      // B is the first incomplete, unlocked lesson: its card is already
      // expanded without needing a tap. Its title shows twice: once as
      // the node's own title label, once as the card's heading.
      expect(find.text('Lesson B'), findsNWidgets(2));
      expect(find.text('Summary B.'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    },
  );

  testWidgets(
    'a locked lesson shows a lock icon and tapping it shows the unlock '
    'message instead of a card',
    (tester) async {
      await _pumpScreen(
        tester,
        progress: const [SatProgress(lessonId: 'a', completed: true)],
      );

      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);

      await tester.ensureVisible(find.byIcon(Icons.lock_outline_rounded));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.lock_outline_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));

      expect(
        find.text('Finish the previous lesson to unlock this one.'),
        findsOneWidget,
      );
      // No card for the still-locked lesson.
      expect(find.text('Summary C.'), findsNothing);
    },
  );

  testWidgets(
    'a coming soon lesson is labelled and not tappable',
    (tester) async {
      await _pumpScreen(
        tester,
        progress: const [SatProgress(lessonId: 'a', completed: true)],
      );

      expect(find.text('Coming soon'), findsOneWidget);
      expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);

      await tester.tap(find.text('Coming soon'));
      await tester.pump();

      // Nothing opens for it: no card, no snackbar message.
      expect(find.text('Summary D.'), findsNothing);
      expect(
        find.text('Finish the previous lesson to unlock this one.'),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'on the strategic plan every available lesson is open, and tapping '
    'an open but not current one shows its own card',
    (tester) async {
      await _pumpScreen(
        tester,
        progress: const [],
        isStrategic: true,
      );

      // A is current by default; B and C are open but not current, so
      // they render the same "open" icon, each already labelled with its
      // own title under the node.
      expect(find.byIcon(Icons.auto_stories_outlined), findsWidgets);
      expect(find.text('Lesson C'), findsOneWidget);

      await tester.ensureVisible(find.bySemanticsLabel('Lesson C. Open.'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Lesson C. Open.'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Summary C.'), findsOneWidget);
      // Now shown both under the node and as the card heading.
      expect(find.text('Lesson C'), findsNWidgets(2));
    },
  );

  testWidgets(
    'lesson titles appear under the roadmap node for every state',
    (tester) async {
      await _pumpScreen(
        tester,
        progress: const [SatProgress(lessonId: 'a', completed: true)],
      );

      // A is completed, B is current (also shown in its card, so twice),
      // C is locked, D is coming soon: every node shows its title.
      expect(find.text('Lesson A'), findsOneWidget);
      expect(find.text('Lesson B'), findsNWidgets(2));
      expect(find.text('Lesson C'), findsOneWidget);
      expect(find.text('Lesson D'), findsOneWidget);
      expect(find.text('Coming soon'), findsOneWidget);
    },
  );

  testWidgets('no overflow at 360px wide', (tester) async {
    await _pumpScreen(
      tester,
      progress: const [],
      size: const Size(360, 800),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('no overflow at 360px wide with the lesson titles showing', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      progress: const [SatProgress(lessonId: 'a', completed: true)],
      size: const Size(360, 800),
    );

    expect(find.text('Lesson A'), findsOneWidget);
    expect(find.text('Lesson D'), findsOneWidget);
    expect(find.text('Coming soon'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'both units show on the roadmap, and the unlock order continues from '
    'the last lesson of the first unit into the first lesson of the second',
    (tester) async {
      await _pumpScreen(
        tester,
        progress: const [],
        roadmap: _twoUnitRoadmap,
      );

      expect(find.text('Algebra'), findsOneWidget);
      expect(find.text('Advanced Math'), findsOneWidget);

      // Nothing from Advanced Math is completed or finished in Algebra
      // yet, so only Algebra 1 (the very first lesson overall) is open;
      // everything after it, across both units, is locked.
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline_rounded), findsNWidgets(3));

      await tester.pumpWidget(Container());

      await _pumpScreen(
        tester,
        progress: const [
          SatProgress(lessonId: 'a1', completed: true),
          SatProgress(lessonId: 'a2', completed: true),
        ],
        roadmap: _twoUnitRoadmap,
      );

      // Both Algebra lessons are done: the roadmap continues straight
      // into the first Advanced Math lesson as current, with no reset
      // between units.
      expect(find.text('2 of 2 lessons'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Advanced 1. Current lesson.'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Advanced 2. Locked. Finish the previous '
            'lesson to unlock this one.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('all four units show on the roadmap', (tester) async {
    await _pumpScreen(
      tester,
      progress: const [],
      roadmap: _fourUnitRoadmap,
    );

    expect(find.text('Algebra'), findsOneWidget);
    expect(find.text('Advanced Math'), findsOneWidget);
    expect(find.text('Problem Solving and Data Analysis'), findsOneWidget);
    expect(find.text('Geometry and Trigonometry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('roadmap content is capped at 800px wide on a wide screen', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      progress: const [],
      size: const Size(1400, 900),
    );

    final capFinder = find.byWidgetPredicate(
      (widget) => widget is ConstrainedBox && widget.constraints.maxWidth == 800,
    );
    expect(capFinder, findsOneWidget);
    expect(tester.getSize(capFinder).width, lessThanOrEqualTo(800));
    expect(tester.takeException(), isNull);
  });
}
