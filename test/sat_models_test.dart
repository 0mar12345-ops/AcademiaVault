import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/models/sat_models.dart';

Map<String, dynamic> _validQuestion({
  String id = 'q1',
  String correctOptionId = 'a',
}) => {
  'id': id,
  'prompt': 'Solve for \$x\$: \$x + 1 = 2\$',
  'options': [
    {'id': 'a', 'text': '1'},
    {'id': 'b', 'text': '2'},
    {'id': 'c', 'text': '3'},
    {'id': 'd', 'text': '4'},
  ],
  'correctOptionId': correctOptionId,
  'hint': 'Undo the addition.',
  'explanation': 'Subtract 1 from both sides.',
  'difficulty': 'easy',
  'skill': 'addition-subtraction-equations',
};

Map<String, dynamic> _validLesson({List<Map<String, dynamic>>? questions}) => {
  'id': 'lesson-1',
  'title': 'Lesson One',
  'intro': 'An intro card.',
  'questions': questions ?? [_validQuestion()],
};

void main() {
  group('SatQuestion.fromJson', () {
    test('parses a well formed question', () {
      final q = SatQuestion.fromJson(_validQuestion());
      expect(q.id, 'q1');
      expect(q.options, hasLength(4));
      expect(q.correctOptionId, 'a');
      expect(q.difficulty, 'easy');
    });

    test('throws when there are not exactly 4 options', () {
      final json = _validQuestion();
      (json['options'] as List).removeLast();
      expect(() => SatQuestion.fromJson(json), throwsA(isA<SatContentException>()));
    });

    test('throws when option ids are not unique', () {
      final json = _validQuestion();
      (json['options'] as List)[1] = {'id': 'a', 'text': '2'};
      expect(() => SatQuestion.fromJson(json), throwsA(isA<SatContentException>()));
    });

    test('throws when two options have identical text', () {
      final json = _validQuestion();
      (json['options'] as List)[1] = {'id': 'b', 'text': '1'};
      expect(() => SatQuestion.fromJson(json), throwsA(isA<SatContentException>()));
    });

    test('throws when correctOptionId matches no option', () {
      final json = _validQuestion(correctOptionId: 'z');
      expect(() => SatQuestion.fromJson(json), throwsA(isA<SatContentException>()));
    });

    test('throws when hint is missing', () {
      final json = _validQuestion()..remove('hint');
      expect(() => SatQuestion.fromJson(json), throwsA(isA<SatContentException>()));
    });

    test('throws when hint is empty', () {
      final json = _validQuestion()..['hint'] = '';
      expect(() => SatQuestion.fromJson(json), throwsA(isA<SatContentException>()));
    });

    test('throws when prompt is the wrong type', () {
      final json = _validQuestion()..['prompt'] = 42;
      expect(() => SatQuestion.fromJson(json), throwsA(isA<SatContentException>()));
    });

    test('ignores an unknown "check" field meant only for the Python verifier', () {
      final json = _validQuestion();
      json['check'] = {'equation': 'x + 1 = 2', 'variable': 'x', 'expected': 1};
      // Should not throw, and the parsed question has no check data at all.
      final q = SatQuestion.fromJson(json);
      expect(q.id, 'q1');
    });
  });

  group('SatLesson.fromJson', () {
    test('parses a well formed lesson', () {
      final lesson = SatLesson.fromJson(_validLesson());
      expect(lesson.id, 'lesson-1');
      expect(lesson.questions, hasLength(1));
    });

    test('throws when questions is empty', () {
      final json = _validLesson(questions: []);
      expect(() => SatLesson.fromJson(json), throwsA(isA<SatContentException>()));
    });

    test('throws when two questions share an id', () {
      final json = _validLesson(
        questions: [_validQuestion(id: 'dup'), _validQuestion(id: 'dup')],
      );
      expect(() => SatLesson.fromJson(json), throwsA(isA<SatContentException>()));
    });

    test('throws when intro is missing', () {
      final json = _validLesson()..remove('intro');
      expect(() => SatLesson.fromJson(json), throwsA(isA<SatContentException>()));
    });
  });

  group('SatRoadmap.fromJson', () {
    Map<String, dynamic> validRoadmap() => {
      'units': [
        {
          'id': 'algebra',
          'title': 'Algebra',
          'lessons': [
            {'id': 'l1', 'title': 'Lesson 1', 'summary': 'Summary one.'},
            {'id': 'l2', 'title': 'Lesson 2', 'summary': 'Summary two.'},
          ],
        },
      ],
    };

    test('parses a well formed roadmap', () {
      final roadmap = SatRoadmap.fromJson(validRoadmap());
      expect(roadmap.units, hasLength(1));
      expect(roadmap.units.first.lessons, hasLength(2));
    });

    test('throws when units is empty', () {
      expect(
        () => SatRoadmap.fromJson({'units': []}),
        throwsA(isA<SatContentException>()),
      );
    });

    test('throws when two lessons in a unit share an id', () {
      final json = validRoadmap();
      (json['units'] as List)[0]['lessons'] = [
        {'id': 'dup', 'title': 'A', 'summary': 'a'},
        {'id': 'dup', 'title': 'B', 'summary': 'b'},
      ];
      expect(() => SatRoadmap.fromJson(json), throwsA(isA<SatContentException>()));
    });

    test('a lesson summary defaults to available when the field is absent', () {
      final roadmap = SatRoadmap.fromJson(validRoadmap());
      expect(roadmap.units.first.lessons.every((l) => l.available), isTrue);
    });

    test('a lesson summary can be marked not yet available', () {
      final json = validRoadmap();
      (json['units'] as List)[0]['lessons'] = [
        {'id': 'l1', 'title': 'Lesson 1', 'summary': 'Summary one.'},
        {
          'id': 'l2',
          'title': 'Lesson 2',
          'summary': 'Summary two.',
          'available': false,
        },
      ];
      final roadmap = SatRoadmap.fromJson(json);
      final lessons = roadmap.units.first.lessons;
      expect(lessons.firstWhere((l) => l.id == 'l1').available, isTrue);
      expect(lessons.firstWhere((l) => l.id == 'l2').available, isFalse);
    });

    test('throws when two units share an id', () {
      final json = validRoadmap();
      final originalUnits = json['units'] as List<dynamic>;
      json['units'] = <Map<String, dynamic>>[
        ...originalUnits.cast<Map<String, dynamic>>(),
        Map<String, dynamic>.from(originalUnits[0] as Map<String, dynamic>),
      ];
      expect(() => SatRoadmap.fromJson(json), throwsA(isA<SatContentException>()));
    });
  });

  group('parsing the real assets/sat files', () {
    test('roadmap.json parses and has the Algebra unit', () {
      final raw = File('assets/sat/roadmap.json').readAsStringSync();
      final roadmap = SatRoadmap.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      expect(roadmap.units, isNotEmpty);
      expect(roadmap.units.first.id, 'algebra');
      expect(roadmap.units.first.lessons, hasLength(4));
      expect(
        roadmap.units.first.lessons.where((l) => l.available),
        hasLength(1),
      );
    });

    test(
      'assets/sat/algebra/linear-equations-one-variable.json parses as a full lesson',
      () {
        final raw = File(
          'assets/sat/algebra/linear-equations-one-variable.json',
        ).readAsStringSync();
        final lesson = SatLesson.fromJson(jsonDecode(raw) as Map<String, dynamic>);
        expect(lesson.id, 'linear-equations-one-variable');
        expect(lesson.questions, hasLength(8));
        for (final q in lesson.questions) {
          expect(q.options, hasLength(4));
        }
      },
    );
  });

  group('SatProgress', () {
    test('fromJson defaults missing fields', () {
      final progress = SatProgress.fromJson('lesson-1', const {});
      expect(progress.lessonId, 'lesson-1');
      expect(progress.completed, isFalse);
      expect(progress.attempts, 0);
    });

    test('toJson round trips the stored fields', () {
      const progress = SatProgress(
        lessonId: 'lesson-1',
        completed: true,
        bestScore: 7,
        lastScore: 6,
        totalQuestions: 8,
        attempts: 3,
        xpAwarded: true,
      );
      final json = progress.toJson();
      final parsed = SatProgress.fromJson('lesson-1', json);
      expect(parsed.completed, isTrue);
      expect(parsed.bestScore, 7);
      expect(parsed.lastScore, 6);
      expect(parsed.totalQuestions, 8);
      expect(parsed.attempts, 3);
      expect(parsed.xpAwarded, isTrue);
    });
  });
}
