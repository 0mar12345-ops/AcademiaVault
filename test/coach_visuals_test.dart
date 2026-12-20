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
      'the number_line painted area is about 150px tall, the function_graph about 260px',
      (tester) async {
        await pumpCard(tester, numberLine, const Size(360, 800));
        final lineHeight = tester
            .getSize(find.byKey(const Key('visualPictureBox')))
            .height;
        expect(lineHeight, closeTo(150, 1));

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
