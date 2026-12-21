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

  group('extractReadAsLine', () {
    test('splits a complete leading line off and trims it', () {
      const text = r'I read the problem as: Solve $2x + 3 = 7$ for x.'
          '\n### Key idea\nIdea.\n';
      final result = extractReadAsLine(text);
      expect(result.readAs, r'Solve $2x + 3 = 7$ for x.');
      expect(result.remaining, '### Key idea\nIdea.\n');
    });

    test('text with no such line is returned unchanged', () {
      const text = '### Key idea\nIdea.\n';
      final result = extractReadAsLine(text);
      expect(result.readAs, isNull);
      expect(result.remaining, text);
    });

    test(
      'a half-streamed line with no terminating newline yet hides '
      'everything rather than showing raw text',
      () {
        const text = r'I read the problem as: Solve $2x';
        final result = extractReadAsLine(text);
        expect(result.readAs, isNull);
        expect(result.remaining, '');
      },
    );
  });

  group('isUnreadableResponse', () {
    test('a response starting with UNREADABLE: is detected', () {
      expect(
        isUnreadableResponse('UNREADABLE: The photo is too blurry to read.'),
        isTrue,
      );
    });

    test('leading whitespace before UNREADABLE: is still detected', () {
      expect(
        isUnreadableResponse('  UNREADABLE: Please retake the photo.'),
        isTrue,
      );
    });

    test('a normal response is not detected as unreadable', () {
      expect(isUnreadableResponse('### Key idea\nIdea.\n'), isFalse);
    });
  });

  group('parseCoachResponse with a photo submission', () {
    const quickCheckFence =
        '```milestone-quickcheck\n'
        '{"questions": [{"question": "Q", "choices": ["A", "B", "C", "D"], "correctIndex": 0, "explanation": "E"}]}\n'
        '```\n';

    test('extracts readAs into the breakdown and parses the rest normally', () {
      final text = r'''
I read the problem as: Solve $2x + 3 = 7$ for x.
### Key idea
Isolate x by undoing each operation.

### Step 1: Subtract 3
$2x = 4$

### Result
$x = 2$

### Summary
Undo addition, then multiplication.
''' '\n$quickCheckFence';
      final result = parseCoachResponse(text);
      expect(result.unreadableReason, isNull);
      expect(result.breakdown, isNotNull);
      expect(result.breakdown!.readAs, r'Solve $2x + 3 = 7$ for x.');
      expect(result.breakdown!.keyIdea, contains('undoing each operation'));
      expect(result.breakdown!.steps.single.title, 'Subtract 3');
      expect(result.displayMarkdown, isNot(contains('I read the problem as')));
    });

    test('an UNREADABLE response exposes the reason and no breakdown', () {
      const text = 'UNREADABLE: The photo is too blurry to read.';
      final result = parseCoachResponse(text);
      expect(result.unreadableReason, 'The photo is too blurry to read.');
      expect(result.breakdown, isNull);
      expect(result.quickCheck, isNull);
    });

    test('a text-only response (no readAs line) leaves readAs null', () {
      final text =
          '''
### Key idea
Idea.

### Step 1: Only step
Body.

### Result
Done.

### Summary
Recap.
'''
          '\n$quickCheckFence';
      final result = parseCoachResponse(text);
      expect(result.unreadableReason, isNull);
      expect(result.breakdown, isNotNull);
      expect(result.breakdown!.readAs, isNull);
    });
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

  group('parseVisual', () {
    test('a valid number_line parses with every field', () {
      final spec = parseVisual({
        'type': 'number_line',
        'caption': 'x is greater than 2',
        'step': 2,
        'min': -5,
        'max': 10,
        'tickStep': 1,
        'points': [
          {'value': 2, 'label': '2', 'filled': false},
        ],
        'intervals': [
          {'from': 2, 'to': null, 'fromOpen': true},
        ],
      });

      expect(spec, isA<NumberLineVisual>());
      final line = spec as NumberLineVisual;
      expect(line.caption, 'x is greater than 2');
      expect(line.step, 2);
      expect(line.min, -5);
      expect(line.max, 10);
      expect(line.tickStep, 1);
      expect(line.points, hasLength(1));
      expect(line.points.single.value, 2);
      expect(line.points.single.filled, isFalse);
      expect(line.intervals, hasLength(1));
      expect(line.intervals.single.from, 2);
      expect(line.intervals.single.to, isNull);
      expect(line.intervals.single.fromOpen, isTrue);
    });

    test('a valid function_graph parses with every field', () {
      final spec = parseVisual({
        'type': 'function_graph',
        'caption': 'Where the two lines cross',
        'xMin': -5,
        'xMax': 5,
        'yMin': -5,
        'yMax': 5,
        'functions': [
          {'expr': 'x^2', 'label': 'y = x^2'},
        ],
        'points': [
          {'x': 1, 'y': 1, 'label': 'Crossing point'},
        ],
      });

      expect(spec, isA<FunctionGraphVisual>());
      final graph = spec as FunctionGraphVisual;
      expect(graph.caption, 'Where the two lines cross');
      expect(graph.xMin, -5);
      expect(graph.xMax, 5);
      expect(graph.functions.single.expr, 'x^2');
      expect(graph.functions.single.label, 'y = x^2');
      expect(graph.points.single.x, 1);
      expect(graph.points.single.label, 'Crossing point');
    });

    test('a minimal number_line with no points or intervals parses', () {
      final spec = parseVisual({
        'type': 'number_line',
        'caption': 'A plain number line',
        'min': 0,
        'max': 10,
        'tickStep': 2,
      });
      expect(spec, isA<NumberLineVisual>());
    });

    test('an unknown type is rejected', () {
      expect(
        parseVisual({'type': 'pie_chart', 'caption': 'A pie chart'}),
        isNull,
      );
    });

    test('a missing type is rejected', () {
      expect(parseVisual({'caption': 'No type at all'}), isNull);
    });

    test('a missing caption is rejected', () {
      expect(
        parseVisual({
          'type': 'number_line',
          'min': 0,
          'max': 10,
          'tickStep': 1,
        }),
        isNull,
      );
    });

    test('a caption over 140 characters is rejected', () {
      expect(
        parseVisual({
          'type': 'number_line',
          'caption': 'x' * 141,
          'min': 0,
          'max': 10,
          'tickStep': 1,
        }),
        isNull,
      );
    });

    test('min >= max is rejected', () {
      expect(
        parseVisual({
          'type': 'number_line',
          'caption': 'Bad range',
          'min': 10,
          'max': 10,
          'tickStep': 1,
        }),
        isNull,
      );
    });

    test('a span over 1000 is rejected', () {
      expect(
        parseVisual({
          'type': 'number_line',
          'caption': 'Too wide',
          'min': 0,
          'max': 2000,
          'tickStep': 1,
        }),
        isNull,
      );
    });

    test('a tickStep giving more than 50 ticks is rejected', () {
      expect(
        parseVisual({
          'type': 'number_line',
          'caption': 'Too many ticks',
          'min': 0,
          'max': 100,
          'tickStep': 1,
        }),
        isNull,
      );
    });

    test('more than 6 number_line points is rejected', () {
      expect(
        parseVisual({
          'type': 'number_line',
          'caption': 'Too many points',
          'min': 0,
          'max': 10,
          'tickStep': 1,
          'points': List.generate(7, (i) => {'value': i}),
        }),
        isNull,
      );
    });

    test('more than 3 number_line intervals is rejected', () {
      expect(
        parseVisual({
          'type': 'number_line',
          'caption': 'Too many intervals',
          'min': 0,
          'max': 10,
          'tickStep': 1,
          'intervals': List.generate(4, (i) => {'from': i, 'to': i + 1}),
        }),
        isNull,
      );
    });

    test('a point value NaN (encoded as a non-numeric string) is rejected', () {
      expect(
        parseVisual({
          'type': 'number_line',
          'caption': 'Not a number',
          'min': 0,
          'max': 10,
          'tickStep': 1,
          'points': [
            {'value': 'NaN'},
          ],
        }),
        isNull,
      );
    });

    test('a point far outside min/max (beyond the 10% tolerance) is rejected', () {
      expect(
        parseVisual({
          'type': 'number_line',
          'caption': 'Point out of range',
          'min': 0,
          'max': 10,
          'tickStep': 1,
          'points': [
            {'value': 1000},
          ],
        }),
        isNull,
      );
    });

    test('xMin >= xMax on a function_graph is rejected', () {
      expect(
        parseVisual({
          'type': 'function_graph',
          'caption': 'Bad x range',
          'xMin': 5,
          'xMax': 5,
          'yMin': -5,
          'yMax': 5,
        }),
        isNull,
      );
    });

    test('a function_graph expr with a disallowed identifier is rejected', () {
      expect(
        parseVisual({
          'type': 'function_graph',
          'caption': 'Bad expression',
          'xMin': -5,
          'xMax': 5,
          'yMin': -5,
          'yMax': 5,
          'functions': [
            {'expr': 'System'},
          ],
        }),
        isNull,
      );
    });

    test('a function_graph expr over 80 characters is rejected', () {
      expect(
        parseVisual({
          'type': 'function_graph',
          'caption': 'Too long',
          'xMin': -5,
          'xMax': 5,
          'yMin': -5,
          'yMax': 5,
          'functions': [
            {'expr': '${'x+' * 40}x'},
          ],
        }),
        isNull,
      );
    });

    test('more than 3 function_graph functions is rejected', () {
      expect(
        parseVisual({
          'type': 'function_graph',
          'caption': 'Too many functions',
          'xMin': -5,
          'xMax': 5,
          'yMin': -5,
          'yMax': 5,
          'functions': List.generate(4, (i) => {'expr': 'x + $i'}),
        }),
        isNull,
      );
    });

    test('more than 5 function_graph points is rejected', () {
      expect(
        parseVisual({
          'type': 'function_graph',
          'caption': 'Too many points',
          'xMin': -5,
          'xMax': 5,
          'yMin': -5,
          'yMax': 5,
          'points': List.generate(6, (i) => {'x': i, 'y': i}),
        }),
        isNull,
      );
    });

    test('a step of 0 is rejected (steps are 1-based)', () {
      expect(
        parseVisual({
          'type': 'number_line',
          'caption': 'Step zero',
          'step': 0,
          'min': 0,
          'max': 10,
          'tickStep': 1,
        }),
        isNull,
      );
    });

    test('a step number parses even when larger than any real step '
        '(placement, not validation, decides the fallback)', () {
      final spec = parseVisual({
        'type': 'number_line',
        'caption': 'Step out of range',
        'step': 99,
        'min': 0,
        'max': 10,
        'tickStep': 1,
      });
      expect(spec, isNotNull);
      expect(spec!.step, 99);
    });
  });

  group('parseVisual bar_model', () {
    test('a valid bar_model parses with every field', () {
      final spec = parseVisual({
        'type': 'bar_model',
        'caption': 'Ben has 3 times as many stickers as Amy',
        'unit': 'stickers',
        'bars': [
          {
            'label': 'Amy',
            'segments': [
              {'value': 4, 'label': '4'},
            ],
          },
          {
            'label': 'Ben',
            'segments': [
              {'value': 4, 'label': '4'},
              {'value': 4, 'label': '4'},
              {'value': 4, 'label': '4'},
            ],
          },
        ],
      });

      expect(spec, isA<BarModelVisual>());
      final bar = spec as BarModelVisual;
      expect(bar.unit, 'stickers');
      expect(bar.bars, hasLength(2));
      expect(bar.bars[0].label, 'Amy');
      expect(bar.bars[1].segments, hasLength(3));
    });

    test(
      'an old history row with a total field still parses, and the total is never read',
      () {
        final spec = parseVisual({
          'type': 'bar_model',
          'caption': 'Ben has 3 times as many stickers as Amy',
          'total': '16',
          'bars': [
            {
              'label': 'Amy',
              'segments': [
                {'value': 4, 'label': 'Amy'},
              ],
            },
            {
              'label': 'Ben',
              'segments': [
                {'value': 12, 'label': 'Ben'},
              ],
            },
          ],
        });

        expect(spec, isA<BarModelVisual>());
        final bar = spec as BarModelVisual;
        expect(bar.bars, hasLength(2));
      },
    );

    test(
      'a single bar bracket total is computed by the app from the segment values',
      () {
        final spec = parseVisual({
          'type': 'bar_model',
          'caption': 'Splitting 120 AED in the ratio 3 to 5',
          'unit': 'AED',
          'bars': [
            {
              'segments': [
                {'value': 45, 'label': 'Share A'},
                {'value': 75, 'label': 'Share B'},
              ],
            },
          ],
        });

        expect(spec, isA<BarModelVisual>());
        final bar = spec as BarModelVisual;
        expect(bar.unit, 'AED');
        final sum = bar.bars.single.segments.fold(
          0.0,
          (s, seg) => s + seg.value,
        );
        expect(sum, 120);
      },
    );

    test('a bar_model with no bars at all is rejected', () {
      expect(
        parseVisual({
          'type': 'bar_model',
          'caption': 'No bars',
          'bars': <Map<String, dynamic>>[],
        }),
        isNull,
      );
    });

    test('more than 4 bars is rejected', () {
      expect(
        parseVisual({
          'type': 'bar_model',
          'caption': 'Too many bars',
          'bars': List.generate(
            5,
            (i) => {
              'segments': [
                {'value': 1, 'label': 'x'},
              ],
            },
          ),
        }),
        isNull,
      );
    });

    test('more than 5 segments in one bar is rejected', () {
      expect(
        parseVisual({
          'type': 'bar_model',
          'caption': 'Too many segments',
          'bars': [
            {
              'segments': List.generate(
                6,
                (i) => {'value': 1, 'label': 'x'},
              ),
            },
          ],
        }),
        isNull,
      );
    });

    test('a non-finite segment value is rejected', () {
      expect(
        parseVisual({
          'type': 'bar_model',
          'caption': 'Bad value',
          'bars': [
            {
              'segments': [
                {'value': 'NaN', 'label': 'x'},
              ],
            },
          ],
        }),
        isNull,
      );
    });

    test('a zero or negative segment value is rejected', () {
      expect(
        parseVisual({
          'type': 'bar_model',
          'caption': 'Zero value',
          'bars': [
            {
              'segments': [
                {'value': 0, 'label': 'x'},
              ],
            },
          ],
        }),
        isNull,
      );
      expect(
        parseVisual({
          'type': 'bar_model',
          'caption': 'Negative value',
          'bars': [
            {
              'segments': [
                {'value': -2, 'label': 'x'},
              ],
            },
          ],
        }),
        isNull,
      );
    });

    test(
      'a segment below 1 percent of the largest bar is rejected',
      () {
        expect(
          parseVisual({
            'type': 'bar_model',
            'caption': 'Sliver segment',
            'bars': [
              {
                'segments': [
                  {'value': 0.5, 'label': 'tiny'},
                ],
              },
              {
                'segments': [
                  {'value': 1000, 'label': 'huge'},
                ],
              },
            ],
          }),
          isNull,
        );
      },
    );

    test('a segment label of 16 characters is accepted', () {
      final spec = parseVisual({
        'type': 'bar_model',
        'caption': 'Segment label at the limit',
        'bars': [
          {
            'segments': [
              {'value': 1, 'label': 'exactly 16 chars'},
            ],
          },
        ],
      });

      expect(spec, isA<BarModelVisual>());
    });

    test('a segment label over 16 characters is rejected', () {
      expect(
        parseVisual({
          'type': 'bar_model',
          'caption': 'Long segment label',
          'bars': [
            {
              'segments': [
                {'value': 1, 'label': 'way too long for a segment'},
              ],
            },
          ],
        }),
        isNull,
      );
    });

    test('a bar label over 16 characters is rejected', () {
      expect(
        parseVisual({
          'type': 'bar_model',
          'caption': 'Long bar label',
          'bars': [
            {
              'label': 'this label is much too long',
              'segments': [
                {'value': 1, 'label': 'x'},
              ],
            },
          ],
        }),
        isNull,
      );
    });

    test('a unit over 8 characters is rejected', () {
      expect(
        parseVisual({
          'type': 'bar_model',
          'caption': 'Long unit',
          'unit': 'kilometers',
          'bars': [
            {
              'segments': [
                {'value': 1, 'label': 'x'},
              ],
            },
          ],
        }),
        isNull,
      );
    });
  });

  group('parseVisual table', () {
    test('a valid table parses with every field', () {
      final spec = parseVisual({
        'type': 'table',
        'caption': 'Comparing the two phone plans',
        'columns': ['Plan', 'Monthly cost', 'Data'],
        'rows': [
          ['Basic', '10 dollars', '2 GB'],
          ['Premium', '25 dollars', '10 GB'],
        ],
        'highlightRow': 1,
        'highlightColumn': 1,
      });

      expect(spec, isA<TableVisual>());
      final table = spec as TableVisual;
      expect(table.columns, ['Plan', 'Monthly cost', 'Data']);
      expect(table.rows, hasLength(2));
      expect(table.highlightRow, 1);
      expect(table.highlightColumn, 1);
    });

    test('fewer than 2 columns is rejected', () {
      expect(
        parseVisual({
          'type': 'table',
          'caption': 'One column',
          'columns': ['Only'],
          'rows': [
            ['x'],
          ],
        }),
        isNull,
      );
    });

    test('more than 4 columns is rejected', () {
      expect(
        parseVisual({
          'type': 'table',
          'caption': 'Too many columns',
          'columns': ['A', 'B', 'C', 'D', 'E'],
          'rows': [
            ['1', '2', '3', '4', '5'],
          ],
        }),
        isNull,
      );
    });

    test('a column header over 16 characters is rejected', () {
      expect(
        parseVisual({
          'type': 'table',
          'caption': 'Long column',
          'columns': ['A', 'this header is much too long'],
          'rows': [
            ['1', '2'],
          ],
        }),
        isNull,
      );
    });

    test('no rows at all is rejected', () {
      expect(
        parseVisual({
          'type': 'table',
          'caption': 'No rows',
          'columns': ['A', 'B'],
          'rows': <List<String>>[],
        }),
        isNull,
      );
    });

    test('more than 6 rows is rejected', () {
      expect(
        parseVisual({
          'type': 'table',
          'caption': 'Too many rows',
          'columns': ['A', 'B'],
          'rows': List.generate(7, (i) => ['$i', '$i']),
        }),
        isNull,
      );
    });

    test('a row whose length does not match the column count is rejected', () {
      expect(
        parseVisual({
          'type': 'table',
          'caption': 'Mismatched row',
          'columns': ['A', 'B', 'C'],
          'rows': [
            ['1', '2'],
          ],
        }),
        isNull,
      );
    });

    test('a cell over 20 characters is rejected', () {
      expect(
        parseVisual({
          'type': 'table',
          'caption': 'Long cell',
          'columns': ['A', 'B'],
          'rows': [
            ['1', 'this cell is much too long to fit'],
          ],
        }),
        isNull,
      );
    });

    test('an out-of-range highlightRow is rejected', () {
      expect(
        parseVisual({
          'type': 'table',
          'caption': 'Bad highlight row',
          'columns': ['A', 'B'],
          'rows': [
            ['1', '2'],
          ],
          'highlightRow': 5,
        }),
        isNull,
      );
    });

    test('an out-of-range highlightColumn is rejected', () {
      expect(
        parseVisual({
          'type': 'table',
          'caption': 'Bad highlight column',
          'columns': ['A', 'B'],
          'rows': [
            ['1', '2'],
          ],
          'highlightColumn': 5,
        }),
        isNull,
      );
    });

    test('a negative highlightRow is rejected', () {
      expect(
        parseVisual({
          'type': 'table',
          'caption': 'Negative highlight',
          'columns': ['A', 'B'],
          'rows': [
            ['1', '2'],
          ],
          'highlightRow': -1,
        }),
        isNull,
      );
    });
  });

  group('parseVisual reaction_scheme', () {
    test('a valid reaction_scheme parses with every field', () {
      final spec = parseVisual({
        'type': 'reaction_scheme',
        'caption': 'Neutralising hydrochloric acid with sodium hydroxide',
        'reactants': [
          {'formula': 'HCl'},
          {'formula': 'NaOH'},
        ],
        'products': [
          {'formula': 'NaCl'},
          {'formula': 'H2O', 'name': 'water'},
        ],
        'conditions': 'aqueous',
        'below': 'room temperature',
        'arrow': 'equilibrium',
      });

      expect(spec, isA<ReactionSchemeVisual>());
      final reaction = spec as ReactionSchemeVisual;
      expect(reaction.reactants, hasLength(2));
      expect(reaction.products, hasLength(2));
      expect(reaction.products[1].name, 'water');
      expect(reaction.conditions, 'aqueous');
      expect(reaction.below, 'room temperature');
      expect(reaction.arrow, ReactionArrow.equilibrium);
    });

    test('the default arrow is forward', () {
      final spec = parseVisual({
        'type': 'reaction_scheme',
        'caption': 'Default arrow',
        'reactants': [
          {'formula': 'A'},
        ],
        'products': [
          {'formula': 'B'},
        ],
      });
      expect((spec as ReactionSchemeVisual).arrow, ReactionArrow.forward);
    });

    test('no reactants at all is rejected', () {
      expect(
        parseVisual({
          'type': 'reaction_scheme',
          'caption': 'No reactants',
          'reactants': <Map<String, dynamic>>[],
          'products': [
            {'formula': 'B'},
          ],
        }),
        isNull,
      );
    });

    test('more than 3 reactants is rejected', () {
      expect(
        parseVisual({
          'type': 'reaction_scheme',
          'caption': 'Too many reactants',
          'reactants': List.generate(4, (i) => {'formula': 'A$i'}),
          'products': [
            {'formula': 'B'},
          ],
        }),
        isNull,
      );
    });

    test('more than 3 products is rejected', () {
      expect(
        parseVisual({
          'type': 'reaction_scheme',
          'caption': 'Too many products',
          'reactants': [
            {'formula': 'A'},
          ],
          'products': List.generate(4, (i) => {'formula': 'B$i'}),
        }),
        isNull,
      );
    });

    test('a formula with a disallowed character is rejected', () {
      expect(
        parseVisual({
          'type': 'reaction_scheme',
          'caption': 'Bad formula',
          'reactants': [
            {'formula': 'A;B'},
          ],
          'products': [
            {'formula': 'C'},
          ],
        }),
        isNull,
      );
    });

    test('a formula over 24 characters is rejected', () {
      expect(
        parseVisual({
          'type': 'reaction_scheme',
          'caption': 'Too long',
          'reactants': [
            {'formula': 'A' * 25},
          ],
          'products': [
            {'formula': 'B'},
          ],
        }),
        isNull,
      );
    });

    test('a species name over 16 characters is rejected', () {
      expect(
        parseVisual({
          'type': 'reaction_scheme',
          'caption': 'Long name',
          'reactants': [
            {'formula': 'A', 'name': 'this name is much too long'},
          ],
          'products': [
            {'formula': 'B'},
          ],
        }),
        isNull,
      );
    });

    test('conditions over 30 characters is rejected', () {
      expect(
        parseVisual({
          'type': 'reaction_scheme',
          'caption': 'Long conditions',
          'reactants': [
            {'formula': 'A'},
          ],
          'products': [
            {'formula': 'B'},
          ],
          'conditions': 'x' * 31,
        }),
        isNull,
      );
    });

    test('an unknown arrow value is rejected', () {
      expect(
        parseVisual({
          'type': 'reaction_scheme',
          'caption': 'Bad arrow',
          'reactants': [
            {'formula': 'A'},
          ],
          'products': [
            {'formula': 'B'},
          ],
          'arrow': 'sideways',
        }),
        isNull,
      );
    });
  });

  group('a Problem Breakdown still parses when the picture is dropped', () {
    test('an invalid bar_model picture is dropped but the breakdown still parses', () {
      const text = '''
### Key idea
Idea.

### Step 1: Do it
Body.

### Result
The answer.

### Summary
Why it works.

```milestone-quickcheck
{"questions": [{"question": "Q", "choices": ["A", "B", "C", "D"], "correctIndex": 0, "explanation": "E"}]}
```
```milestone-visual
{"type": "bar_model", "caption": "Bad", "bars": []}
```
''';
      final result = parseCoachResponse(text);
      expect(result.breakdown, isNotNull);
      expect(result.breakdown!.visual, isNull);
      expect(result.displayMarkdown, isNot(contains('milestone-visual')));
    });
  });

  group('visualShowsAfterResult and visualBelongsToStep', () {
    const visual = NumberLineVisual(
      caption: 'c',
      step: 2,
      min: 0,
      max: 10,
      tickStep: 1,
    );
    const visualNoStep = NumberLineVisual(
      caption: 'c',
      min: 0,
      max: 10,
      tickStep: 1,
    );

    test('null visual never shows anywhere', () {
      expect(visualShowsAfterResult(null, 3), isFalse);
      expect(visualBelongsToStep(null, 1, 3), isFalse);
    });

    test('no step number shows after Result, not inside any step', () {
      expect(visualShowsAfterResult(visualNoStep, 3), isTrue);
      expect(visualBelongsToStep(visualNoStep, 1, 3), isFalse);
    });

    test('a valid step number shows inside that step only', () {
      expect(visualShowsAfterResult(visual, 3), isFalse);
      expect(visualBelongsToStep(visual, 2, 3), isTrue);
      expect(visualBelongsToStep(visual, 1, 3), isFalse);
      expect(visualBelongsToStep(visual, 3, 3), isFalse);
    });

    test('a step number beyond the real step count falls back to after Result', () {
      const outOfRange = NumberLineVisual(
        caption: 'c',
        step: 99,
        min: 0,
        max: 10,
        tickStep: 1,
      );
      expect(visualShowsAfterResult(outOfRange, 3), isTrue);
      expect(visualBelongsToStep(outOfRange, 1, 3), isFalse);
      expect(visualBelongsToStep(outOfRange, 2, 3), isFalse);
      expect(visualBelongsToStep(outOfRange, 3, 3), isFalse);
    });
  });

  group('parseCoachResponse with a milestone-visual fence', () {
    const breakdownText = r'''
### Key idea
Numbers greater than 2 work.

### Step 1: Write the inequality
$$x > 2$$

### Result
x is greater than 2.

### Summary
Any number past 2 satisfies it.
''';

    test('a valid number_line fence after quick check is parsed and both fences are stripped', () {
      final text =
          '$breakdownText\n'
          '```milestone-quickcheck\n'
          '{"questions": [{"question": "Q", "choices": ["A", "B", "C", "D"], "correctIndex": 0, "explanation": "E"}]}\n'
          '```\n'
          '```milestone-visual\n'
          '{"type": "number_line", "caption": "x is greater than 2", "step": 1, "min": -5, "max": 10, "tickStep": 1}\n'
          '```\n';

      final result = parseCoachResponse(text);

      expect(result.displayMarkdown, isNot(contains('milestone-visual')));
      expect(result.displayMarkdown, isNot(contains('milestone-quickcheck')));
      expect(result.breakdown, isNotNull);
      expect(result.breakdown!.visual, isA<NumberLineVisual>());
      expect((result.breakdown!.visual as NumberLineVisual).step, 1);
    });

    test('an invalid visual fence (bad JSON) is dropped but the breakdown still parses', () {
      final text =
          '$breakdownText\n'
          '```milestone-quickcheck\n'
          '{"questions": [{"question": "Q", "choices": ["A", "B", "C", "D"], "correctIndex": 0, "explanation": "E"}]}\n'
          '```\n'
          '```milestone-visual\n'
          '{not valid json at all}\n'
          '```\n';

      final result = parseCoachResponse(text);

      expect(result.breakdown, isNotNull);
      expect(result.breakdown!.visual, isNull);
      expect(result.displayMarkdown, isNot(contains('milestone-visual')));
    });

    test('a half-streamed visual fence after a complete quick check fence never shows as raw text', () {
      final text =
          '$breakdownText\n'
          '```milestone-quickcheck\n'
          '{"questions": [{"question": "Q", "choices": ["A", "B", "C", "D"], "correctIndex": 0, "explanation": "E"}]}\n'
          '```\n'
          '```milestone-visual\n'
          '{"type": "number_line", "caption": "Partial';

      final result = parseCoachResponse(text);

      expect(result.breakdown, isNotNull);
      expect(result.breakdown!.visual, isNull);
      expect(result.displayMarkdown, isNot(contains('milestone-visual')));
      expect(result.displayMarkdown, isNot(contains('Partial')));
    });

    test('no visual fence at all leaves breakdown.visual null and does not affect quick check', () {
      final text =
          '$breakdownText\n'
          '```milestone-quickcheck\n'
          '{"questions": [{"question": "Q", "choices": ["A", "B", "C", "D"], "correctIndex": 0, "explanation": "E"}]}\n'
          '```\n';

      final result = parseCoachResponse(text);

      expect(result.quickCheck, isNotNull);
      expect(result.breakdown, isNotNull);
      expect(result.breakdown!.visual, isNull);
    });
  });
}
