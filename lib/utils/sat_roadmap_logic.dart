// Pure logic for the SAT Math Center roadmap: which lessons are open,
// and which single lesson is "current". Kept Flutter-free and
// Firestore-free so it is directly unit testable, the same seam used by
// lib/utils/usage_limits.dart for the free-vs-paid usage limits.
import '../models/sat_models.dart';

/// Visual/interaction state for one roadmap node.
enum SatRoadmapNodeState {
  /// The student has already completed this lesson.
  completed,

  /// The first lesson in roadmap order that is open and not yet
  /// completed: where the student should go next.
  current,

  /// Open (unlocked) but not the lesson the student should go to next,
  /// for example an earlier lesson the student skipped past on the
  /// strategic plan, where every available lesson is open at once.
  open,

  /// Available content, but not yet unlocked for this student.
  locked,

  /// Planned content that is not open to anyone yet, regardless of plan
  /// or progress.
  comingSoon,
}

/// The unlock rule: which lesson ids in [lessonsInOrder] (the roadmap's
/// lessons, flattened across units in the app's fixed display order) are
/// open right now.
///
/// A lesson marked `available: false` ("coming soon") is never open, for
/// anyone, regardless of plan. Among the remaining (available) lessons,
/// in order:
///  - a strategic-plan student ([isStrategic]) has every one of them
///    open at once;
///  - everyone else has a lesson open only if it is the first available
///    lesson in the order, or the previous available lesson is in
///    [completedLessonIds].
Set<String> openLessonIds({
  required List<SatRoadmapLessonSummary> lessonsInOrder,
  required Set<String> completedLessonIds,
  required bool isStrategic,
}) {
  final open = <String>{};
  String? previousAvailableId;
  for (final lesson in lessonsInOrder) {
    if (!lesson.available) continue;
    final isOpen =
        isStrategic ||
        previousAvailableId == null ||
        completedLessonIds.contains(previousAvailableId);
    if (isOpen) open.add(lesson.id);
    previousAvailableId = lesson.id;
  }
  return open;
}

/// Computes a [SatRoadmapNodeState] for every lesson in [lessonsInOrder],
/// in the same order, built on top of [openLessonIds]. Exactly one lesson
/// (the first open, not-yet-completed one, if any) is marked
/// [SatRoadmapNodeState.current].
List<SatRoadmapNodeState> computeRoadmapNodeStates({
  required List<SatRoadmapLessonSummary> lessonsInOrder,
  required Set<String> completedLessonIds,
  required bool isStrategic,
}) {
  final open = openLessonIds(
    lessonsInOrder: lessonsInOrder,
    completedLessonIds: completedLessonIds,
    isStrategic: isStrategic,
  );

  final states = <SatRoadmapNodeState>[];
  var currentAssigned = false;
  for (final lesson in lessonsInOrder) {
    if (!lesson.available) {
      states.add(SatRoadmapNodeState.comingSoon);
    } else if (completedLessonIds.contains(lesson.id)) {
      states.add(SatRoadmapNodeState.completed);
    } else if (open.contains(lesson.id)) {
      if (currentAssigned) {
        states.add(SatRoadmapNodeState.open);
      } else {
        states.add(SatRoadmapNodeState.current);
        currentAssigned = true;
      }
    } else {
      states.add(SatRoadmapNodeState.locked);
    }
  }
  return states;
}
