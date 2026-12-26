/// Models for the optional figure and explorer content on a SAT lesson
/// intro or question (see sat_models.dart's SatLesson.figure/explorer and
/// SatQuestion.figure/explorer). Parsed the same strict way as the rest
/// of sat_models.dart: a malformed field throws [SatContentException]
/// rather than silently rendering something broken. Rendered by
/// lib/widgets/sat_figure.dart.
library;

import 'sat_models.dart' show SatContentException;

String _str(Map<String, dynamic> json, String key, String context) {
  final v = json[key];
  if (v is! String || v.isEmpty) {
    throw SatContentException('$context: "$key" must be a non-empty string');
  }
  return v;
}

double _num(Map<String, dynamic> json, String key, String context) {
  final v = json[key];
  if (v is! num) {
    throw SatContentException(
      '$context: "$key" must be a number, got ${v.runtimeType}',
    );
  }
  return v.toDouble();
}

List<double> _numRange(Map<String, dynamic> json, String key, String context) {
  final v = json[key];
  if (v is! List || v.length != 2 || v.any((e) => e is! num)) {
    throw SatContentException(
      '$context: "$key" must be a [min, max] pair of numbers',
    );
  }
  final range = v.map((e) => (e as num).toDouble()).toList();
  if (range[0] >= range[1]) {
    throw SatContentException('$context: "$key" must have min < max');
  }
  return range;
}

List<Map<String, dynamic>> _mapsOrEmpty(
  Map<String, dynamic> json,
  String key,
  String context,
) {
  final v = json[key];
  if (v == null) return const [];
  if (v is! List) {
    throw SatContentException('$context: "$key" must be a list');
  }
  return v.map((e) {
    if (e is! Map<String, dynamic>) {
      throw SatContentException('$context: an item in "$key" is not an object');
    }
    return e;
  }).toList();
}

// ─── Graph ──────────────────────────────────────────────────────────────

class SatFigureCurve {
  final String expr;
  final List<double>? domain;
  final String? label;

  const SatFigureCurve({required this.expr, this.domain, this.label});

  factory SatFigureCurve.fromJson(Map<String, dynamic> json, String context) {
    return SatFigureCurve(
      expr: _str(json, 'expr', context),
      domain: json['domain'] != null ? _numRange(json, 'domain', context) : null,
      label: json['label'] as String?,
    );
  }
}

class SatFigurePoint {
  final double x;
  final double y;
  final String? label;
  final int? onCurve;

  const SatFigurePoint({required this.x, required this.y, this.label, this.onCurve});

  factory SatFigurePoint.fromJson(Map<String, dynamic> json, String context) {
    return SatFigurePoint(
      x: _num(json, 'x', context),
      y: _num(json, 'y', context),
      label: json['label'] as String?,
      onCurve: json['onCurve'] as int?,
    );
  }
}

class SatFigureShade {
  final int curve;
  final double from;
  final double to;
  final bool above;

  const SatFigureShade({
    required this.curve,
    required this.from,
    required this.to,
    required this.above,
  });

  factory SatFigureShade.fromJson(Map<String, dynamic> json, String context) {
    final side = json['side'];
    if (side != 'above' && side != 'below') {
      throw SatContentException('$context: shade "side" must be "above" or "below"');
    }
    final curve = json['curve'];
    if (curve is! int) {
      throw SatContentException('$context: shade "curve" must be an integer index');
    }
    return SatFigureShade(
      curve: curve,
      from: _num(json, 'from', context),
      to: _num(json, 'to', context),
      above: side == 'above',
    );
  }
}

class SatGraphData {
  final List<double> xRange;
  final List<double> yRange;
  final bool grid;
  final List<SatFigureCurve> curves;
  final List<SatFigurePoint> points;
  final SatFigureShade? shade;
  final double? xStep;
  final double? yStep;

  const SatGraphData({
    required this.xRange,
    required this.yRange,
    this.grid = true,
    this.curves = const [],
    this.points = const [],
    this.shade,
    this.xStep,
    this.yStep,
  });

  factory SatGraphData.fromJson(Map<String, dynamic> json, String context) {
    final xRange = _numRange(json, 'xRange', context);
    final yRange = _numRange(json, 'yRange', context);
    final curves = _mapsOrEmpty(json, 'curves', context)
        .map((c) => SatFigureCurve.fromJson(c, context))
        .toList();
    final points = _mapsOrEmpty(json, 'points', context)
        .map((p) => SatFigurePoint.fromJson(p, context))
        .toList();
    for (final p in points) {
      if (p.onCurve != null && (p.onCurve! < 0 || p.onCurve! >= curves.length)) {
        throw SatContentException('$context: point "onCurve" index out of range');
      }
    }
    final shadeJson = json['shade'] as Map<String, dynamic>?;
    final shade = shadeJson != null ? SatFigureShade.fromJson(shadeJson, context) : null;
    if (shade != null && (shade.curve < 0 || shade.curve >= curves.length)) {
      throw SatContentException('$context: shade "curve" index out of range');
    }
    return SatGraphData(
      xRange: xRange,
      yRange: yRange,
      grid: json['grid'] as bool? ?? true,
      curves: curves,
      points: points,
      shade: shade,
      xStep: json['xStep'] != null ? _num(json, 'xStep', context) : null,
      yStep: json['yStep'] != null ? _num(json, 'yStep', context) : null,
    );
  }
}

// ─── Table ──────────────────────────────────────────────────────────────

class SatTableData {
  final List<String> headers;
  final List<List<String>> rows;

  const SatTableData({required this.headers, required this.rows});

  factory SatTableData.fromJson(Map<String, dynamic> json, String context) {
    final headersRaw = json['headers'];
    if (headersRaw is! List || headersRaw.isEmpty || headersRaw.any((h) => h is! String)) {
      throw SatContentException('$context: table "headers" must be a non-empty list of strings');
    }
    final headers = headersRaw.cast<String>();
    final rowsRaw = json['rows'];
    if (rowsRaw is! List || rowsRaw.isEmpty) {
      throw SatContentException('$context: table "rows" must be a non-empty list');
    }
    final rows = <List<String>>[];
    for (final r in rowsRaw) {
      if (r is! List || r.length != headers.length) {
        throw SatContentException(
          '$context: every table row must have ${headers.length} cells',
        );
      }
      rows.add(r.map((c) => c.toString()).toList());
    }
    return SatTableData(headers: headers, rows: rows);
  }
}

// ─── Scatter ────────────────────────────────────────────────────────────

class SatScatterData {
  final List<double> xRange;
  final List<double> yRange;
  final List<SatFigurePoint> points;
  final SatFigureCurve? trendLine;
  final double? xStep;
  final double? yStep;

  const SatScatterData({
    required this.xRange,
    required this.yRange,
    required this.points,
    this.trendLine,
    this.xStep,
    this.yStep,
  });

  factory SatScatterData.fromJson(Map<String, dynamic> json, String context) {
    final xRange = _numRange(json, 'xRange', context);
    final yRange = _numRange(json, 'yRange', context);
    final rawPoints = _mapsOrEmpty(json, 'points', context);
    if (rawPoints.isEmpty) {
      throw SatContentException('$context: scatter "points" must be a non-empty list');
    }
    final points = rawPoints.map((p) => SatFigurePoint.fromJson(p, context)).toList();
    final trendJson = json['trendLine'] as Map<String, dynamic>?;
    return SatScatterData(
      xRange: xRange,
      yRange: yRange,
      points: points,
      trendLine: trendJson != null ? SatFigureCurve.fromJson(trendJson, context) : null,
      xStep: json['xStep'] != null ? _num(json, 'xStep', context) : null,
      yStep: json['yStep'] != null ? _num(json, 'yStep', context) : null,
    );
  }
}

// ─── Bars ───────────────────────────────────────────────────────────────

class SatBarsData {
  final List<String> labels;
  final List<double> values;
  final List<double>? yRange;

  const SatBarsData({required this.labels, required this.values, this.yRange});

  factory SatBarsData.fromJson(Map<String, dynamic> json, String context) {
    final labelsRaw = json['labels'];
    if (labelsRaw is! List || labelsRaw.isEmpty || labelsRaw.any((l) => l is! String)) {
      throw SatContentException('$context: bars "labels" must be a non-empty list of strings');
    }
    final valuesRaw = json['values'];
    if (valuesRaw is! List ||
        valuesRaw.length != labelsRaw.length ||
        valuesRaw.any((v) => v is! num)) {
      throw SatContentException(
        '$context: bars "values" must be numbers matching "labels" in length',
      );
    }
    return SatBarsData(
      labels: labelsRaw.cast<String>(),
      values: valuesRaw.map((v) => (v as num).toDouble()).toList(),
      yRange: json['yRange'] != null ? _numRange(json, 'yRange', context) : null,
    );
  }
}

// ─── Geometry ───────────────────────────────────────────────────────────

class SatGeometryPoint {
  final String label;
  final double x;
  final double y;
  const SatGeometryPoint({required this.label, required this.x, required this.y});
}

class SatGeometryPolygon {
  final List<String> points;
  const SatGeometryPolygon({required this.points});
}

class SatGeometryCircle {
  final String center;
  final double radius;
  const SatGeometryCircle({required this.center, required this.radius});
}

class SatGeometrySideLabel {
  final String from;
  final String to;
  final String text;
  const SatGeometrySideLabel({required this.from, required this.to, required this.text});
}

class SatGeometryAngleLabel {
  final String at;
  final String text;
  const SatGeometryAngleLabel({required this.at, required this.text});
}

class SatGeometryRightAngleMark {
  final String at;
  const SatGeometryRightAngleMark({required this.at});
}

class SatGeometryData {
  final Map<String, SatGeometryPoint> points;
  final List<SatGeometryPolygon> polygons;
  final List<SatGeometryCircle> circles;
  final List<SatGeometrySideLabel> sideLabels;
  final List<SatGeometryAngleLabel> angleLabels;
  final List<SatGeometryRightAngleMark> rightAngleMarks;
  final bool showCoordinates;

  const SatGeometryData({
    required this.points,
    this.polygons = const [],
    this.circles = const [],
    this.sideLabels = const [],
    this.angleLabels = const [],
    this.rightAngleMarks = const [],
    this.showCoordinates = false,
  });

  factory SatGeometryData.fromJson(Map<String, dynamic> json, String context) {
    final rawPoints = _mapsOrEmpty(json, 'points', context);
    if (rawPoints.isEmpty) {
      throw SatContentException('$context: geometry "points" must be a non-empty list');
    }
    final points = <String, SatGeometryPoint>{};
    for (final p in rawPoints) {
      final label = _str(p, 'label', context);
      if (points.containsKey(label)) {
        throw SatContentException('$context: duplicate geometry point label "$label"');
      }
      points[label] = SatGeometryPoint(
        label: label,
        x: _num(p, 'x', context),
        y: _num(p, 'y', context),
      );
    }

    void checkLabel(String label) {
      if (!points.containsKey(label)) {
        throw SatContentException('$context: geometry reference to unknown point "$label"');
      }
    }

    final polygons = <SatGeometryPolygon>[];
    for (final poly in _mapsOrEmpty(json, 'polygons', context)) {
      final rawLabels = poly['points'];
      if (rawLabels is! List || rawLabels.length < 3 || rawLabels.any((l) => l is! String)) {
        throw SatContentException('$context: a polygon needs at least 3 point labels');
      }
      final labels = rawLabels.cast<String>();
      labels.forEach(checkLabel);
      polygons.add(SatGeometryPolygon(points: labels));
    }

    final circles = <SatGeometryCircle>[];
    for (final c in _mapsOrEmpty(json, 'circles', context)) {
      final center = _str(c, 'center', context);
      checkLabel(center);
      circles.add(SatGeometryCircle(center: center, radius: _num(c, 'radius', context)));
    }

    final sideLabels = <SatGeometrySideLabel>[];
    for (final s in _mapsOrEmpty(json, 'sideLabels', context)) {
      final from = _str(s, 'from', context);
      final to = _str(s, 'to', context);
      checkLabel(from);
      checkLabel(to);
      sideLabels.add(SatGeometrySideLabel(from: from, to: to, text: _str(s, 'text', context)));
    }

    final angleLabels = <SatGeometryAngleLabel>[];
    for (final a in _mapsOrEmpty(json, 'angleLabels', context)) {
      final at = _str(a, 'at', context);
      checkLabel(at);
      angleLabels.add(SatGeometryAngleLabel(at: at, text: _str(a, 'text', context)));
    }

    final rightAngleMarks = <SatGeometryRightAngleMark>[];
    for (final r in _mapsOrEmpty(json, 'rightAngleMarks', context)) {
      final at = _str(r, 'at', context);
      checkLabel(at);
      rightAngleMarks.add(SatGeometryRightAngleMark(at: at));
    }

    return SatGeometryData(
      points: points,
      polygons: polygons,
      circles: circles,
      sideLabels: sideLabels,
      angleLabels: angleLabels,
      rightAngleMarks: rightAngleMarks,
      showCoordinates: json['showCoordinates'] == true,
    );
  }
}

// ─── Figure (dispatches on kind) ───────────────────────────────────────

/// One optional figure on a lesson intro or a question. [kind] selects
/// which of the data fields is populated; exactly one of [graph], [table],
/// [scatter], [bars], [geometry] is non-null, matching [kind].
class SatFigure {
  final String kind;
  final String alt;
  final SatGraphData? graph;
  final SatTableData? table;
  final SatScatterData? scatter;
  final SatBarsData? bars;
  final SatGeometryData? geometry;

  const SatFigure({
    required this.kind,
    required this.alt,
    this.graph,
    this.table,
    this.scatter,
    this.bars,
    this.geometry,
  });

  factory SatFigure.fromJson(Map<String, dynamic> json, String context) {
    final kind = _str(json, 'kind', context);
    final alt = _str(json, 'alt', context);
    final figureContext = '$context figure ($kind)';
    switch (kind) {
      case 'graph':
        return SatFigure(kind: kind, alt: alt, graph: SatGraphData.fromJson(json, figureContext));
      case 'table':
        return SatFigure(kind: kind, alt: alt, table: SatTableData.fromJson(json, figureContext));
      case 'scatter':
        return SatFigure(
          kind: kind,
          alt: alt,
          scatter: SatScatterData.fromJson(json, figureContext),
        );
      case 'bars':
        return SatFigure(kind: kind, alt: alt, bars: SatBarsData.fromJson(json, figureContext));
      case 'geometry':
        return SatFigure(
          kind: kind,
          alt: alt,
          geometry: SatGeometryData.fromJson(json, figureContext),
        );
      default:
        throw SatContentException('$context: unknown figure kind "$kind"');
    }
  }
}

// ─── Explorer ───────────────────────────────────────────────────────────

class SatExplorerSlider {
  final String name;
  final double min;
  final double max;
  final double step;
  final double start;

  const SatExplorerSlider({
    required this.name,
    required this.min,
    required this.max,
    required this.step,
    required this.start,
  });

  factory SatExplorerSlider.fromJson(Map<String, dynamic> json, String context) {
    final name = _str(json, 'name', context);
    final min = _num(json, 'min', context);
    final max = _num(json, 'max', context);
    final step = _num(json, 'step', context);
    final start = _num(json, 'start', context);
    if (min >= max) {
      throw SatContentException('$context: slider "$name" must have min < max');
    }
    if (step <= 0) {
      throw SatContentException('$context: slider "$name" step must be positive');
    }
    if (start < min || start > max) {
      throw SatContentException('$context: slider "$name" start must be within min..max');
    }
    return SatExplorerSlider(name: name, min: min, max: max, step: step, start: start);
  }
}

/// An optional, ungraded live-exploration widget: a set of [sliders] that
/// redraw [figure] (always a "graph" figure) as their values change. The
/// figure's curve expressions may reference the slider names in addition
/// to x (for example `"m*x+b"` with sliders named "m" and "b").
class SatExplorer {
  final List<SatExplorerSlider> sliders;
  final SatFigure figure;
  final String? readout;

  const SatExplorer({required this.sliders, required this.figure, this.readout});

  factory SatExplorer.fromJson(Map<String, dynamic> json, String context) {
    final rawSliders = json['sliders'];
    if (rawSliders is! List || rawSliders.isEmpty) {
      throw SatContentException('$context: explorer "sliders" must be a non-empty list');
    }
    final sliders = rawSliders
        .map((s) => SatExplorerSlider.fromJson(s as Map<String, dynamic>, context))
        .toList();
    if (sliders.map((s) => s.name).toSet().length != sliders.length) {
      throw SatContentException('$context: explorer slider names are not unique');
    }
    final figureJson = json['figure'];
    if (figureJson is! Map<String, dynamic>) {
      throw SatContentException('$context: explorer requires a "figure" object');
    }
    final figure = SatFigure.fromJson({
      'kind': 'graph',
      ...figureJson,
    }, context);
    if (figure.kind != 'graph') {
      throw SatContentException('$context: explorer figure must be of kind "graph"');
    }
    return SatExplorer(sliders: sliders, figure: figure, readout: json['readout'] as String?);
  }
}
