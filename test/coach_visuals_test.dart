import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/utils/coach_response_parser.dart';
import 'package:milestone_os/widgets/coach_cards.dart';
import 'package:milestone_os/widgets/coach_visuals.dart';

void main() {
  const numberLine = NumberLineVisual(
    caption: 'x is greater than 2',
    min: -5,
    max: 10,
    tickStep: 1,
    points: [NumberLinePoint(value: 2, label: '2', filled: false)],
    intervals: [NumberLineInterval(from: 2, toOpen: false, fromOpen: true)],
  );

  const functionGraph = FunctionGraphVisual(
    caption: 'Where the two lines cross',
    xMin: -5,
    xMax: 5,
    yMin: -5,
    yMax: 5,
    functions: [GraphFunction(expr: 'x^2', label: 'y = x^2')],
    points: [GraphPoint(x: 1, y: 1, label: 'Crossing point')],
  );

  Future<void> pumpCard(
    WidgetTester tester,
    VisualSpec spec,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: CoachVisualCard(spec: spec)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('CoachVisualCard', () {
    testWidgets('a number_line picture renders with no overflow at 360px', (
      tester,
    ) async {
      await pumpCard(tester, numberLine, const Size(360, 800));
      expect(tester.takeException(), isNull);
      expect(find.text('Picture'), findsOneWidget);
    });

    testWidgets('a number_line picture renders with no overflow at 1024px', (
      tester,
    ) async {
      await pumpCard(tester, numberLine, const Size(1024, 800));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'the number_line painted area is shorter with no interval than with '
      'one, and the function_graph stays about 260px',
      (tester) async {
        await pumpCard(tester, numberLine, const Size(360, 800));
        final withIntervalHeight = tester
            .getSize(find.byKey(const Key('visualPictureBox')))
            .height;
        expect(withIntervalHeight, closeTo(96, 1));

        const bareLine = NumberLineVisual(
          caption: 'A plain number line',
          min: -5,
          max: 10,
          tickStep: 1,
        );
        await pumpCard(tester, bareLine, const Size(360, 800));
        final noIntervalHeight = tester
            .getSize(find.byKey(const Key('visualPictureBox')))
            .height;
        expect(noIntervalHeight, closeTo(80, 1));
        expect(noIntervalHeight, lessThan(withIntervalHeight));

        await pumpCard(tester, functionGraph, const Size(360, 800));
        final graphHeight = tester
            .getSize(find.byKey(const Key('visualPictureBox')))
            .height;
        expect(graphHeight, closeTo(260, 1));
      },
    );

    testWidgets('a function_graph picture renders with no overflow at 360px', (
      tester,
    ) async {
      await pumpCard(tester, functionGraph, const Size(360, 800));
      expect(tester.takeException(), isNull);
      expect(find.text('Picture'), findsOneWidget);
    });

    testWidgets(
      'a function_graph picture renders with no overflow at 1024px',
      (tester) async {
        await pumpCard(tester, functionGraph, const Size(1024, 800));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('the Semantics label equals the caption', (tester) async {
      await pumpCard(tester, numberLine, const Size(360, 800));
      // Matches twice: the explicit Semantics wrapper around the painted
      // picture (the one under test), and the plain caption Text shown
      // underneath it, which exposes the same string as its own implicit
      // semantics node. Both are expected; only the first is asserted on.
      final matches = find.bySemanticsLabel('x is greater than 2');
      expect(matches, findsAtLeastNWidgets(1));
      final semantics = tester.getSemantics(matches.first);
      expect(semantics.label, 'x is greater than 2');
    });

    testWidgets(
      'a function_graph with an unlabelled function and point still renders',
      (tester) async {
        const plain = FunctionGraphVisual(
          caption: 'A plain parabola',
          xMin: -5,
          xMax: 5,
          yMin: -5,
          yMax: 5,
          functions: [GraphFunction(expr: 'x^2')],
        );
        await pumpCard(tester, plain, const Size(360, 800));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('a number_line with unbounded intervals (arrows) renders', (
      tester,
    ) async {
      const unbounded = NumberLineVisual(
        caption: 'x is less than or equal to 3',
        min: -5,
        max: 10,
        tickStep: 1,
        intervals: [NumberLineInterval(to: 3, toOpen: false)],
      );
      await pumpCard(tester, unbounded, const Size(360, 800));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'a function_graph only shows axis labels that are exact multiples '
      'of the tick interval, not extra labels at the range ends',
      (tester) async {
        // -5..5 with niceTickInterval(-5, 5) gives an interval of 2, so
        // the range ends (-5 and 5) are not multiples of 2 and must not
        // get their own label, unlike before this fix.
        await pumpCard(tester, functionGraph, const Size(360, 800));
        expect(tester.takeException(), isNull);
        expect(find.text('-5'), findsNothing);
        expect(find.text('5'), findsNothing);
        // -4, 0, and 4 are each a multiple of the interval, and both axes
        // share the same -5..5 range and interval here, so each label may
        // legitimately appear on both axes.
        expect(find.text('-4'), findsWidgets);
        expect(find.text('0'), findsWidgets);
        expect(find.text('4'), findsWidgets);
      },
    );
  });

  group('CoachVisualCard bar_model', () {
    const barModel = BarModelVisual(
      caption: 'Ben has 3 times as many stickers as Amy',
      bars: [
        BarModelBar(
          label: 'Amy',
          segments: [BarSegment(value: 4, label: 'Amy')],
        ),
        BarModelBar(
          label: 'Ben',
          segments: [
            BarSegment(value: 4, label: 'Ben'),
            BarSegment(value: 4, label: 'Ben'),
            BarSegment(value: 4, label: 'Ben'),
          ],
        ),
      ],
    );

    testWidgets('renders with no overflow at 360px and 1024px', (
      tester,
    ) async {
      await pumpCard(tester, barModel, const Size(360, 800));
      expect(tester.takeException(), isNull);
      expect(find.text('Picture'), findsOneWidget);

      await pumpCard(tester, barModel, const Size(1024, 800));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the Semantics label equals the caption', (tester) async {
      await pumpCard(tester, barModel, const Size(360, 800));
      final matches = find.bySemanticsLabel(
        'Ben has 3 times as many stickers as Amy',
      );
      expect(matches, findsAtLeastNWidgets(1));
    });

    testWidgets(
      'a label that does not fit its segment is hidden, never overflows',
      (tester) async {
        const tinySegments = BarModelVisual(
          caption: 'A bar with one tiny sliver segment',
          bars: [
            BarModelBar(
              segments: [
                BarSegment(value: 1, label: 'tiny'),
                BarSegment(value: 99, label: 'a much bigger segment'),
              ],
            ),
          ],
        );
        await pumpCard(tester, tinySegments, const Size(360, 800));
        expect(tester.takeException(), isNull);
        // The 1-unit-wide sliver cannot fit "tiny" at a 360px width, so
        // it must not be drawn at all, while the picture as a whole still
        // renders without overflowing.
        expect(find.text('tiny'), findsNothing);
      },
    );

    testWidgets('each segment and the bar end total show the unit', (
      tester,
    ) async {
      const withUnit = BarModelVisual(
        caption: 'Splitting an amount in the ratio 3 to 5',
        unit: 'AED',
        bars: [
          BarModelBar(
            segments: [
              BarSegment(value: 45, label: 'Share A'),
              BarSegment(value: 75, label: 'Share B'),
            ],
          ),
        ],
      );
      await pumpCard(tester, withUnit, const Size(1024, 800));
      expect(tester.takeException(), isNull);
      expect(find.textContaining('45 AED'), findsOneWidget);
      expect(find.textContaining('75 AED'), findsOneWidget);
      // The bar's own end total shows the computed sum, and because there
      // is exactly one bar the bracket above it shows the same computed
      // sum too: both are the app's own number, never one the model wrote,
      // so they can never disagree with each other.
      expect(find.textContaining('120 AED'), findsNWidgets(2));
    });

    testWidgets('a bracket total is drawn only when there is one bar', (
      tester,
    ) async {
      const twoBarsWithUnit = BarModelVisual(
        caption: 'Comparing two totals',
        unit: 'AED',
        bars: [
          BarModelBar(
            segments: [
              BarSegment(value: 45, label: 'Share A'),
              BarSegment(value: 75, label: 'Share B'),
            ],
          ),
          BarModelBar(
            segments: [
              BarSegment(value: 10, label: 'Share C'),
              BarSegment(value: 20, label: 'Share D'),
            ],
          ),
        ],
      );
      await pumpCard(tester, twoBarsWithUnit, const Size(1024, 800));
      expect(tester.takeException(), isNull);
      // With two bars there is no single total to bracket, so each bar's
      // sum shows exactly once, as that bar's own end total.
      expect(find.textContaining('120 AED'), findsOneWidget);
      expect(find.textContaining('30 AED'), findsOneWidget);

      const singleBar = BarModelVisual(
        caption: 'One bar split into two shares',
        unit: 'AED',
        bars: [
          BarModelBar(
            segments: [
              BarSegment(value: 45, label: 'Share A'),
              BarSegment(value: 75, label: 'Share B'),
            ],
          ),
        ],
      );
      await pumpCard(tester, singleBar, const Size(1024, 800));
      expect(tester.takeException(), isNull);
      // With one bar the bracket above it duplicates the end total below,
      // so the computed sum now shows twice.
      expect(find.textContaining('120 AED'), findsNWidgets(2));
    });
  });

  group('CoachVisualCard table', () {
    const table = TableVisual(
      caption: 'Comparing the two phone plans',
      columns: ['Plan', 'Monthly cost', 'Data'],
      rows: [
        ['Basic', '10 dollars', '2 GB'],
        ['Premium', '25 dollars', '10 GB'],
      ],
      highlightRow: 1,
      highlightColumn: 1,
    );

    testWidgets('renders with no overflow at 360px and 1024px', (
      tester,
    ) async {
      await pumpCard(tester, table, const Size(360, 800));
      expect(tester.takeException(), isNull);
      expect(find.text('Plan'), findsOneWidget);
      expect(find.text('Premium'), findsOneWidget);

      await pumpCard(tester, table, const Size(1024, 800));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a highlighted row and column render without error', (
      tester,
    ) async {
      await pumpCard(tester, table, const Size(360, 800));
      expect(tester.takeException(), isNull);
      expect(find.text('25 dollars'), findsOneWidget);
    });

    testWidgets('the Semantics label equals the caption', (tester) async {
      await pumpCard(tester, table, const Size(360, 800));
      final matches = find.bySemanticsLabel('Comparing the two phone plans');
      expect(matches, findsAtLeastNWidgets(1));
    });
  });

  group('CoachVisualCard reaction_scheme', () {
    const reaction = ReactionSchemeVisual(
      caption: 'Neutralising hydrochloric acid with sodium hydroxide',
      reactants: [
        ReactionSpecies(formula: 'HCl'),
        ReactionSpecies(formula: 'NaOH'),
      ],
      products: [
        ReactionSpecies(formula: 'NaCl'),
        ReactionSpecies(formula: 'H2O', name: 'water'),
      ],
      conditions: 'aqueous',
    );

    testWidgets('renders with no overflow at 360px and 1024px', (
      tester,
    ) async {
      await pumpCard(tester, reaction, const Size(360, 800));
      expect(tester.takeException(), isNull);
      expect(find.text('Picture'), findsOneWidget);

      await pumpCard(tester, reaction, const Size(1024, 800));
      expect(tester.takeException(), isNull);
    });

    testWidgets('an equilibrium arrow renders without error', (tester) async {
      const equilibrium = ReactionSchemeVisual(
        caption: 'A reversible reaction',
        reactants: [ReactionSpecies(formula: 'A')],
        products: [ReactionSpecies(formula: 'B')],
        arrow: ReactionArrow.equilibrium,
      );
      await pumpCard(tester, equilibrium, const Size(360, 800));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the Semantics label equals the caption', (tester) async {
      await pumpCard(tester, reaction, const Size(360, 800));
      final matches = find.bySemanticsLabel(
        'Neutralising hydrochloric acid with sodium hydroxide',
      );
      expect(matches, findsAtLeastNWidgets(1));
    });
  });

  group('ProblemBreakdownView placement with a visual', () {
    final breakdownWithKeyIdeaVisual = ProblemBreakdown(
      keyIdea: 'Numbers greater than 2 work.',
      steps: const [
        BreakdownStep(title: 'Write the inequality', body: 'x > 2.'),
      ],
      result: 'x is greater than 2.',
      summary: 'Any number past 2 satisfies it.',
      visual: numberLine,
    );

    final breakdownWithStepVisual = ProblemBreakdown(
      keyIdea: 'Numbers greater than 2 work.',
      steps: const [
        BreakdownStep(title: 'Write the inequality', body: 'x > 2.'),
      ],
      result: 'x is greater than 2.',
      summary: 'Any number past 2 satisfies it.',
      visual: const NumberLineVisual(
        caption: 'x is greater than 2',
        step: 1,
        min: -5,
        max: 10,
        tickStep: 1,
      ),
    );

    Future<void> pumpBreakdown(
      WidgetTester tester,
      ProblemBreakdown breakdown,
    ) async {
      tester.view.physicalSize = const Size(360, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProblemBreakdownView(
                breakdown: breakdown,
                isHistory: true,
                stepHelpPaid: false,
                stepHelpRemaining: 10,
                stepHelpLimit: 10,
                onRequestStepHelp: (title, body) async => 'Another way.',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a visual with no step shows exactly once, after Result', (
      tester,
    ) async {
      await pumpBreakdown(tester, breakdownWithKeyIdeaVisual);
      expect(tester.takeException(), isNull);
      expect(find.byType(CoachVisualCard), findsOneWidget);

      // It must sit after Result (and after the step it belongs under),
      // not immediately after Key idea, so it never spoils the answer
      // before the student has worked through the steps.
      final stepY = tester
          .getTopLeft(find.text('Write the inequality'))
          .dy;
      final resultY = tester.getTopLeft(find.text('Result')).dy;
      final pictureY = tester.getTopLeft(find.text('Picture')).dy;
      expect(resultY, greaterThan(stepY));
      expect(pictureY, greaterThan(resultY));
    });

    testWidgets('a visual with a valid step shows exactly once, inside that step', (
      tester,
    ) async {
      await pumpBreakdown(tester, breakdownWithStepVisual);
      expect(tester.takeException(), isNull);
      expect(find.byType(CoachVisualCard), findsOneWidget);

      final stepY = tester
          .getTopLeft(find.text('Write the inequality'))
          .dy;
      final pictureY = tester.getTopLeft(find.text('Picture')).dy;
      expect(pictureY, greaterThan(stepY));
    });

    testWidgets('a visual whose step is out of range falls back to after Result', (
      tester,
    ) async {
      final outOfRange = ProblemBreakdown(
        keyIdea: breakdownWithStepVisual.keyIdea,
        steps: breakdownWithStepVisual.steps,
        result: breakdownWithStepVisual.result,
        summary: breakdownWithStepVisual.summary,
        visual: const NumberLineVisual(
          caption: 'x is greater than 2',
          step: 99,
          min: -5,
          max: 10,
          tickStep: 1,
        ),
      );
      await pumpBreakdown(tester, outOfRange);
      expect(tester.takeException(), isNull);
      expect(find.byType(CoachVisualCard), findsOneWidget);

      final resultY = tester.getTopLeft(find.text('Result')).dy;
      final pictureY = tester.getTopLeft(find.text('Picture')).dy;
      expect(pictureY, greaterThan(resultY));
    });

    testWidgets('no visual at all shows no picture card', (tester) async {
      final noVisual = ProblemBreakdown(
        keyIdea: breakdownWithStepVisual.keyIdea,
        steps: breakdownWithStepVisual.steps,
        result: breakdownWithStepVisual.result,
        summary: breakdownWithStepVisual.summary,
      );
      await pumpBreakdown(tester, noVisual);
      expect(find.byType(CoachVisualCard), findsNothing);
    });
  });

  group('a half-streamed milestone-visual fence never shows as raw text', () {
    testWidgets(
      'the raw fence marker and JSON never appear while still streaming',
      (tester) async {
        const partial =
            'Explanation so far.\n```milestone-visual\n{"type": "number_line", "caption": "Partial';
        final visibleText = stripOpenMilestoneFence(partial);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: Text(visibleText)),
          ),
        );

        expect(find.textContaining('milestone-visual'), findsNothing);
        expect(find.textContaining('Partial'), findsNothing);
        expect(find.text('Explanation so far.'), findsOneWidget);
      },
    );
  });
}
