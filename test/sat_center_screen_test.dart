import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/models/sat_models.dart';
import 'package:milestone_os/providers/providers.dart';
import 'package:milestone_os/views/sat/sat_center_screen.dart';

const _fakeRoadmap = SatRoadmap(
  units: [
    SatRoadmapUnit(
      id: 'algebra',
      title: 'Algebra',
      lessons: [
        SatRoadmapLessonSummary(
          id: 'l1',
          title: 'Lesson One',
          summary: 'Summary one.',
        ),
        SatRoadmapLessonSummary(
          id: 'l2',
          title: 'Lesson Two',
          summary: 'Summary two.',
        ),
      ],
    ),
  ],
);

Future<void> _pumpScreen(
  WidgetTester tester, {
  required List<SatProgress> progress,
  Size size = const Size(400, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        satRoadmapProvider.overrideWith((ref) async => _fakeRoadmap),
        satProgressProvider.overrideWith((ref) => Stream.value(progress)),
      ],
      child: const MaterialApp(home: SatCenterScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lists units and lessons from the roadmap', (tester) async {
    await _pumpScreen(tester, progress: const []);

    expect(find.text('Algebra'), findsOneWidget);
    expect(find.text('Lesson One'), findsOneWidget);
    expect(find.text('Lesson Two'), findsOneWidget);
    expect(find.textContaining('registered trademark'), findsOneWidget);
  });

  testWidgets('shows a tick next to a completed lesson only', (tester) async {
    await _pumpScreen(
      tester,
      progress: const [
        SatProgress(lessonId: 'l1', completed: true, attempts: 1),
      ],
    );

    final lessonOneRow = find.ancestor(
      of: find.text('Lesson One'),
      matching: find.byType(Row),
    );
    final lessonTwoRow = find.ancestor(
      of: find.text('Lesson Two'),
      matching: find.byType(Row),
    );

    expect(
      find.descendant(
        of: lessonOneRow.first,
        matching: find.byIcon(Icons.check_circle_rounded),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: lessonTwoRow.first,
        matching: find.byIcon(Icons.check_circle_rounded),
      ),
      findsNothing,
    );
  });

  testWidgets('no overflow at 360px wide', (tester) async {
    await _pumpScreen(
      tester,
      progress: const [],
      size: const Size(360, 800),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('list content is capped at 800px wide on a wide screen', (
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
