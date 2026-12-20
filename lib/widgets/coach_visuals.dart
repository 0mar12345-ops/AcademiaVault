import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../utils/coach_response_parser.dart';
import '../utils/coach_visual_expr.dart';

// A soft teal/cyan accent for the Coach's "Picture" card: distinct from
// Key idea (amber), Steps (violet), Result (emerald), and Quick check
// (sky blue, see quick_check_card.dart's quickCheckAccent), so a Problem
// Breakdown with every card type showing still reads as mutually
// distinguishable rather than two cards competing for the same hue.
// Not private: exposed so a unit test can compute its WCAG contrast
// ratio against the card fill it actually renders on top of.
const Color coachVisualAccent = Color(0xFF2DD4BF);

// Text drawn directly on the card's pale tinted fill (the "Picture"
// title) needs its own colour in light mode, for the same reason
// quick_check_card.dart's quickCheckTextAccent does: the bright teal only
// reads clearly on the near-black dark-mode tint, not the near-white
// light-mode one.
Color get coachVisualTextAccent =>
    AppColors.isLight ? const Color(0xFF0F766E) : coachVisualAccent;

/// Draws one validated [VisualSpec] inside a rounded card matching the
/// other Coach cards. Never shown for an invalid picture: [VisualSpec]
/// only exists once [parseVisual] has already validated it, so this
/// widget can draw unconditionally rather than re-checking anything.
class CoachVisualCard extends StatelessWidget {
  final VisualSpec spec;
  const CoachVisualCard({super.key, required this.spec});

  @override
  Widget build(BuildContext context) {
    const accent = coachVisualAccent;
    final textAccent = coachVisualTextAccent;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent.withAlpha(40),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withAlpha(140), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.image_rounded,
                  size: 15,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Picture',
                style: TextStyle(
                  color: textAccent,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Semantics(
            label: spec.caption,
            child: ExcludeSemantics(
              child: SizedBox(
                key: const Key('visualPictureBox'),
                // A number line is a single thin row, so it stays legible
                // much shorter than a function graph (which needs room
                // for both axes and their labels).
                height: spec is NumberLineVisual ? 150 : 260,
                width: double.infinity,
                child: switch (spec) {
                  NumberLineVisual v => _NumberLinePicture(
                    spec: v,
                    accent: accent,
                  ),
                  FunctionGraphVisual v => _FunctionGraphPicture(spec: v),
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            spec.caption,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Number line ──────────────────────────────────────────────────────

class _NumberLinePicture extends StatelessWidget {
  final NumberLineVisual spec;
  final Color accent;
  const _NumberLinePicture({required this.spec, required this.accent});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _NumberLinePainter(
        spec: spec,
        accent: accent,
        lineColor: AppColors.textPrimary,
      ),
    );
  }
}

class _NumberLinePainter extends CustomPainter {
  final NumberLineVisual spec;
  final Color accent;
  final Color lineColor;
  const _NumberLinePainter({
    required this.spec,
    required this.accent,
    required this.lineColor,
  });

  static const double _horizontalPad = 20;

  @override
  void paint(Canvas canvas, Size size) {
    final span = spec.max - spec.min;
    final lineY = size.height / 2;
    final usableWidth = size.width - _horizontalPad * 2;
    double xFor(double value) =>
        _horizontalPad + (value - spec.min) / span * usableWidth;

    final linePaint = Paint()
      ..color = lineColor.withAlpha(180)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(_horizontalPad, lineY),
      Offset(size.width - _horizontalPad, lineY),
      linePaint,
    );
    _drawArrowhead(canvas, Offset(_horizontalPad, lineY), -1, linePaint);
    _drawArrowhead(
      canvas,
      Offset(size.width - _horizontalPad, lineY),
      1,
      linePaint,
    );

    final tickPaint = Paint()
      ..color = lineColor.withAlpha(140)
      ..strokeWidth = 1.5;
    final tickCount = (span / spec.tickStep).round();
    for (var i = 0; i <= tickCount; i++) {
      final value = spec.min + i * spec.tickStep;
      final x = xFor(value);
      canvas.drawLine(
        Offset(x, lineY - 6),
        Offset(x, lineY + 6),
        tickPaint,
      );
      _drawText(
        canvas,
        formatAxisNumber(value),
        Offset(x, lineY + 11),
        lineColor,
      );
    }

    const barY = 16.0;
    for (final interval in spec.intervals) {
      final barPaint = Paint()
        ..color = accent
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.butt;
      final fromX = interval.from != null
          ? xFor(interval.from!)
          : _horizontalPad;
      final toX = interval.to != null
          ? xFor(interval.to!)
          : size.width - _horizontalPad;
      canvas.drawLine(
        Offset(fromX, lineY - barY),
        Offset(toX, lineY - barY),
        barPaint,
      );
      if (interval.from == null) {
        _drawArrowhead(
          canvas,
          Offset(fromX, lineY - barY),
          -1,
          Paint()
            ..color = accent
            ..strokeWidth = 3,
        );
      } else {
        _drawEndCap(canvas, Offset(fromX, lineY - barY), open: interval.fromOpen);
      }
      if (interval.to == null) {
        _drawArrowhead(
          canvas,
          Offset(toX, lineY - barY),
          1,
          Paint()
            ..color = accent
            ..strokeWidth = 3,
        );
      } else {
        _drawEndCap(canvas, Offset(toX, lineY - barY), open: interval.toOpen);
      }
    }

    for (final point in spec.points) {
      final x = xFor(point.value);
      final fillPaint = Paint()
        ..color = point.filled ? accent : Colors.transparent
        ..style = PaintingStyle.fill;
      final borderPaint = Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(Offset(x, lineY), 6, fillPaint);
      canvas.drawCircle(Offset(x, lineY), 6, borderPaint);
      // A label that just repeats the number already printed on the axis
      // tick below (for example "2" at value 2) is redundant, so it is
      // skipped; anything else is drawn in a band clearly above the
      // interval bar and its end circles (which occupy roughly barY-5 to
      // barY+5 above the line), so a label never overlaps them.
      if (point.label != null && point.label != formatAxisNumber(point.value)) {
        _drawText(canvas, point.label!, Offset(x, lineY - barY - 16), lineColor);
      }
    }
  }

  void _drawEndCap(Canvas canvas, Offset center, {required bool open}) {
    final fillPaint = Paint()
      ..color = open ? Colors.transparent : accent
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, 5, fillPaint);
    canvas.drawCircle(center, 5, borderPaint);
  }

  /// Draws a small arrowhead at [tip] pointing left ([dir] = -1) or right
  /// ([dir] = 1). The number line is always drawn horizontally, so this
  /// only ever needs the two horizontal directions, not general angles.
  void _drawArrowhead(Canvas canvas, Offset tip, double dir, Paint paint) {
    const double s = 6;
    final back = tip.dx - dir * s;
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(back, tip.dy - s * 0.6)
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(back, tip.dy + s * 0.6);
    canvas.drawPath(
      path,
      Paint()
        ..color = paint.color
        ..strokeWidth = paint.strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawText(Canvas canvas, String text, Offset center, Color color) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: 10.5)),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    painter.paint(canvas, Offset(center.dx - painter.width / 2, center.dy));
  }

  @override
  bool shouldRepaint(covariant _NumberLinePainter oldDelegate) =>
      oldDelegate.spec != spec || oldDelegate.accent != accent;
}

// ─── Function graph ───────────────────────────────────────────────────

class _FunctionGraphPicture extends StatelessWidget {
  final FunctionGraphVisual spec;
  const _FunctionGraphPicture({required this.spec});

  static const List<Color> _lineColors = [
    coachVisualAccent,
    Color(0xFFF472B6), // pink
    Color(0xFFA78BFA), // violet
  ];

  // Amber, clearly distinct from every curve colour above, so a labelled
  // point never reads as a 4th function; a white outline keeps it legible
  // over any of the three curve colours it might sit on top of.
  static const Color _pointColor = Color(0xFFFBBF24);

  @override
  Widget build(BuildContext context) {
    final lineBars = <LineChartBarData>[];
    for (var i = 0; i < spec.functions.length; i++) {
      final fn = spec.functions[i];
      final expr = SafeExpression.tryParse(fn.expr);
      // Already validated by parseVisual; re-checked defensively only so
      // a future bug there cannot crash the renderer.
      if (expr == null) continue;
      final segments = sampleFunctionSegments(
        expr,
        xMin: spec.xMin,
        xMax: spec.xMax,
        yMin: spec.yMin,
        yMax: spec.yMax,
      );
      for (final segment in segments) {
        lineBars.add(
          LineChartBarData(
            spots: [for (final (x, y) in segment) FlSpot(x, y)],
            isCurved: false,
            color: _lineColors[i % _lineColors.length],
            barWidth: 2.4,
            dotData: const FlDotData(show: false),
          ),
        );
      }
    }

    final labelledPoints = spec.points.where((p) => p.label != null).toList();
    final xInterval = niceTickInterval(spec.xMin, spec.xMax);
    final yInterval = niceTickInterval(spec.yMin, spec.yMax);
    final axisLabelStyle = TextStyle(color: AppColors.textMuted, fontSize: 10);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: LineChart(
            LineChartData(
              minX: spec.xMin,
              maxX: spec.xMax,
              minY: spec.yMin,
              maxY: spec.yMax,
              lineTouchData: const LineTouchData(enabled: false),
              gridData: FlGridData(
                show: true,
                horizontalInterval: yInterval,
                verticalInterval: xInterval,
                getDrawingHorizontalLine: (_) =>
                    FlLine(color: AppColors.border, strokeWidth: 0.5),
                getDrawingVerticalLine: (_) =>
                    FlLine(color: AppColors.border, strokeWidth: 0.5),
              ),
              borderData: FlBorderData(
                show: true,
                border: Border.all(color: AppColors.border, width: 0.5),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    interval: xInterval,
                    getTitlesWidget: (value, meta) => Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        formatAxisNumber(value),
                        style: axisLabelStyle,
                      ),
                    ),
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 34,
                    interval: yInterval,
                    getTitlesWidget: (value, meta) => Text(
                      formatAxisNumber(value),
                      style: axisLabelStyle,
                    ),
                  ),
                ),
              ),
              extraLinesData: ExtraLinesData(
                horizontalLines: [
                  if (spec.yMin <= 0 && spec.yMax >= 0)
                    HorizontalLine(y: 0, color: AppColors.textMuted, strokeWidth: 1),
                ],
                verticalLines: [
                  if (spec.xMin <= 0 && spec.xMax >= 0)
                    VerticalLine(x: 0, color: AppColors.textMuted, strokeWidth: 1),
                ],
              ),
              showingTooltipIndicators: const [],
              lineBarsData: [
                ...lineBars,
                for (final point in spec.points)
                  LineChartBarData(
                    spots: [FlSpot(point.x, point.y)],
                    isCurved: false,
                    barWidth: 0,
                    color: Colors.transparent,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, bar, index) =>
                          FlDotCirclePainter(
                            radius: 4,
                            color: _pointColor,
                            strokeWidth: 1.5,
                            strokeColor: Colors.white,
                          ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (spec.functions.any((f) => f.label != null) ||
            labelledPoints.isNotEmpty) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              for (var i = 0; i < spec.functions.length; i++)
                if (spec.functions[i].label != null)
                  _LegendEntry(
                    color: _lineColors[i % _lineColors.length],
                    text: spec.functions[i].label!,
                  ),
              for (final point in labelledPoints)
                _LegendEntry(color: _pointColor, text: point.label!),
            ],
          ),
        ],
      ],
    );
  }
}

class _LegendEntry extends StatelessWidget {
  final Color color;
  final String text;
  const _LegendEntry({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
      ],
    );
  }
}
