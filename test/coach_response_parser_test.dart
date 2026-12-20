import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/coach_response_parser.dart';

void main() {
  group('parseCoachResponse', () {
    test('valid fence extracts a validated quick check and strips the fence', () {
      const text = '''
# What the question is asking
Some explanation here.

```milestone-quickcheck
{"question": "Why?", "choices": ["A", "B", "C", "D"], "correctIndex": 2, "explanation": "Because C."}
```
''';
      final result = parseCoachResponse(text);

      expect(result.quickCheck, isNotNull);
      expect(result.quickCheck!.questions, hasLength(1));
      final q = result.quickCheck!.questions.single;
      expect(q.question, 'Why?');
      expect(q.choices, ['A', 'B', 'C', 'D']);
      expect(q.correctIndex, 2);
      expect(q.explanation, 'Because C.');
      expect(result.displayMarkdown, contains('What the question is asking'));
      expect(result.displayMarkdown, isNot(contains('milestone-quickcheck')));
    });

    test('new multi-question fence parses all three questions', () {
      const text = '''
Explanation above.

```milestone-quickcheck
{"questions": [
  {"question": "Q1", "choices": ["A", "B", "C", "D"], "correctIndex": 0, "explanation": "E1"},
  {"question": "Q2", "choices": ["A", "B", "C", "D"], "correctIndex": 1, "explanation": "E2"},
  {"question": "Q3", "choices": ["A", "B", "C", "D"], "correctIndex": 2, "explanation": "E3"}
]}
```
''';
      final result = parseCoachResponse(text);

      expect(result.quickCheck, isNotNull);
      expect(result.quickCheck!.questions, hasLength(3));
      expect(result.quickCheck!.questions[0].question, 'Q1');
      expect(result.quickCheck!.questions[1].correctIndex, 1);
      expect(result.quickCheck!.questions[2].explanation, 'E3');
    });

    test('one invalid question out of three is dropped, the other two keep', () {
      const text = '''
```milestone-quickcheck
{"questions": [
  {"question": "Q1", "choices": ["A", "B", "C", "D"], "correctIndex": 0, "explanation": "E1"},
  {"question": "Q2", "choices": ["A", "B"], "correctIndex": 1, "explanation": "E2"},
  {"question": "Q3", "choices": ["A", "B", "C", "D"], "correctIndex": 2, "explanation": "E3"}
]}
```
''';
      final result = parseCoachResponse(text);

      expect(result.quickCheck, isNotNull);
      expect(result.quickCheck!.questions, hasLength(2));
      expect(result.quickCheck!.questions[0].question, 'Q1');
      expect(result.quickCheck!.questions[1].question, 'Q3');
    });

    test('all three questions invalid yields no quick check at all', () {
      const text = '''
```milestone-quickcheck
{"questions": [
  {"question": "Q1", "choices": ["A", "B"], "correctIndex": 0, "explanation": "E1"},
  {"question": "Q2", "choices": ["A", "B"], "correctIndex": 1, "explanation": "E2"}
]}
```
''';
      final result = parseCoachResponse(text);
      expect(result.quickCheck, isNull);
    });

    test('missing fence produces no quick check and shows the full text', () {
      const text = 'Just an explanation with no fence at all.';
      final result = parseCoachResponse(text);

      expect(result.quickCheck, isNull);
      expect(result.displayMarkdown, text);
    });

    test('invalid JSON inside the fence silently drops the quick check', () {
      const text = '''
Explanation above.

```milestone-quickcheck
{not valid json at all}
```
''';
      final result = parseCoachResponse(text);

      expect(result.quickCheck, isNull);
      expect(result.displayMarkdown, contains('Explanation above.'));
      expect(result.displayMarkdown, isNot(contains('milestone-quickcheck')));
    });

    test('wrong number of choices is rejected', () {
      const text = '''
Explanation.
```milestone-quickcheck
{"question": "Q", "choices": ["A", "B", "C"], "correctIndex": 0, "explanation": "E"}
```
''';
      final result = parseCoachResponse(text);
      expect(result.quickCheck, isNull);
    });

    test('correctIndex out of range is rejected', () {
      const text = '''
Explanation.
```milestone-quickcheck
{"question": "Q", "choices": ["A", "B", "C", "D"], "correctIndex": 4, "explanation": "E"}
```
''';
      final result = parseCoachResponse(text);
      expect(result.quickCheck, isNull);
    });

    test('negative correctIndex is rejected', () {
      const text = '''
Explanation.
```milestone-quickcheck
{"question": "Q", "choices": ["A", "B", "C", "D"], "correctIndex": -1, "explanation": "E"}
```
''';
      final result = parseCoachResponse(text);
      expect(result.quickCheck, isNull);
    });

    test('an empty choice string is rejected', () {
      const text = '''
Explanation.
```milestone-quickcheck
{"question": "Q", "choices": ["A", "", "C", "D"], "correctIndex": 0, "explanation": "E"}
```
''';
      final result = parseCoachResponse(text);
      expect(result.quickCheck, isNull);
    });

    test('a truncated multi-question fence is stripped, explanation still shows', () {
      const text = '''
This is the full worked explanation and summary.

```milestone-quickcheck
{"questions": [{"question": "Why does this work", "choices": ["A", "B''';
      final result = parseCoachResponse(text);

      expect(result.quickCheck, isNull);
      expect(result.displayMarkdown, contains('full worked explanation'));
      expect(result.displayMarkdown, isNot(contains('milestone-quickcheck')));
    });

    test('a fence left open by truncation is stripped, explanation still shows', () {
      const text = '''
This is the full worked explanation and summary.

```milestone-quickcheck
{"question": "Why does this work", "choices": ["A", "B''';
      final result = parseCoachResponse(text);

      expect(result.quickCheck, isNull);
      expect(result.displayMarkdown, contains('full worked explanation'));
      expect(result.displayMarkdown, isNot(contains('milestone-quickcheck')));
    });

    test('plain old pre-upgrade text with no markdown or fence passes through', () {
      const text = '1. Problem Classification\nThis is modular arithmetic.\n'
          '2. Solution Skeleton\nStep one, step two.';
      final result = parseCoachResponse(text);

      expect(result.quickCheck, isNull);
      expect(result.displayMarkdown, text);
    });
  });

  group('parseProblemBreakdown', () {
    test('perfect input with headings in order parses every section', () {
      const text = r'''
### Key idea
Even numbers split evenly into pairs, like shoes.

### Step 1: Write n as 2k
Let $n = 2k$ for some integer $k$.

### Step 2: Square both sides
$$n^2 = 4k^2$$

### Result
$n^2$ is always even when $n$ is even.

### Summary
Squaring an even number keeps it even, because the factor of 2 survives.
''';
      final result = parseProblemBreakdown(text);

      expect(result, isNotNull);
      expect(result!.keyIdea, contains('pairs, like shoes'));
      expect(result.steps, hasLength(2));
      expect(result.steps[0].title, 'Write n as 2k');
      expect(result.steps[0].body, contains(r'$n = 2k$'));
      expect(result.steps[1].title, 'Square both sides');
      expect(result.result, contains('always even'));
      expect(result.summary, contains('factor of 2 survives'));
    });

    test('missing Result section falls back to null', () {
      const text = '''
### Key idea
The main insight.

### Step 1: Only step
Some working.

### Summary
A recap.
''';
      expect(parseProblemBreakdown(text), isNull);
    });

    test('no headings at all falls back to null', () {
      const text = 'Just a plain explanation with no structure whatsoever.';
      expect(parseProblemBreakdown(text), isNull);
    });

    test('streaming/partial input (cut off before Result/Summary) falls back to null', () {
      const text = '''
### Key idea
The main insight.

### Step 1: First step
Some working that is still ''';
      expect(parseProblemBreakdown(text), isNull);
    });

    test('tolerates "Step N - title" and "Step N. title" heading variants', () {
      const text = '''
### Key idea
Idea.

### Step 1 - First step
Body one.

### Step 2. Second step
Body two.

### Result
Final answer.

### Summary
Recap.
''';
      final result = parseProblemBreakdown(text);
      expect(result, isNotNull);
      expect(result!.steps[0].title, 'First step');
      expect(result.steps[1].title, 'Second step');
    });

    test('handles 6 steps', () {
      final stepsMarkdown = List.generate(
        6,
        (i) => '### Step ${i + 1}: Step number ${i + 1}\nBody ${i + 1}.',
      ).join('\n\n');
      final text =
          '### Key idea\nIdea.\n\n$stepsMarkdown\n\n### Result\nDone.\n\n### Summary\nRecap.\n';

      final result = parseProblemBreakdown(text);
      expect(result, isNotNull);
      expect(result!.steps, hasLength(6));
      expect(result.steps.last.title, 'Step number 6');
    });

    test(
      'a step title with a stray dollar sign has it stripped by the time '
      'it reaches the parsed step',
      () {
        const text =
            '### Key idea\nIdea.\n\n'
            r'### Step 1: Subtract $4 from both sides' '\n'
            'Body.\n\n'
            '### Result\nDone.\n\n### Summary\nRecap.\n';

        final result = parseProblemBreakdown(text);
        expect(result, isNotNull);
        expect(result!.steps.single.title, 'Subtract 4 from both sides');
      },
    );

    test(
      'a step title with a valid dollar-sign pair keeps it, for the '
      'math-aware renderer to render',
      () {
        const text =
            '### Key idea\nIdea.\n\n'
            r'### Step 1: Subtract $4$ from both sides' '\n'
            'Body.\n\n'
            '### Result\nDone.\n\n### Summary\nRecap.\n';

        final result = parseProblemBreakdown(text);
        expect(result, isNotNull);
        expect(result!.steps.single.title, r'Subtract $4$ from both sides');
      },
    );
  });

  group('stripStrayDollarSigns', () {
    test('a title with no dollar signs is unchanged', () {
      expect(stripStrayDollarSigns('Subtract 4 from both sides'), 'Subtract 4 from both sides');
    });

    test('a valid dollar-sign pair is kept', () {
      expect(stripStrayDollarSigns(r'Subtract $4$ from both sides'), r'Subtract $4$ from both sides');
    });

    test('a single stray dollar sign is removed', () {
      expect(stripStrayDollarSigns(r'Subtract $4 from both sides'), 'Subtract 4 from both sides');
    });

    test('one valid pair plus one stray sign strips only the stray one', () {
      expect(
        stripStrayDollarSigns(r'Compute $4^2$ and $9'),
        r'Compute $4^2$ and 9',
      );
    });

    test('two valid pairs are both kept', () {
      expect(
        stripStrayDollarSigns(r'Add $4$ and $9$ together'),
        r'Add $4$ and $9$ together',
      );
    });
  });

  group('stripOpenMilestoneFence', () {
    test('hides everything from an open fence marker onward', () {
      const text = 'Visible explanation so far.\n```milestone-quickcheck\n{"question": "Partial';
      final result = stripOpenMilestoneFence(text);

      expect(result, 'Visible explanation so far.');
      expect(result, isNot(contains('milestone-quickcheck')));
    });

    test('text with no fence marker is returned unchanged', () {
      const text = 'Nothing fenced here at all.';
      expect(stripOpenMilestoneFence(text), text);
    });

    test('a different fence type (milestone-visual) is also hidden', () {
      const text = 'Some prose.\n```milestone-visual\n{"type": "numberLine"';
      expect(stripOpenMilestoneFence(text), 'Some prose.');
    });
  });
}
