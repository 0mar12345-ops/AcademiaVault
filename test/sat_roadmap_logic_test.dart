import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/models/sat_models.dart';
import 'package:milestone_os/utils/sat_roadmap_logic.dart';

const _l1 = SatRoadmapLessonSummary(id: 'l1', title: 'Lesson 1', summary: 's');
const _l2 = SatRoadmapLessonSummary(id: 'l2', title: 'Lesson 2', summary: 's');
const _l3 = SatRoadmapLessonSummary(id: 'l3', title: 'Lesson 3', summary: 's');
const _l4ComingSoon = SatRoadmapLessonSummary(
  id: 'l4',
  title: 'Lesson 4',
  summary: 's',
  available: false,
);

void main() {
  group('openLessonIds: free plan, sequential unlocking', () {
    test('only the first lesson is open when nothing is completed', () {
      final open = openLessonIds(
        lessonsInOrder: [_l1, _l2, _l3],
        completedLessonIds: const {},
        isStrategic: false,
      );
      expect(open, {'l1'});
    });

    test('completing a lesson opens the next one, not further ones', () {
      final open = openLessonIds(
        lessonsInOrder: [_l1, _l2, _l3],
        completedLessonIds: {'l1'},
        isStrategic: false,
      );
      expect(open, {'l1', 'l2'});
    });

    test('completing lessons in order opens the whole chain so far', () {
      final open = openLessonIds(
        lessonsInOrder: [_l1, _l2, _l3],
        completedLessonIds: {'l1', 'l2'},
        isStrategic: false,
      );
      expect(open, {'l1', 'l2', 'l3'});
    });

    test('a gap in completion does not open lessons past the gap', () {
      // l1 done, l2 not done: l3 must stay locked even though it is
      // marked completed in some other, inconsistent data set.
      final open = openLessonIds(
        lessonsInOrder: [_l1, _l2, _l3],
        completedLessonIds: {'l1', 'l3'},
        isStrategic: false,
      );
      expect(open, {'l1', 'l2'});
    });
  });

  group('openLessonIds: strategic plan', () {
    test('every available lesson is open regardless of completion', () {
      final open = openLessonIds(
        lessonsInOrder: [_l1, _l2, _l3],
        completedLessonIds: const {},
        isStrategic: true,
      );
      expect(open, {'l1', 'l2', 'l3'});
    });
  });

  group('openLessonIds: coming soon lessons', () {
    test('a coming soon lesson is never open for a free student', () {
      final open = openLessonIds(
        lessonsInOrder: [_l1, _l4ComingSoon],
        completedLessonIds: {'l1'},
        isStrategic: false,
      );
      expect(open, {'l1'});
    });

    test('a coming soon lesson is never open even for a strategic student', () {
      final open = openLessonIds(
        lessonsInOrder: [_l1, _l4ComingSoon],
        completedLessonIds: const {},
        isStrategic: true,
      );
      expect(open, {'l1'});
    });

    test(
      'a coming soon lesson in the middle does not block the lesson after it',
      () {
        // l2 is coming soon: l3 only looks at the previous *available*
        // lesson (l1), so completing l1 should open l3 too.
        final open = openLessonIds(
          lessonsInOrder: [
            _l1,
            const SatRoadmapLessonSummary(
              id: 'l2',
              title: 'Lesson 2',
              summary: 's',
              available: false,
            ),
            _l3,
          ],
          completedLessonIds: {'l1'},
          isStrategic: false,
        );
        expect(open, {'l1', 'l3'});
      },
    );
  });

  group('computeRoadmapNodeStates', () {
    test('marks the first open, incomplete lesson as current', () {
      final states = computeRoadmapNodeStates(
        lessonsInOrder: [_l1, _l2, _l3],
        completedLessonIds: {'l1'},
        isStrategic: false,
      );
      expect(states, [
        SatRoadmapNodeState.completed,
        SatRoadmapNodeState.current,
        SatRoadmapNodeState.locked,
      ]);
    });

    test('marks coming soon lessons distinctly from locked ones', () {
      final states = computeRoadmapNodeStates(
        lessonsInOrder: [_l1, _l4ComingSoon],
        completedLessonIds: const {},
        isStrategic: false,
      );
      expect(states, [
        SatRoadmapNodeState.current,
        SatRoadmapNodeState.comingSoon,
      ]);
    });

    test(
      'a strategic student sees exactly one current lesson even with '
      'every lesson open',
      () {
        final states = computeRoadmapNodeStates(
          lessonsInOrder: [_l1, _l2, _l3],
          completedLessonIds: const {},
          isStrategic: true,
        );
        expect(states, [
          SatRoadmapNodeState.current,
          SatRoadmapNodeState.open,
          SatRoadmapNodeState.open,
        ]);
      },
    );

    test('every lesson completed leaves no current lesson at all', () {
      final states = computeRoadmapNodeStates(
        lessonsInOrder: [_l1, _l2],
        completedLessonIds: {'l1', 'l2'},
        isStrategic: false,
      );
      expect(states, [
        SatRoadmapNodeState.completed,
        SatRoadmapNodeState.completed,
      ]);
    });
  });
}
