/// Models for the SAT Math Center.
///
/// Content models (SatRoadmap/SatLesson/SatQuestion/SatOption) parse the
/// hand-authored JSON files under assets/sat. Unlike most of this app's
/// fromJson/fromMap parsing (which defaults missing fields so a partial
/// Firestore document still renders something), these throw a clear
/// [SatContentException] on any malformed field: the files are static,
/// checked in content, verified offline by tools/sat/verify_sat.py, so a
/// mistake in one should fail loudly in tests rather than silently
/// rendering a broken lesson. The JSON's "check" field (used only by that
/// Python verifier to independently confirm the correct answer) is never
/// read here.
///
/// SatProgress is a Firestore document model (users/{uid}/satProgress/
/// {lessonId}), following the lenient fromJson/toJson style used
/// elsewhere in lib/models/models.dart, since a progress document is
/// always written by this app itself.
library;

import 'sat_figure_models.dart' show SatFigure, SatExplorer;

export 'sat_figure_models.dart';

/// Thrown when a file under assets/sat does not match the expected shape.
class SatContentException implements Exception {
  final String message;
  const SatContentException(this.message);

  @override
  String toString() => 'SatContentException: $message';
}

T _field<T>(Map<String, dynamic> json, String key, String context) {
  final value = json[key];
  if (value is! T) {
    throw SatContentException(
      '$context: expected "$key" to be a $T, got ${value.runtimeType}',
    );
  }
  return value;
}

String _nonEmptyString(Map<String, dynamic> json, String key, String context) {
  final value = _field<String>(json, key, context);
  if (value.isEmpty) {
    throw SatContentException('$context: "$key" must not be empty');
  }
  return value;
}

List<Map<String, dynamic>> _mapList(
  Map<String, dynamic> json,
  String key,
  String context,
) {
  final value = json[key];
  if (value is! List || value.isEmpty) {
    throw SatContentException(
      '$context: "$key" must be a non-empty list',
    );
  }
  return value.map((e) {
    if (e is! Map<String, dynamic>) {
      throw SatContentException('$context: an item in "$key" is not an object');
    }
    return e;
  }).toList();
}

// ─── Roadmap ──────────────────────────────────────────────────────────────

/// One lesson's entry inside a [SatRoadmapUnit] — just enough to render a
/// roadmap list without loading the lesson's full question content.
class SatRoadmapLessonSummary {
  final String id;
  final String title;
  final String summary;
  // False marks a lesson "coming soon": planned but not yet open to
  // anyone, regardless of plan or how much of the roadmap is completed.
  // Defaults to true so every existing roadmap entry stays open unless a
  // content author explicitly marks it not yet ready.
  final bool available;

  const SatRoadmapLessonSummary({
    required this.id,
    required this.title,
    required this.summary,
    this.available = true,
  });

  factory SatRoadmapLessonSummary.fromJson(Map<String, dynamic> json) {
    const context = 'roadmap lesson summary';
    return SatRoadmapLessonSummary(
      id: _nonEmptyString(json, 'id', context),
      title: _nonEmptyString(json, 'title', context),
      summary: _nonEmptyString(json, 'summary', context),
      available: json['available'] as bool? ?? true,
    );
  }
}

class SatRoadmapUnit {
  final String id;
  final String title;
  final List<SatRoadmapLessonSummary> lessons;

  const SatRoadmapUnit({
    required this.id,
    required this.title,
    required this.lessons,
  });

  factory SatRoadmapUnit.fromJson(Map<String, dynamic> json) {
    const context = 'roadmap unit';
    final id = _nonEmptyString(json, 'id', context);
    final lessons = _mapList(json, 'lessons', 'unit "$id"')
        .map(SatRoadmapLessonSummary.fromJson)
        .toList();
    final lessonIds = lessons.map((l) => l.id).toSet();
    if (lessonIds.length != lessons.length) {
      throw SatContentException('unit "$id": lesson ids are not unique');
    }
    return SatRoadmapUnit(
      id: id,
      title: _nonEmptyString(json, 'title', context),
      lessons: lessons,
    );
  }
}

class SatRoadmap {
  final List<SatRoadmapUnit> units;

  const SatRoadmap({required this.units});

  factory SatRoadmap.fromJson(Map<String, dynamic> json) {
    final units = _mapList(json, 'units', 'roadmap')
        .map(SatRoadmapUnit.fromJson)
        .toList();
    final unitIds = units.map((u) => u.id).toSet();
    if (unitIds.length != units.length) {
      throw const SatContentException('roadmap: unit ids are not unique');
    }
    return SatRoadmap(units: units);
  }
}

// ─── Lesson content ──────────────────────────────────────────────────────

class SatOption {
  final String id;
  final String text;

  const SatOption({required this.id, required this.text});

  factory SatOption.fromJson(Map<String, dynamic> json, String context) {
    return SatOption(
      id: _nonEmptyString(json, 'id', context),
      text: _nonEmptyString(json, 'text', context),
    );
  }
}

class SatQuestion {
  final String id;
  // "mc" (the default, every pre-existing lesson) or "numeric". A numeric
  // question has no options/correctOptionId; it is graded against
  // [numericAnswer] (and optionally [alsoAccept]) via
  // lib/utils/sat_numeric_answer.dart instead.
  final String type;
  final String prompt;
  final List<SatOption> options;
  final String? correctOptionId;
  final double? numericAnswer;
  final List<double> alsoAccept;
  final String hint;
  final String explanation;
  final String difficulty;
  final String skill;
  // Optional figure/explorer shown with this question. A figure renders
  // above the prompt; an explorer (ungraded) renders in the explanation
  // area, after Check.
  final SatFigure? figure;
  final SatExplorer? explorer;

  const SatQuestion({
    required this.id,
    this.type = 'mc',
    required this.prompt,
    this.options = const [],
    this.correctOptionId,
    this.numericAnswer,
    this.alsoAccept = const [],
    required this.hint,
    required this.explanation,
    required this.difficulty,
    required this.skill,
    this.figure,
    this.explorer,
  });

  bool get isNumeric => type == 'numeric';

  factory SatQuestion.fromJson(Map<String, dynamic> json) {
    final id = _nonEmptyString(json, 'id', 'question');
    final context = 'question "$id"';
    final type = (json['type'] as String?) ?? 'mc';
    if (type != 'mc' && type != 'numeric') {
      throw SatContentException('$context: unknown question type "$type"');
    }

    final figureJson = json['figure'];
    final figure = figureJson != null
        ? SatFigure.fromJson(figureJson as Map<String, dynamic>, context)
        : null;
    final explorerJson = json['explorer'];
    final explorer = explorerJson != null
        ? SatExplorer.fromJson(explorerJson as Map<String, dynamic>, context)
        : null;

    if (type == 'numeric') {
      final answer = json['answer'];
      if (answer is! num) {
        throw SatContentException(
          '$context: numeric question requires a numeric "answer"',
        );
      }
      final alsoAcceptRaw = json['alsoAccept'];
      final alsoAccept = <double>[];
      if (alsoAcceptRaw != null) {
        if (alsoAcceptRaw is! List || alsoAcceptRaw.any((v) => v is! num)) {
          throw SatContentException(
            '$context: "alsoAccept" must be a list of numbers',
          );
        }
        alsoAccept.addAll(alsoAcceptRaw.map((v) => (v as num).toDouble()));
      }
      return SatQuestion(
        id: id,
        type: type,
        prompt: _nonEmptyString(json, 'prompt', context),
        numericAnswer: answer.toDouble(),
        alsoAccept: alsoAccept,
        hint: _nonEmptyString(json, 'hint', context),
        explanation: _nonEmptyString(json, 'explanation', context),
        difficulty: _nonEmptyString(json, 'difficulty', context),
        skill: _nonEmptyString(json, 'skill', context),
        figure: figure,
        explorer: explorer,
      );
    }

    final rawOptions = _mapList(json, 'options', context);
    if (rawOptions.length != 4) {
      throw SatContentException(
        '$context: must have exactly 4 options, found ${rawOptions.length}',
      );
    }
    final options = rawOptions.map((o) => SatOption.fromJson(o, context)).toList();
    final optionIds = options.map((o) => o.id).toSet();
    if (optionIds.length != options.length) {
      throw SatContentException('$context: option ids are not unique');
    }
    final optionTexts = options.map((o) => o.text).toSet();
    if (optionTexts.length != options.length) {
      throw SatContentException('$context: two or more options are identical');
    }

    final correctOptionId = _nonEmptyString(json, 'correctOptionId', context);
    if (!optionIds.contains(correctOptionId)) {
      throw SatContentException(
        '$context: correctOptionId "$correctOptionId" matches no option',
      );
    }

    return SatQuestion(
      id: id,
      type: type,
      prompt: _nonEmptyString(json, 'prompt', context),
      options: options,
      correctOptionId: correctOptionId,
      hint: _nonEmptyString(json, 'hint', context),
      explanation: _nonEmptyString(json, 'explanation', context),
      difficulty: _nonEmptyString(json, 'difficulty', context),
      skill: _nonEmptyString(json, 'skill', context),
      figure: figure,
      explorer: explorer,
    );
  }
}

class SatLesson {
  final String id;
  final String title;
  final String intro;
  final List<SatQuestion> questions;
  // Optional figure/explorer shown on the intro screen, above the Start
  // button.
  final SatFigure? figure;
  final SatExplorer? explorer;

  const SatLesson({
    required this.id,
    required this.title,
    required this.intro,
    required this.questions,
    this.figure,
    this.explorer,
  });

  factory SatLesson.fromJson(Map<String, dynamic> json) {
    const context = 'lesson';
    final id = _nonEmptyString(json, 'id', context);
    final questions = _mapList(json, 'questions', 'lesson "$id"')
        .map(SatQuestion.fromJson)
        .toList();
    final questionIds = questions.map((q) => q.id).toSet();
    if (questionIds.length != questions.length) {
      throw SatContentException('lesson "$id": question ids are not unique');
    }
    final figureJson = json['figure'];
    final figure = figureJson != null
        ? SatFigure.fromJson(figureJson as Map<String, dynamic>, 'lesson "$id"')
        : null;
    final explorerJson = json['explorer'];
    final explorer = explorerJson != null
        ? SatExplorer.fromJson(explorerJson as Map<String, dynamic>, 'lesson "$id"')
        : null;
    return SatLesson(
      id: id,
      title: _nonEmptyString(json, 'title', context),
      intro: _nonEmptyString(json, 'intro', context),
      questions: questions,
      figure: figure,
      explorer: explorer,
    );
  }
}

// ─── Progress (Firestore: users/{uid}/satProgress/{lessonId}) ─────────────

class SatProgress {
  final String lessonId;
  final bool completed;
  final int bestScore;
  final int lastScore;
  final int totalQuestions;
  final int attempts;
  final bool xpAwarded;
  final DateTime? updatedAt;

  const SatProgress({
    required this.lessonId,
    this.completed = false,
    this.bestScore = 0,
    this.lastScore = 0,
    this.totalQuestions = 0,
    this.attempts = 0,
    this.xpAwarded = false,
    this.updatedAt,
  });

  factory SatProgress.fromJson(String lessonId, Map<String, dynamic> j) =>
      SatProgress(
        lessonId: lessonId,
        completed: j['completed'] as bool? ?? false,
        bestScore: j['bestScore'] as int? ?? 0,
        lastScore: j['lastScore'] as int? ?? 0,
        totalQuestions: j['totalQuestions'] as int? ?? 0,
        attempts: j['attempts'] as int? ?? 0,
        xpAwarded: j['xpAwarded'] as bool? ?? false,
        updatedAt: j['updatedAt'] != null
            ? DateTime.fromMillisecondsSinceEpoch(j['updatedAt'] as int)
            : null,
      );

  Map<String, dynamic> toJson() => {
    'completed': completed,
    'bestScore': bestScore,
    'lastScore': lastScore,
    'totalQuestions': totalQuestions,
    'attempts': attempts,
    'xpAwarded': xpAwarded,
  };
}
