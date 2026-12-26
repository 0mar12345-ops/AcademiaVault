import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/sat_figure_models.dart';
import '../utils/coach_visual_expr.dart' show formatAxisNumber, niceTickInterval;
import '../utils/sat_safe_expr.dart';

/// Renders one optional SAT figure (see sat_figure_models.dart): a graph,
/// table, scatter plot, bar chart, or geometry diagram. [figure.alt] is
/// the only thing exposed to assistive tech — the drawn content
/// underneath is excluded from the semantics tree, the same way an `<img
/// alt="...">` works, since a CustomPainter has no text for a screen
/// reader to read piece by piece anyway.
class SatFigureView extends StatelessWidget {
  final SatFigure figure;
  const SatFigureView({required this.figure, super.key});

  @override
  Widget build(BuildContext context) {
    final Widget content;
    switch (figure.kind) {
      case 'graph':
        content = _GraphFigure(data: figure.graph!);
      case 'table':
        content = _TableFigure(data: figure.table!);
      case 'scatter':
        content = _ScatterFigure(data: figure.scatter!);
      case 'bars':
        content = _BarsFigure(data: figure.bars!);
      case 'geometry':
        content = _GeometryFigure(data: figure.geometry!);
      default:
        content = const SizedBox.shrink();
    }
    return Semantics(
      label: figure.alt,
      image: true,
      child: ExcludeSemantics(child: content),
    );
  }
}

/// A graph figure wired up to live slider values (see
/// [SatExplorer.sliders]): every time a slider moves, the caller passes a
/// new [extraVars] map and this widget redraws.
class SatExplorerView extends StatefulWidget {
  final SatExplorer explorer;
  const SatExplorerView({required this.explorer, super.key});

  @override
  State<SatExplorerView> createState() => _SatExplorerViewState();
}

class _SatExplorerViewState extends State<SatExplorerView> {
  late Map<String, double> _values;

  @override
  void initState() {
    super.initState();
    _values = {for (final s in widget.explorer.sliders) s.name: s.start};
  }

  @override
  Widget build(BuildContext context) {
    final figure = widget.explorer.figure;
    final readout = _buildExplorerReadout(widget.explorer, _values);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: figure.alt,
          image: true,
          child: ExcludeSemantics(
            child: _GraphFigure(data: figure.graph!, extraVars: _values),
          ),
        ),
        if (readout.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Center(
              child: Text(
                readout,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        for (final slider in widget.explorer.sliders)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${slider.name} = ${_values[slider.name]!.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.primary,
                    thumbColor: AppColors.primary,
                    inactiveTrackColor: AppColors.border,
                  ),
                  child: Slider(
                    value: _values[slider.name]!,
                    min: slider.min,
                    max: slider.max,
                    divisions: ((slider.max - slider.min) / slider.step)
                        .round()
                        .clamp(1, 1000000),
                    label: _values[slider.name]!.toStringAsFixed(2),
                    onChanged: (v) => setState(() => _values[slider.name] = v),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

final RegExp _readoutPlaceholder = RegExp(r'\{(\w+)\}');

/// Builds the live equation readout shown under an explorer's graph. Uses
/// [SatExplorer.readout] as a template (each "{sliderName}" replaced with
/// its current formatted value) when given; otherwise builds "y = mx + b"
/// directly from the first curve by evaluating it at x=0 and x=1 with the
/// current slider values, so it always matches what the slope/intercept
/// actually are, never a hand-written string that could drift from the
/// curve's real expr.
String _buildExplorerReadout(SatExplorer explorer, Map<String, double> values) {
  final template = explorer.readout;
  if (template != null) {
    return template.replaceAllMapped(_readoutPlaceholder, (m) {
      final v = values[m.group(1)];
      return v != null ? formatAxisNumber(v) : m.group(0)!;
    });
  }
  final curves = explorer.figure.graph?.curves ?? const [];
  if (curves.isEmpty) return '';
  final expr = SatSafeExpression.tryParse(
    curves.first.expr,
    allowedVariables: {'x', ...values.keys},
  );
  if (expr == null) return '';
  final intercept = expr.evaluate({'x': 0.0, ...values});
  final atOne = expr.evaluate({'x': 1.0, ...values});
  if (intercept == null || atOne == null) return '';
  final slope = atOne - intercept;
  // Drop zero terms entirely rather than printing "+ 0" or an empty slope
  // term, so the readout reads the way a student would actually write it:
  // "y = x", "y = 1.5x", "y = -x + 3", or "y = 4" when the slope is 0.
  if (slope == 0) return 'y = ${formatAxisNumber(intercept)}';
  final String slopeTerm = switch (slope) {
    1.0 => 'x',
    -1.0 => '-x',
    _ => '${formatAxisNumber(slope)}x',
  };
  if (intercept == 0) return 'y = $slopeTerm';
  final sign = intercept < 0 ? '-' : '+';
  return 'y = $slopeTerm $sign ${formatAxisNumber(intercept.abs())}';
}

/// Common frame every figure kind paints inside: a bordered, theme-aware
/// box sized to whatever width is available (so it always fits a 360px
/// screen) at a fixed [aspectRatio].
class _FigureFrame extends StatelessWidget {
  final double aspectRatio;
  final CustomPainter painter;
  final double? maxHeight;
  const _FigureFrame({required this.aspectRatio, required this.painter, this.maxHeight});

  static const double _maxWidth = 520;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        var width = constraints.maxWidth.isFinite ? constraints.maxWidth : 320.0;
        if (width > _maxWidth) width = _maxWidth;
        var height = width / aspectRatio;
        final cap = maxHeight;
        if (cap != null && height > cap) {
          height = cap;
          width = height * aspectRatio;
        }
        return Center(
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.all(10),
            child: CustomPaint(painter: painter, size: Size.infinite),
          ),
        );
      },
    );
  }
}

void _drawText(
  Canvas canvas,
  String text,
  Offset offset,
  Color color, {
  double fontSize = 11,
  FontWeight weight = FontWeight.w600,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(color: color, fontSize: fontSize, fontWeight: weight),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(canvas, offset);
}

/// Draws [text] centered at [anchorCenter] on a small rounded pill in the
/// card's own background colour, so a label is always legible against
/// whatever it's drawn over (a polygon fill, a line, another label).
void _drawPillLabel(
  Canvas canvas,
  String text,
  Offset anchorCenter,
  Color textColor, {
  double fontSize = 13,
  FontWeight weight = FontWeight.w700,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: TextStyle(color: textColor, fontSize: fontSize, fontWeight: weight)),
    textDirection: TextDirection.ltr,
  )..layout();
  const padH = 5.0, padV = 2.5;
  final rect = Rect.fromCenter(
    center: anchorCenter,
    width: painter.width + padH * 2,
    height: painter.height + padV * 2,
  );
  final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(5));
  canvas.drawRRect(rrect, Paint()..color = AppColors.surfaceElevated);
  canvas.drawRRect(
    rrect,
    Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1,
  );
  painter.paint(canvas, Offset(rect.left + padH, rect.top + padV));
}

List<Color> get _curveColors => [
  AppColors.primary,
  AppColors.teal,
  AppColors.violet,
  AppColors.amber,
];

// ─── Graph ──────────────────────────────────────────────────────────────

class _GraphFigure extends StatelessWidget {
  final SatGraphData data;
  final Map<String, double> extraVars;
  const _GraphFigure({required this.data, this.extraVars = const {}});

  @override
  Widget build(BuildContext context) {
    return _FigureFrame(
      aspectRatio: 1.15,
      maxHeight: 420,
      painter: _GraphPainter(data, extraVars),
    );
  }
}

class _GraphPainter extends CustomPainter {
  final SatGraphData data;
  final Map<String, double> extraVars;
  final List<SatSafeExpression?> _curveExprs;

  _GraphPainter(this.data, this.extraVars)
    : _curveExprs = data.curves
          .map(
            (c) => SatSafeExpression.tryParse(
              c.expr,
              allowedVariables: {'x', ...extraVars.keys},
            ),
          )
          .toList();

  double? _eval(SatSafeExpression expr, double x) =>
      expr.evaluate({'x': x, ...extraVars});

  @override
  void paint(Canvas canvas, Size size) {
    final xMin = data.xRange[0];
    final xMax = data.xRange[1];
    final yMin = data.yRange[0];
    final yMax = data.yRange[1];

    // When zero sits strictly inside a range, that axis is drawn crossing
    // through the plot's interior and tick labels sit beside it there.
    // When it doesn't (e.g. a range starting at 0), the axis would be
    // drawn right on the plot's edge, so a small margin is reserved
    // outside the plotted area for that axis's tick labels instead, to
    // keep curves and gridlines from ever being drawn under them.
    final xAxisAtEdge = !(yMin < 0 && yMax > 0);
    final yAxisAtEdge = !(xMin < 0 && xMax > 0);
    final marginBottom = xAxisAtEdge ? 16.0 : 0.0;
    final marginLeft = yAxisAtEdge ? 24.0 : 0.0;
    final plotWidth = size.width - marginLeft;
    final plotHeight = size.height - marginBottom;

    double px(double x) => marginLeft + (x - xMin) / (xMax - xMin) * plotWidth;
    double py(double y) => plotHeight - (y - yMin) / (yMax - yMin) * plotHeight;

    final xStep = data.xStep ?? niceTickInterval(xMin, xMax, targetTicks: 9);
    final yStep = data.yStep ?? niceTickInterval(yMin, yMax, targetTicks: 9);
    final xTicks = <double>[
      for (var gx = (xMin / xStep).ceil() * xStep; gx <= xMax + 1e-9; gx += xStep) gx,
    ];
    final yTicks = <double>[
      for (var gy = (yMin / yStep).ceil() * yStep; gy <= yMax + 1e-9; gy += yStep) gy,
    ];

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    if (data.grid) {
      final minorPaint = Paint()
        ..color = AppColors.border.withAlpha(70)
        ..strokeWidth = 0.75;
      // Faint unit gridlines, only when they would add real resolution
      // (a small range, and a major step coarser than 1) and without
      // flooding the canvas with lines for a large range.
      if (xStep > 1 && xMax - xMin <= 40) {
        for (var gx = xMin.ceil().toDouble(); gx <= xMax; gx += 1) {
          canvas.drawLine(Offset(px(gx), 0), Offset(px(gx), plotHeight), minorPaint);
        }
      }
      if (yStep > 1 && yMax - yMin <= 40) {
        for (var gy = yMin.ceil().toDouble(); gy <= yMax; gy += 1) {
          canvas.drawLine(Offset(marginLeft, py(gy)), Offset(size.width, py(gy)), minorPaint);
        }
      }
      final gridPaint = Paint()
        ..color = AppColors.border.withAlpha(160)
        ..strokeWidth = 1;
      for (final gx in xTicks) {
        canvas.drawLine(Offset(px(gx), 0), Offset(px(gx), plotHeight), gridPaint);
      }
      for (final gy in yTicks) {
        canvas.drawLine(Offset(marginLeft, py(gy)), Offset(size.width, py(gy)), gridPaint);
      }
    }

    final axisPaint = Paint()
      ..color = AppColors.textMuted
      ..strokeWidth = 1.4;
    if (xMin <= 0 && xMax >= 0) {
      canvas.drawLine(Offset(px(0), 0), Offset(px(0), plotHeight), axisPaint);
    }
    if (yMin <= 0 && yMax >= 0) {
      canvas.drawLine(Offset(marginLeft, py(0)), Offset(size.width, py(0)), axisPaint);
    }

    final shade = data.shade;
    if (shade != null) {
      final expr = _curveExprs[shade.curve];
      if (expr != null) {
        final path = Path();
        var started = false;
        const steps = 60;
        for (var i = 0; i <= steps; i++) {
          final x = shade.from + (shade.to - shade.from) * i / steps;
          final y = _eval(expr, x);
          if (y == null) continue;
          final clampedY = y.clamp(yMin, yMax);
          if (!started) {
            path.moveTo(px(x), py(clampedY));
            started = true;
          } else {
            path.lineTo(px(x), py(clampedY));
          }
        }
        if (started) {
          final boundaryY = (shade.above ? yMax : yMin).toDouble();
          path.lineTo(px(shade.to), py(boundaryY));
          path.lineTo(px(shade.from), py(boundaryY));
          path.close();
          canvas.drawPath(path, Paint()..color = AppColors.primary.withAlpha(45));
        }
      }
    }

    for (var i = 0; i < data.curves.length; i++) {
      final expr = _curveExprs[i];
      if (expr == null) continue;
      final curve = data.curves[i];
      final domain = curve.domain ?? [xMin, xMax];
      final paint = Paint()
        ..color = _curveColors[i % _curveColors.length]
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      Path? path;
      const steps = 150;
      for (var s = 0; s <= steps; s++) {
        final x = domain[0] + (domain[1] - domain[0]) * s / steps;
        final y = _eval(expr, x);
        if (y == null) {
          if (path != null) {
            canvas.drawPath(path, paint);
            path = null;
          }
          continue;
        }
        if (path == null) {
          path = Path()..moveTo(px(x), py(y));
        } else {
          path.lineTo(px(x), py(y));
        }
      }
      if (path != null) canvas.drawPath(path, paint);
    }

    for (final p in data.points) {
      canvas.drawCircle(Offset(px(p.x), py(p.y)), 4, Paint()..color = AppColors.rose);
      canvas.drawCircle(
        Offset(px(p.x), py(p.y)),
        4,
        Paint()
          ..color = AppColors.surfaceElevated
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      if (p.label != null) {
        _drawText(canvas, p.label!, Offset(px(p.x) + 7, py(p.y) - 16), AppColors.textPrimary);
      }
    }

    canvas.restore();

    final tickColor = AppColors.textSecondary;
    if (xAxisAtEdge) {
      final labelY = plotHeight + 3;
      for (final gx in xTicks) {
        // Skip a tick that would land under the "x" axis-name label's own
        // corner, so the name never overlaps a tick's number.
        if (gx.abs() < 1e-9 || px(gx) > size.width - 20) continue;
        _drawText(
          canvas,
          formatAxisNumber(gx),
          Offset(px(gx) - 7, labelY),
          tickColor,
          fontSize: 11,
          weight: FontWeight.w500,
        );
      }
      _drawText(
        canvas,
        'x',
        Offset(size.width - 14, labelY),
        AppColors.textSecondary,
        fontSize: 11,
        weight: FontWeight.w700,
      );
    } else {
      final xAxisY = py(0);
      for (final gx in xTicks) {
        if (gx.abs() < 1e-9) continue; // the origin label would collide with the y-axis label
        _drawText(
          canvas,
          formatAxisNumber(gx),
          Offset(px(gx) - 7, (xAxisY + 4).clamp(0, plotHeight - 12)),
          tickColor,
          fontSize: 11,
          weight: FontWeight.w500,
        );
      }
      _drawText(
        canvas,
        'x',
        Offset(size.width - 12, (xAxisY - 14).clamp(0, plotHeight - 14)),
        AppColors.textSecondary,
        fontSize: 11,
        weight: FontWeight.w700,
      );
    }

    if (yAxisAtEdge) {
      for (final gy in yTicks) {
        // Skip a tick that would land under the "y" axis-name label's own
        // corner, so the name never overlaps a tick's number.
        if (gy.abs() < 1e-9 || py(gy) < 16) continue;
        _drawText(
          canvas,
          formatAxisNumber(gy),
          Offset(2, py(gy) - 7),
          tickColor,
          fontSize: 11,
          weight: FontWeight.w500,
        );
      }
      _drawText(
        canvas,
        'y',
        const Offset(2, 2),
        AppColors.textSecondary,
        fontSize: 11,
        weight: FontWeight.w700,
      );
    } else {
      final yAxisX = px(0);
      for (final gy in yTicks) {
        if (gy.abs() < 1e-9) continue;
        _drawText(
          canvas,
          formatAxisNumber(gy),
          Offset((yAxisX + 3).clamp(0, plotWidth - 20), py(gy) - 12),
          tickColor,
          fontSize: 11,
          weight: FontWeight.w500,
        );
      }
      _drawText(
        canvas,
        'y',
        Offset((yAxisX + 4).clamp(0, plotWidth - 12), 2),
        AppColors.textSecondary,
        fontSize: 11,
        weight: FontWeight.w700,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GraphPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.extraVars != extraVars;
}

// ─── Table ──────────────────────────────────────────────────────────────

class _TableFigure extends StatelessWidget {
  final SatTableData data;
  const _TableFigure({required this.data});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Table(
              defaultColumnWidth: const IntrinsicColumnWidth(),
              border: TableBorder(
                horizontalInside: BorderSide(color: AppColors.border),
                verticalInside: BorderSide(color: AppColors.border),
              ),
              children: [
                TableRow(
                  decoration: BoxDecoration(color: AppColors.primary.withAlpha(36)),
                  children: [
                    for (final h in data.headers) _cell(h, header: true),
                  ],
                ),
                for (final row in data.rows)
                  TableRow(children: [for (final c in row) _cell(c)]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cell(String text, {bool header = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Text(
        text,
        style: TextStyle(
          color: header ? AppColors.textPrimary : AppColors.textSecondary,
          fontSize: 13,
          fontWeight: header ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}

// ─── Scatter ────────────────────────────────────────────────────────────

class _ScatterFigure extends StatelessWidget {
  final SatScatterData data;
  const _ScatterFigure({required this.data});

  @override
  Widget build(BuildContext context) {
    return _FigureFrame(aspectRatio: 1.15, maxHeight: 420, painter: _ScatterPainter(data));
  }
}

class _ScatterPainter extends CustomPainter {
  final SatScatterData data;
  final SatSafeExpression? _trendExpr;

  _ScatterPainter(this.data)
    : _trendExpr = data.trendLine != null
          ? SatSafeExpression.tryParse(data.trendLine!.expr)
          : null;

  @override
  void paint(Canvas canvas, Size size) {
    final xMin = data.xRange[0];
    final xMax = data.xRange[1];
    final yMin = data.yRange[0];
    final yMax = data.yRange[1];

    // A scatter plot's axes are always drawn along the plot's own
    // bottom-left edge (there is no interior zero-crossing line), so tick
    // labels always get a small reserved margin outside the plotted
    // points and trend line, never drawn underneath them.
    const marginBottom = 16.0;
    const marginLeft = 24.0;
    final plotWidth = size.width - marginLeft;
    final plotHeight = size.height - marginBottom;

    double px(double x) => marginLeft + (x - xMin) / (xMax - xMin) * plotWidth;
    double py(double y) => plotHeight - (y - yMin) / (yMax - yMin) * plotHeight;

    final xStep = data.xStep ?? niceTickInterval(xMin, xMax, targetTicks: 9);
    final yStep = data.yStep ?? niceTickInterval(yMin, yMax, targetTicks: 9);
    final xTicks = <double>[
      for (var gx = (xMin / xStep).ceil() * xStep; gx <= xMax + 1e-9; gx += xStep) gx,
    ];
    final yTicks = <double>[
      for (var gy = (yMin / yStep).ceil() * yStep; gy <= yMax + 1e-9; gy += yStep) gy,
    ];

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final minorPaint = Paint()
      ..color = AppColors.border.withAlpha(60)
      ..strokeWidth = 0.75;
    if (xStep > 1 && xMax - xMin <= 40) {
      for (var gx = xMin.ceil().toDouble(); gx <= xMax; gx += 1) {
        canvas.drawLine(Offset(px(gx), 0), Offset(px(gx), plotHeight), minorPaint);
      }
    }
    if (yStep > 1 && yMax - yMin <= 40) {
      for (var gy = yMin.ceil().toDouble(); gy <= yMax; gy += 1) {
        canvas.drawLine(Offset(marginLeft, py(gy)), Offset(size.width, py(gy)), minorPaint);
      }
    }
    final gridPaint = Paint()
      ..color = AppColors.border.withAlpha(140)
      ..strokeWidth = 1;
    for (final gx in xTicks) {
      canvas.drawLine(Offset(px(gx), 0), Offset(px(gx), plotHeight), gridPaint);
    }
    for (final gy in yTicks) {
      canvas.drawLine(Offset(marginLeft, py(gy)), Offset(size.width, py(gy)), gridPaint);
    }

    final axisPaint = Paint()
      ..color = AppColors.textMuted
      ..strokeWidth = 1.4;
    canvas.drawLine(Offset(px(xMin), py(yMin)), Offset(px(xMax), py(yMin)), axisPaint);
    canvas.drawLine(Offset(px(xMin), py(yMin)), Offset(px(xMin), py(yMax)), axisPaint);

    final trendExpr = _trendExpr;
    if (trendExpr != null) {
      final paint = Paint()
        ..color = AppColors.amber
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      final y1 = trendExpr.evaluateAt(xMin);
      final y2 = trendExpr.evaluateAt(xMax);
      if (y1 != null && y2 != null) {
        canvas.drawLine(Offset(px(xMin), py(y1)), Offset(px(xMax), py(y2)), paint);
      }
    }

    final dotPaint = Paint()..color = AppColors.primary;
    for (final p in data.points) {
      canvas.drawCircle(Offset(px(p.x), py(p.y)), 4, dotPaint);
    }

    canvas.restore();

    final tickColor = AppColors.textSecondary;
    for (final gx in xTicks) {
      // Skip a tick that would land under the "x" axis-name label's own
      // corner, so the name never overlaps a tick's number.
      if (gx.abs() < 1e-9 || px(gx) > size.width - 20) continue;
      _drawText(
        canvas,
        formatAxisNumber(gx),
        Offset(px(gx) - 7, plotHeight + 3),
        tickColor,
        fontSize: 11,
        weight: FontWeight.w500,
      );
    }
    for (final gy in yTicks) {
      // Skip a tick that would land under the "y" axis-name label's own
      // corner, so the name never overlaps a tick's number.
      if (gy.abs() < 1e-9 || py(gy) < 16) continue;
      _drawText(
        canvas,
        formatAxisNumber(gy),
        Offset(2, py(gy) - 7),
        tickColor,
        fontSize: 11,
        weight: FontWeight.w500,
      );
    }
    _drawText(
      canvas,
      'x',
      Offset(size.width - 14, plotHeight + 3),
      AppColors.textSecondary,
      fontSize: 11,
      weight: FontWeight.w700,
    );
    _drawText(
      canvas,
      'y',
      const Offset(2, 2),
      AppColors.textSecondary,
      fontSize: 11,
      weight: FontWeight.w700,
    );
  }

  @override
  bool shouldRepaint(covariant _ScatterPainter oldDelegate) => oldDelegate.data != data;
}

// ─── Bars ───────────────────────────────────────────────────────────────

class _BarsFigure extends StatelessWidget {
  final SatBarsData data;
  const _BarsFigure({required this.data});

  @override
  Widget build(BuildContext context) {
    return _FigureFrame(aspectRatio: 1.4, painter: _BarsPainter(data));
  }
}

class _BarsPainter extends CustomPainter {
  final SatBarsData data;
  const _BarsPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final range = data.yRange ?? [0.0, data.values.reduce((a, b) => a > b ? a : b) * 1.2];
    final yMin = range[0];
    final yMax = range[1] <= range[0] ? range[0] + 1 : range[1];
    const labelHeight = 28.0;
    final chartHeight = size.height - labelHeight;
    double barY(double v) => chartHeight - (v - yMin) / (yMax - yMin) * chartHeight;

    canvas.drawLine(
      Offset(0, chartHeight),
      Offset(size.width, chartHeight),
      Paint()
        ..color = AppColors.textMuted
        ..strokeWidth = 1.4,
    );

    final n = data.values.length;
    final slot = size.width / n;
    final barWidth = slot * 0.55;
    for (var i = 0; i < n; i++) {
      final value = data.values[i];
      final left = slot * i + (slot - barWidth) / 2;
      final top = barY(value);
      final rect = Rect.fromLTRB(left, top, left + barWidth, chartHeight);
      canvas.drawRRect(
        RRect.fromRectAndCorners(rect, topLeft: const Radius.circular(4), topRight: const Radius.circular(4)),
        Paint()..color = _curveColors[i % _curveColors.length],
      );
      _drawText(
        canvas,
        formatAxisNumber(value),
        Offset(left, top - 14),
        AppColors.textPrimary,
        fontSize: 10,
      );
      _drawText(
        canvas,
        data.labels[i],
        Offset(slot * i + 4, chartHeight + 6),
        AppColors.textSecondary,
        fontSize: 10,
        weight: FontWeight.w500,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarsPainter oldDelegate) => oldDelegate.data != data;
}

// ─── Geometry ───────────────────────────────────────────────────────────

class _GeometryFigure extends StatelessWidget {
  final SatGeometryData data;
  const _GeometryFigure({required this.data});

  @override
  Widget build(BuildContext context) {
    return _FigureFrame(aspectRatio: 1.2, maxHeight: 340, painter: _GeometryPainter(data));
  }
}

class _GeometryPainter extends CustomPainter {
  final SatGeometryData data;
  const _GeometryPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final points = data.points;
    var minX = double.infinity, maxX = -double.infinity;
    var minY = double.infinity, maxY = -double.infinity;
    for (final p in points.values) {
      minX = minX > p.x ? p.x : minX;
      maxX = maxX < p.x ? p.x : maxX;
      minY = minY > p.y ? p.y : minY;
      maxY = maxY < p.y ? p.y : maxY;
    }
    for (final c in data.circles) {
      final center = points[c.center]!;
      minX = minX > center.x - c.radius ? center.x - c.radius : minX;
      maxX = maxX < center.x + c.radius ? center.x + c.radius : maxX;
      minY = minY > center.y - c.radius ? center.y - c.radius : minY;
      maxY = maxY < center.y + c.radius ? center.y + c.radius : maxY;
    }
    final spanX = (maxX - minX).abs() < 1e-9 ? 1.0 : maxX - minX;
    final spanY = (maxY - minY).abs() < 1e-9 ? 1.0 : maxY - minY;
    const margin = 24.0;
    final availW = size.width - margin * 2;
    final availH = size.height - margin * 2;
    final scale = (availW / spanX < availH / spanY) ? availW / spanX : availH / spanY;
    final offsetX = margin + (availW - spanX * scale) / 2 - minX * scale;
    final offsetY = margin + (availH - spanY * scale) / 2 - minY * scale;

    Offset toPx(double x, double y) =>
        Offset(x * scale + offsetX, size.height - (y * scale + offsetY));

    final strokePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final fillPaint = Paint()..color = AppColors.primary.withAlpha(25);

    final centroid = points.values.isEmpty
        ? Offset.zero
        : points.values
                  .map((p) => toPx(p.x, p.y))
                  .reduce((a, b) => a + b) /
              points.length.toDouble();
    // Pushes a point away from the figure's centroid so a label never
    // sits on top of the vertex or edge it describes.
    Offset outward(Offset from, double distance) {
      var dir = from - centroid;
      if (dir.distance < 1e-6) dir = const Offset(0, -1);
      return from + dir / dir.distance * distance;
    }

    for (final poly in data.polygons) {
      final path = Path();
      for (var i = 0; i < poly.points.length; i++) {
        final p = points[poly.points[i]]!;
        final px = toPx(p.x, p.y);
        if (i == 0) {
          path.moveTo(px.dx, px.dy);
        } else {
          path.lineTo(px.dx, px.dy);
        }
      }
      path.close();
      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, strokePaint);
    }

    for (final c in data.circles) {
      final center = points[c.center]!;
      canvas.drawCircle(toPx(center.x, center.y), c.radius * scale, strokePaint);
      // A circle's radius is a given dimension, never the answer, so it
      // is always drawn as a visible labelled segment.
      final edge = toPx(center.x + c.radius, center.y);
      final centerPx = toPx(center.x, center.y);
      canvas.drawLine(
        centerPx,
        edge,
        Paint()
          ..color = AppColors.textSecondary
          ..strokeWidth = 1,
      );
      _drawText(
        canvas,
        'r = ${formatAxisNumber(c.radius)}',
        Offset.lerp(centerPx, edge, 0.5)! + const Offset(4, -12),
        AppColors.textSecondary,
        fontSize: 11,
      );
    }

    for (final p in points.values) {
      final here = toPx(p.x, p.y);
      canvas.drawCircle(here, 3, Paint()..color = AppColors.textPrimary);
      final label = data.showCoordinates
          ? '${p.label} (${formatAxisNumber(p.x)}, ${formatAxisNumber(p.y)})'
          : p.label;
      _drawPillLabel(canvas, label, outward(here, 20), AppColors.textPrimary, fontSize: 13);
    }

    for (final side in data.sideLabels) {
      final from = points[side.from]!;
      final to = points[side.to]!;
      final mid = Offset.lerp(toPx(from.x, from.y), toPx(to.x, to.y), 0.5)!;
      _drawPillLabel(canvas, side.text, outward(mid, 14), AppColors.textSecondary, fontSize: 13);
    }

    for (final angle in data.angleLabels) {
      final at = points[angle.at]!;
      _drawPillLabel(canvas, angle.text, outward(toPx(at.x, at.y), 24), AppColors.amber, fontSize: 13);
    }

    for (final mark in data.rightAngleMarks) {
      _drawRightAngleMark(canvas, mark.at, toPx, strokePaint);
    }
  }

  /// Draws a small square at vertex [label] using the two polygon edges
  /// adjacent to it in the first polygon that contains it, the
  /// conventional "right angle" mark.
  void _drawRightAngleMark(
    Canvas canvas,
    String label,
    Offset Function(double, double) toPx,
    Paint paint,
  ) {
    for (final poly in data.polygons) {
      final idx = poly.points.indexOf(label);
      if (idx == -1) continue;
      final n = poly.points.length;
      final at = data.points[label]!;
      final prev = data.points[poly.points[(idx - 1 + n) % n]]!;
      final next = data.points[poly.points[(idx + 1) % n]]!;

      const markSize = 14.0;
      final p0 = toPx(at.x, at.y);
      // Build the mark in pixel space directly from the two edge
      // directions (approximated as straight in pixel space, accurate
      // enough since the geometry transform is a uniform scale).
      final dirA = (toPx(prev.x, prev.y) - p0);
      final dirB = (toPx(next.x, next.y) - p0);
      final a = p0 + (dirA / dirA.distance) * markSize;
      final b = p0 + (dirB / dirB.distance) * markSize;
      final c = a + (dirB / dirB.distance) * markSize;
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(c.dx, c.dy)
        ..lineTo(b.dx, b.dy);
      canvas.drawPath(path, paint);
      return;
    }
  }

  @override
  bool shouldRepaint(covariant _GeometryPainter oldDelegate) => oldDelegate.data != data;
}
