// Structural checks on every SAT Math Center content file under
// assets/sat, read directly from disk with dart:io (these are plain
// data files, not yet wired into any provider or asset bundle, so a
// widget test harness is not needed). Mirrors the same structural rules
// as tools/sat/verify_sat.py, minus the independent maths verification,
// which only that Python script performs.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _emDash = '—';
const _enDash = '–';

bool _hasBalancedDollars(String text) => text.split(r'$').length.isOdd;

bool _hasDash(String text) => text.contains(_emDash) || text.contains(_enDash);

void main() {
  final assetsDir = Directory('assets/sat');

  test('assets/sat directory exists', () {
    expect(assetsDir.existsSync(), isTrue);
  });

  final lessonFiles = assetsDir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.json') && !f.path.endsWith('roadmap.json'))
      .toList();

  test('at least one lesson file exists', () {
    expect(lessonFiles, isNotEmpty);
  });

  final seenQuestionIds = <String>{};

  for (final file in lessonFiles) {
    final relativePath = file.path.replaceAll('\\', '/');

    group(relativePath, () {
      late Map<String, dynamic> lesson;

      setUpAll(() {
        lesson = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      });

      test('has a non-empty id, title and intro', () {
        expect((lesson['id'] as String?)?.isNotEmpty, isTrue);
        expect((lesson['title'] as String?)?.isNotEmpty, isTrue);
        expect((lesson['intro'] as String?)?.isNotEmpty, isTrue);
      });

      test('intro has balanced dollar signs and no em or en dashes', () {
        final intro = lesson['intro'] as String;
        expect(_hasBalancedDollars(intro), isTrue, reason: intro);
        expect(_hasDash(intro), isFalse, reason: intro);
      });

      test('every question is structurally valid', () {
        final questions = (lesson['questions'] as List).cast<Map<String, dynamic>>();
        expect(questions, isNotEmpty);

        final idsInLesson = <String>{};

        for (final question in questions) {
          final id = question['id'] as String;
          expect(idsInLesson.add(id), isTrue, reason: 'duplicate id $id within $relativePath');
          expect(seenQuestionIds.add(id), isTrue, reason: 'duplicate id $id across lesson files');

          final type = (question['type'] as String?) ?? 'mc';
          expect(['mc', 'numeric'].contains(type), isTrue, reason: '$id has unknown type $type');
          expect((question['skill'] as String?)?.isNotEmpty, isTrue, reason: id);
          expect((question['difficulty'] as String?)?.isNotEmpty, isTrue, reason: id);

          final prompt = question['prompt'] as String;
          expect(prompt.isNotEmpty, isTrue, reason: id);
          expect(_hasBalancedDollars(prompt), isTrue, reason: '$id prompt: $prompt');
          expect(_hasDash(prompt), isFalse, reason: '$id prompt: $prompt');

          final hint = question['hint'] as String;
          expect(hint.trim().isNotEmpty, isTrue, reason: '$id hint is empty');
          expect(_hasBalancedDollars(hint), isTrue, reason: '$id hint: $hint');
          expect(_hasDash(hint), isFalse, reason: '$id hint: $hint');

          final explanation = question['explanation'] as String;
          expect(explanation.trim().isNotEmpty, isTrue, reason: '$id explanation is empty');
          expect(_hasBalancedDollars(explanation), isTrue, reason: '$id explanation: $explanation');
          expect(_hasDash(explanation), isFalse, reason: '$id explanation: $explanation');

          if (type == 'numeric') {
            expect(question['answer'], isA<num>(), reason: '$id numeric answer must be a number');
            final alsoAccept = question['alsoAccept'];
            if (alsoAccept != null) {
              expect(alsoAccept, isA<List>(), reason: '$id alsoAccept must be a list');
              for (final v in alsoAccept as List) {
                expect(v, isA<num>(), reason: '$id alsoAccept must hold only numbers');
              }
            }
          } else {
            final options = (question['options'] as List).cast<Map<String, dynamic>>();
            expect(options.length, 4, reason: '$id must have exactly 4 options');

            final optionIds = options.map((o) => o['id'] as String).toSet();
            expect(optionIds.length, 4, reason: '$id option ids must be unique');

            final optionTexts = options.map((o) => o['text'] as String).toList();
            expect(optionTexts.toSet().length, optionTexts.length,
                reason: '$id has two identical options');
            for (final text in optionTexts) {
              expect(_hasBalancedDollars(text), isTrue, reason: '$id option: $text');
              expect(_hasDash(text), isFalse, reason: '$id option: $text');
            }

            final correctOptionId = question['correctOptionId'] as String;
            expect(optionIds.contains(correctOptionId), isTrue,
                reason: '$id correctOptionId must match one option');
          }

          expect(question['check'], isNotNull, reason: '$id is missing a check field');
        }
      });
    });
  }
}
