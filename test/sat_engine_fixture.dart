/// Shared fixture content for the "engine batch" tests: typed numeric
/// answers, the five figure kinds, and an explorer. Not under assets/sat
/// (so tools/sat/verify_sat.py and the real app never see it) and not
/// named *_test.dart (so `flutter test` does not try to run it on its
/// own) — imported by sat_lesson_screen_test.dart and sat_figure_test.dart.
library;

import 'package:milestone_os/models/sat_models.dart';

const satFixtureGraphFigure = SatFigure(
  kind: 'graph',
  alt: 'A line graph of y = 2x + 1, with the point (1, 3) marked on it.',
  graph: SatGraphData(
    xRange: [-5, 5],
    yRange: [-5, 10],
    curves: [SatFigureCurve(expr: '2*x+1', label: 'y = 2x + 1')],
    points: [SatFigurePoint(x: 1, y: 3, label: 'A', onCurve: 0)],
    shade: SatFigureShade(curve: 0, from: -2, to: 2, above: false),
  ),
);

const satFixtureTableFigure = SatFigure(
  kind: 'table',
  alt: 'A table of x and y values: (1, 2), (2, 4), (3, 6).',
  table: SatTableData(
    headers: ['x', 'y'],
    rows: [
      ['1', '2'],
      ['2', '4'],
      ['3', '6'],
    ],
  ),
);

const satFixtureScatterFigure = SatFigure(
  kind: 'scatter',
  alt: 'A scatter plot of five points with an upward trend line.',
  scatter: SatScatterData(
    xRange: [0, 10],
    yRange: [0, 10],
    points: [
      SatFigurePoint(x: 1, y: 2),
      SatFigurePoint(x: 3, y: 4),
      SatFigurePoint(x: 5, y: 5),
      SatFigurePoint(x: 7, y: 8),
      SatFigurePoint(x: 9, y: 9),
    ],
    trendLine: SatFigureCurve(expr: 'x+1'),
  ),
);

const satFixtureBarsFigure = SatFigure(
  kind: 'bars',
  alt: 'A bar chart of four category values: A is 3, B is 7, C is 5, D is 9.',
  bars: SatBarsData(labels: ['A', 'B', 'C', 'D'], values: [3, 7, 5, 9]),
);

const satFixtureGeometryFigure = SatFigure(
  kind: 'geometry',
  alt: 'A right triangle with vertices A, B, and C, right-angled at B.',
  geometry: SatGeometryData(
    points: {
      'A': SatGeometryPoint(label: 'A', x: 0, y: 0),
      'B': SatGeometryPoint(label: 'B', x: 4, y: 0),
      'C': SatGeometryPoint(label: 'C', x: 4, y: 3),
    },
    polygons: [SatGeometryPolygon(points: ['A', 'B', 'C'])],
    sideLabels: [SatGeometrySideLabel(from: 'A', to: 'B', text: '4')],
    rightAngleMarks: [SatGeometryRightAngleMark(at: 'B')],
  ),
);

const satFixtureExplorer = SatExplorer(
  sliders: [
    SatExplorerSlider(name: 'm', min: -3, max: 3, step: 0.5, start: 1),
    SatExplorerSlider(name: 'b', min: -5, max: 5, step: 1, start: 0),
  ],
  figure: SatFigure(
    kind: 'graph',
    alt: 'A line graph of y = m*x + b, adjustable with sliders for m and b.',
    graph: SatGraphData(xRange: [-5, 5], yRange: [-5, 5], curves: [SatFigureCurve(expr: 'm*x+b')]),
  ),
);

const satFixtureNumericQuestion = SatQuestion(
  id: 'fixture-numeric',
  type: 'numeric',
  prompt: 'What is \$3 + 1.5\$?',
  numericAnswer: 4.5,
  hint: 'Add the two numbers directly.',
  explanation: 'Three plus one and a half is four and a half.',
  difficulty: 'easy',
  skill: 'fixture-numeric',
);

const satFixtureGraphQuestion = SatQuestion(
  id: 'fixture-graph',
  prompt: 'Which point lies on the line shown?',
  options: [
    SatOption(id: 'a', text: '(1, 3)'),
    SatOption(id: 'b', text: '(1, 4)'),
    SatOption(id: 'c', text: '(2, 2)'),
    SatOption(id: 'd', text: '(0, 0)'),
  ],
  correctOptionId: 'a',
  hint: 'Substitute x = 1 into the line.',
  explanation: 'The line is y = 2x + 1, so at x = 1, y = 3.',
  difficulty: 'easy',
  skill: 'fixture-graph',
  figure: satFixtureGraphFigure,
);

const satFixtureTableQuestion = SatQuestion(
  id: 'fixture-table',
  prompt: 'What is the value of y when x is 2?',
  options: [
    SatOption(id: 'a', text: '2'),
    SatOption(id: 'b', text: '4'),
    SatOption(id: 'c', text: '6'),
    SatOption(id: 'd', text: '8'),
  ],
  correctOptionId: 'b',
  hint: 'Read the table row where x is 2.',
  explanation: 'The table shows y = 4 when x = 2.',
  difficulty: 'easy',
  skill: 'fixture-table',
  figure: satFixtureTableFigure,
);

const satFixtureScatterQuestion = SatQuestion(
  id: 'fixture-scatter',
  prompt: 'Does the trend line show a positive or negative association?',
  options: [
    SatOption(id: 'a', text: 'Positive'),
    SatOption(id: 'b', text: 'Negative'),
    SatOption(id: 'c', text: 'No association'),
    SatOption(id: 'd', text: 'Cannot be determined'),
  ],
  correctOptionId: 'a',
  hint: 'Look at whether y increases as x increases.',
  explanation: 'The points trend upward, so the association is positive.',
  difficulty: 'easy',
  skill: 'fixture-scatter',
  figure: satFixtureScatterFigure,
);

const satFixtureBarsQuestion = SatQuestion(
  id: 'fixture-bars',
  prompt: 'Which category has the greatest value?',
  options: [
    SatOption(id: 'a', text: 'A'),
    SatOption(id: 'b', text: 'B'),
    SatOption(id: 'c', text: 'C'),
    SatOption(id: 'd', text: 'D'),
  ],
  correctOptionId: 'd',
  hint: 'Compare the bar heights.',
  explanation: 'Category D has the tallest bar, at 9.',
  difficulty: 'easy',
  skill: 'fixture-bars',
  figure: satFixtureBarsFigure,
);

const satFixtureGeometryQuestion = SatQuestion(
  id: 'fixture-geometry',
  prompt: 'What is the length of side AC?',
  options: [
    SatOption(id: 'a', text: '3'),
    SatOption(id: 'b', text: '4'),
    SatOption(id: 'c', text: '5'),
    SatOption(id: 'd', text: '7'),
  ],
  correctOptionId: 'c',
  hint: 'Use the Pythagorean theorem on the right triangle.',
  explanation: 'AB = 4 and BC = 3, so AC = 5 by the Pythagorean theorem.',
  difficulty: 'easy',
  skill: 'fixture-geometry',
  figure: satFixtureGeometryFigure,
);

const satFixtureExplorerQuestion = SatQuestion(
  id: 'fixture-explorer',
  prompt: 'In the equation y = mx + b, what does b represent?',
  options: [
    SatOption(id: 'a', text: 'The slope'),
    SatOption(id: 'b', text: 'The y-intercept'),
    SatOption(id: 'c', text: 'The x-intercept'),
    SatOption(id: 'd', text: 'The domain'),
  ],
  correctOptionId: 'b',
  hint: 'Try moving the b slider and see what changes.',
  explanation: 'b is the y-intercept: where the line crosses the y-axis.',
  difficulty: 'easy',
  skill: 'fixture-explorer',
  explorer: satFixtureExplorer,
);

const satEngineFixtureLesson = SatLesson(
  id: 'engine-fixture',
  title: 'Engine Fixture Lesson',
  intro: 'A fixture lesson covering typed numeric answers, every figure '
      'kind, and an explorer.',
  questions: [
    satFixtureNumericQuestion,
    satFixtureGraphQuestion,
    satFixtureTableQuestion,
    satFixtureScatterQuestion,
    satFixtureBarsQuestion,
    satFixtureGeometryQuestion,
    satFixtureExplorerQuestion,
  ],
);
