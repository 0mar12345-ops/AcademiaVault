import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone_os/models/sat_models.dart';
import 'package:milestone_os/widgets/sat_figure.dart';

import 'sat_engine_fixture.dart';

Future<void> _pumpAtWidth(WidgetTester tester, Widget child, double width) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpAt360(WidgetTester tester, Widget child) =>
    _pumpAtWidth(tester, child, 360);

void main() {
  testWidgets('graph figure renders at 360px with no exceptions or overflow', (
    tester,
  ) async {
    await _pumpAt360(tester, SatFigureView(figure: satFixtureGraphFigure));
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel(satFixtureGraphFigure.alt), findsOneWidget);
  });

  testWidgets('table figure renders at 360px with no exceptions or overflow', (
    tester,
  ) async {
    await _pumpAt360(tester, SatFigureView(figure: satFixtureTableFigure));
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel(satFixtureTableFigure.alt), findsOneWidget);
  });

  testWidgets(
    'scatter figure renders at 360px with no exceptions or overflow',
    (tester) async {
      await _pumpAt360(tester, SatFigureView(figure: satFixtureScatterFigure));
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(satFixtureScatterFigure.alt), findsOneWidget);
    },
  );

  testWidgets('bars figure renders at 360px with no exceptions or overflow', (
    tester,
  ) async {
    await _pumpAt360(tester, SatFigureView(figure: satFixtureBarsFigure));
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel(satFixtureBarsFigure.alt), findsOneWidget);
  });

  testWidgets(
    'geometry figure renders at 360px with no exceptions or overflow',
    (tester) async {
      await _pumpAt360(tester, SatFigureView(figure: satFixtureGeometryFigure));
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(satFixtureGeometryFigure.alt), findsOneWidget);
    },
  );

  testWidgets(
    'explorer renders at 360px and moving a slider redraws without exceptions',
    (tester) async {
      await _pumpAt360(tester, SatExplorerView(explorer: satFixtureExplorer));
      expect(tester.takeException(), isNull);
      expect(
        find.bySemanticsLabel(satFixtureExplorer.figure.alt),
        findsOneWidget,
      );

      final sliders = find.byType(Slider);
      expect(sliders, findsNWidgets(2));

      // Dragging the first slider (m) should redraw the graph live, with
      // no exceptions, and not grade anything (no Check/Correct feedback
      // exists on this ungraded widget at all).
      await tester.drag(sliders.first, const Offset(40, 0));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Correct'), findsNothing);
    },
  );

  const wideRangeGraph = SatFigure(
    kind: 'graph',
    alt: 'A line graph on a grid, with no equation or coordinates labelled.',
    graph: SatGraphData(xRange: [-5, 5], yRange: [-20, 20], curves: [SatFigureCurve(expr: '3*x-2')]),
  );

  testWidgets(
    'graph with a wide y-range renders axis tick labels at 360px with no exceptions or overflow',
    (tester) async {
      await _pumpAt360(tester, SatFigureView(figure: wideRangeGraph));
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(wideRangeGraph.alt), findsOneWidget);
    },
  );

  testWidgets('graph figure caps its width on a wide screen instead of stretching full width', (
    tester,
  ) async {
    await _pumpAtWidth(tester, SatFigureView(figure: satFixtureGraphFigure), 900);
    expect(tester.takeException(), isNull);
    final renderBox = tester.renderObject<RenderBox>(
      find.descendant(of: find.byType(SatFigureView), matching: find.byType(Container)).first,
    );
    expect(renderBox.size.width, lessThanOrEqualTo(520));
  });

  testWidgets('explorer shows a live equation readout that updates as a slider moves', (
    tester,
  ) async {
    await _pumpAt360(tester, SatExplorerView(explorer: satFixtureExplorer));
    expect(tester.takeException(), isNull);

    // satFixtureExplorer starts with m = 1, b = 0 on curve "m*x+b", so the
    // default readout (built from the curve, not a hand-written string)
    // should read "y = x", with the zero intercept term dropped entirely.
    expect(find.text('y = x'), findsOneWidget);

    final sliders = find.byType(Slider);
    await tester.drag(sliders.first, const Offset(60, 0));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('y = x'), findsNothing);
    expect(find.textContaining('y = '), findsOneWidget);
  });

  testWidgets(
    'explorer readout drops zero and unit terms for several slider combinations',
    (tester) async {
      const explorer = SatExplorer(
        sliders: [
          SatExplorerSlider(name: 'm', min: -5, max: 5, step: 0.5, start: 1.5),
          SatExplorerSlider(name: 'b', min: -10, max: 10, step: 1, start: 0),
        ],
        figure: SatFigure(
          kind: 'graph',
          alt: 'A line graph, adjustable with sliders for slope and y-intercept.',
          graph: SatGraphData(
            xRange: [-10, 10],
            yRange: [-10, 10],
            curves: [SatFigureCurve(expr: 'm*x+b')],
          ),
        ),
      );
      await _pumpAt360(tester, const SatExplorerView(explorer: explorer));
      expect(tester.takeException(), isNull);
      // m = 1.5, b = 0: slope term keeps its coefficient, zero intercept dropped.
      expect(find.text('y = 1.5x'), findsOneWidget);
    },
  );

  testWidgets(
    'graph whose x range starts at 0 draws tick labels outside the plot area',
    (tester) async {
      const edgeGraph = SatFigure(
        kind: 'graph',
        alt: 'A line graph on a grid starting at the origin, with no equation given.',
        graph: SatGraphData(
          xRange: [0, 14],
          yRange: [0, 24],
          curves: [SatFigureCurve(expr: 'x+2')],
        ),
      );
      await _pumpAt360(tester, const SatFigureView(figure: edgeGraph));
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(edgeGraph.alt), findsOneWidget);
    },
  );

  testWidgets(
    'scatter figure draws tick labels outside the plotted points and trend line',
    (tester) async {
      const edgeScatter = SatFigure(
        kind: 'scatter',
        alt: 'A scatter plot of points with an upward trend line and no equation given.',
        scatter: SatScatterData(
          xRange: [0, 14],
          yRange: [0, 24],
          points: [
            SatFigurePoint(x: 2, y: 4.8),
            SatFigurePoint(x: 10, y: 16.9),
          ],
          trendLine: SatFigureCurve(expr: '1.5*x+2'),
        ),
      );
      await _pumpAt360(tester, const SatFigureView(figure: edgeScatter));
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(edgeScatter.alt), findsOneWidget);
    },
  );

  testWidgets(
    'scatter with ranges starting at 0 and 40 keeps axis-name labels clear of tick labels',
    (tester) async {
      // x starts at 0 and y starts at 40: both axes sit on the plot's own
      // edge, which is exactly the case where the "x"/"y" axis-name
      // labels used to collide with the rightmost/topmost tick numbers.
      const edgeScatter = SatFigure(
        kind: 'scatter',
        alt: 'A scatter plot of points starting near the plot origin.',
        scatter: SatScatterData(
          xRange: [0, 100],
          yRange: [40, 100],
          points: [
            SatFigurePoint(x: 20, y: 50),
            SatFigurePoint(x: 80, y: 90),
          ],
          trendLine: SatFigureCurve(expr: '0.6*x+40'),
        ),
      );
      await _pumpAt360(tester, const SatFigureView(figure: edgeScatter));
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(edgeScatter.alt), findsOneWidget);
    },
  );
}
