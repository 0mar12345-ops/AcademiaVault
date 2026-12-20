import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import '../core/theme.dart';
import '../utils/chem_formula.dart';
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
              child: switch (spec) {
                // A number line is a single thin row, so it stays legible
                // much shorter than a function graph (which needs room
                // for both axes and their labels); it needs a little more
                // room again when it has an interval bar to draw above the
                // line than when it is just a bare line with ticks. Bar
                // model rows are a fixed height too, so their box can be
                // sized the same way. A table or reaction scheme has text
                // that may wrap onto more than one line depending on the
                // model's own content, so those two size to their actual
                // content instead of a guessed fixed box.
                NumberLineVisual v => SizedBox(
                  key: const Key('visualPictureBox'),
                  height: v.intervals.isNotEmpty ? 96.0 : 80.0,
                  width: double.infinity,
                  child: _NumberLinePicture(spec: v, accent: accent),
                ),
                FunctionGraphVisual v => SizedBox(
                  key: const Key('visualPictureBox'),
                  height: 260.0,
                  width: double.infinity,
                  child: _FunctionGraphPicture(spec: v),
                ),
                BarModelVisual v => SizedBox(
                  key: const Key('visualPictureBox'),
                  height: 60.0 * v.bars.length + 40.0,
                  width: double.infinity,
                  child: _BarModelPicture(spec: v),
                ),
                TableVisual v => SizedBox(
                  key: const Key('visualPictureBox'),
                  width: double.infinity,
                  child: _TablePicture(spec: v, accent: accent),
                ),
                ReactionSchemeVisual v => SizedBox(
                  key: const Key('visualPictureBox'),
                  width: double.infinity,
                  child: _ReactionSchemePicture(spec: v),
                ),
              },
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

  // The line sits a fixed distance above the bottom, just enough for its
  // tick marks and axis labels: everything the painter draws (bar,
  // points, their labels) lives above the line, so this is what lets the
  // SizedBox around this painter be sized to the content instead of
  // centering the line in a much taller box with empty space on both
  // sides.
  static const double _bottomSpace = 34;

  @override
  void paint(Canvas canvas, Size size) {
    final span = spec.max - spec.min;
    final lineY = size.height - _bottomSpace;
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
                    getTitlesWidget: (value, meta) => isAxisTickMultiple(
                          value,
                          xInterval,
                        )
                        ? Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              formatAxisNumber(value),
                              style: axisLabelStyle,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 34,
                    interval: yInterval,
                    getTitlesWidget: (value, meta) => isAxisTickMultiple(
                          value,
                          yInterval,
                        )
                        ? Text(formatAxisNumber(value), style: axisLabelStyle)
                        : const SizedBox.shrink(),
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

// ─── Bar model ────────────────────────────────────────────────────────

class _BarModelPicture extends StatelessWidget {
  final BarModelVisual spec;
  const _BarModelPicture({required this.spec});

  // Two soft alternating tints from the Coach's own teal accent, with a
  // dark text colour verified (see coach_visuals_contrast_test.dart) to
  // pass WCAG AA (4.5:1) against both. Fixed hex rather than theme-aware,
  // like the function graph's curve colours, so a bar model reads the
  // same regardless of light or dark mode.
  static const Color barSegmentTintA = Color(0xFFB7EEE4);
  static const Color barSegmentTintB = Color(0xFF7FDCC9);
  static const Color barSegmentTextColor = Color(0xFF0B3B35);

  static const double _labelColumnWidth = 64;
  static const double _endTotalColumnWidth = 64;
  static const double _barHeight = 30;

  @override
  Widget build(BuildContext context) {
    final barSums = [
      for (final bar in spec.bars)
        bar.segments.fold(0.0, (sum, s) => sum + s.value),
    ];
    final largestSum = barSums.reduce((a, b) => a > b ? a : b);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Room for the bar itself never includes the fixed-width label
        // column on its left or the end-total column on its right, so
        // the longest bar can never push the row's own total width past
        // what was actually given.
        final barAreaWidth =
            (constraints.maxWidth - _labelColumnWidth - _endTotalColumnWidth)
                .clamp(0.0, double.infinity);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // A bracket total above the bar only ever makes sense when
            // there is a single whole being split into parts; with more
            // than one bar there is no single "total" to point at, so no
            // bracket is drawn at all. Its text is always the app's own
            // sum of that bar's segment values, never anything the model
            // wrote, so it can never disagree with the bar underneath it.
            if (spec.bars.length == 1)
              Padding(
                padding: const EdgeInsets.only(
                  left: _labelColumnWidth,
                  bottom: 2,
                ),
                child: _TotalBracket(
                  width: barAreaWidth,
                  label: formatBarNumber(barSums.single, spec.unit),
                ),
              ),
            for (var i = 0; i < spec.bars.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              _BarRow(
                bar: spec.bars[i],
                barWidth: barAreaWidth * barSums[i] / largestSum,
                labelColumnWidth: _labelColumnWidth,
                endTotalColumnWidth: _endTotalColumnWidth,
                barHeight: _barHeight,
                unit: spec.unit,
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Formats a number the app computed for a bar model (a segment's own
/// value, or a bar's end total) with its optional unit, for example
/// "45 AED" or "8 parts". Never built from anything the model wrote.
String formatBarNumber(double value, String? unit) {
  final number = formatAxisNumber(value);
  return unit == null ? number : '$number $unit';
}

class _TotalBracket extends StatelessWidget {
  final double width;
  final String label;
  const _TotalBracket({required this.width, required this.label});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 2),
            height: 6,
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.textMuted, width: 1.2),
                left: BorderSide(color: AppColors.textMuted, width: 1.2),
                right: BorderSide(color: AppColors.textMuted, width: 1.2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  final BarModelBar bar;
  final double barWidth;
  final double labelColumnWidth;
  final double endTotalColumnWidth;
  final double barHeight;
  final String? unit;
  const _BarRow({
    required this.bar,
    required this.barWidth,
    required this.labelColumnWidth,
    required this.endTotalColumnWidth,
    required this.barHeight,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final sum = bar.segments.fold(0.0, (s, seg) => s + seg.value);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: labelColumnWidth,
          child: bar.label == null
              ? null
              : Text(
                  bar.label!,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Row(
            children: [
              for (var i = 0; i < bar.segments.length; i++)
                _BarSegmentBox(
                  segment: bar.segments[i],
                  unit: unit,
                  width: barWidth * bar.segments[i].value / sum,
                  height: barHeight,
                  fill: i.isEven
                      ? _BarModelPicture.barSegmentTintA
                      : _BarModelPicture.barSegmentTintB,
                  textColor: _BarModelPicture.barSegmentTextColor,
                ),
            ],
          ),
        ),
        // The bar's own end total, so the reader never has to add the
        // segments up themselves; always the app's own sum, never a
        // number the model wrote. A fixed-width column, with the one
        // long unlikely case (an 8-character unit on a 3+ digit sum)
        // clipped rather than pushing the row wider than it was given.
        SizedBox(
          width: endTotalColumnWidth,
          child: Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Text(
              formatBarNumber(sum, unit),
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}

class _BarSegmentBox extends StatelessWidget {
  final BarSegment segment;
  final String? unit;
  final double width;
  final double height;
  final Color fill;
  final Color textColor;
  const _BarSegmentBox({
    required this.segment,
    required this.unit,
    required this.width,
    required this.height,
    required this.fill,
    required this.textColor,
  });

  static const TextStyle _labelStyle = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
  );

  double _textWidth(String text) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: _labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    return painter.width;
  }

  @override
  Widget build(BuildContext context) {
    // The number is always the app's own computed value and unit, never
    // the model's label text, so a segment can never show a number that
    // disagrees with its own width. The model's short label, when given,
    // is shown alongside it only if both fit; otherwise the number alone
    // is shown, and if even that does not fit, nothing is drawn at all
    // rather than clipped or overflowing: the segment's colour and
    // relative width still carry the meaning on their own.
    final numberText = formatBarNumber(segment.value, unit);
    final withLabel = '${segment.label} $numberText';
    final String? text;
    if (_textWidth(withLabel) + 8 <= width) {
      text = withLabel;
    } else if (_textWidth(numberText) + 8 <= width) {
      text = numberText;
    } else {
      text = null;
    }

    return Container(
      width: width,
      height: height,
      color: fill,
      alignment: Alignment.center,
      child: text == null
          ? null
          : Text(
              text,
              style: _labelStyle.copyWith(color: textColor),
              maxLines: 1,
              overflow: TextOverflow.clip,
            ),
    );
  }
}

// ─── Table ────────────────────────────────────────────────────────────

class _TablePicture extends StatelessWidget {
  final TableVisual spec;
  final Color accent;
  const _TablePicture({required this.spec, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _TableRowWidget(
          cells: spec.columns,
          isHeader: true,
          rowHighlighted: false,
          highlightColumn: spec.highlightColumn,
          accent: accent,
        ),
        for (var r = 0; r < spec.rows.length; r++) ...[
          Divider(height: 1, thickness: 1, color: AppColors.border),
          _TableRowWidget(
            cells: spec.rows[r],
            isHeader: false,
            rowHighlighted: r == spec.highlightRow,
            highlightColumn: spec.highlightColumn,
            accent: accent,
          ),
        ],
      ],
    );
  }
}

class _TableRowWidget extends StatelessWidget {
  final List<String> cells;
  final bool isHeader;
  final bool rowHighlighted;
  final int? highlightColumn;
  final Color accent;
  const _TableRowWidget({
    required this.cells,
    required this.isHeader,
    required this.rowHighlighted,
    required this.highlightColumn,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isHeader
          ? accent.withAlpha(50)
          : (rowHighlighted ? accent.withAlpha(35) : null),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var c = 0; c < cells.length; c++)
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                color: (!isHeader && !rowHighlighted && c == highlightColumn)
                    ? accent.withAlpha(35)
                    : null,
                child: Text(
                  cells[c],
                  softWrap: true,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: isHeader ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Reaction scheme ──────────────────────────────────────────────────

class _ReactionSchemePicture extends StatelessWidget {
  final ReactionSchemeVisual spec;
  const _ReactionSchemePicture({required this.spec});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 10,
      children: [
        for (var i = 0; i < spec.reactants.length; i++) ...[
          if (i > 0) const _PlusSign(),
          _SpeciesChip(species: spec.reactants[i]),
        ],
        _ReactionArrowWidget(
          conditions: spec.conditions,
          below: spec.below,
          arrow: spec.arrow,
        ),
        for (var i = 0; i < spec.products.length; i++) ...[
          if (i > 0) const _PlusSign(),
          _SpeciesChip(species: spec.products[i]),
        ],
      ],
    );
  }
}

class _PlusSign extends StatelessWidget {
  const _PlusSign();

  @override
  Widget build(BuildContext context) {
    return Text(
      '+',
      style: TextStyle(
        color: AppColors.textSecondary,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _SpeciesChip extends StatelessWidget {
  final ReactionSpecies species;
  const _SpeciesChip({required this.species});

  @override
  Widget build(BuildContext context) {
    final latex = formulaToLatex(species.formula);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: coachVisualAccent.withAlpha(30),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: coachVisualAccent.withAlpha(120)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Already validated by parseVisual, so latex is never null here;
          // the fallback to the raw formula only guards a future bug in
          // this file from crashing the renderer.
          GptMarkdown(
            latex == null ? species.formula : '\$$latex\$',
            useDollarSignsForLatex: true,
            html: false,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
          ),
          if (species.name != null) ...[
            const SizedBox(height: 2),
            Text(
              species.name!,
              style: TextStyle(color: AppColors.textMuted, fontSize: 9.5),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReactionArrowWidget extends StatelessWidget {
  final String? conditions;
  final String? below;
  final ReactionArrow arrow;
  const _ReactionArrowWidget({
    required this.conditions,
    required this.below,
    required this.arrow,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(color: AppColors.textSecondary, fontSize: 9.5);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (conditions != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 1),
            child: Text(conditions!, style: textStyle, textAlign: TextAlign.center),
          ),
        CustomPaint(
          size: const Size(44, 18),
          painter: _ArrowPainter(
            color: AppColors.textPrimary,
            equilibrium: arrow == ReactionArrow.equilibrium,
          ),
        ),
        if (below != null)
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Text(below!, style: textStyle, textAlign: TextAlign.center),
          ),
      ],
    );
  }
}

class _ArrowPainter extends CustomPainter {
  final Color color;
  final bool equilibrium;
  const _ArrowPainter({required this.color, required this.equilibrium});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    if (!equilibrium) {
      final y = size.height / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      final path = Path()
        ..moveTo(size.width, y)
        ..lineTo(size.width - 6, y - 4)
        ..moveTo(size.width, y)
        ..lineTo(size.width - 6, y + 4);
      canvas.drawPath(path, paint..style = PaintingStyle.stroke);
      return;
    }

    // A double harpoon: two half-arrows, one pointing each way, stacked
    // with a small gap, standard notation for a reversible reaction.
    final topY = size.height * 0.35;
    final bottomY = size.height * 0.65;
    canvas.drawLine(Offset(2, topY), Offset(size.width, topY), paint);
    final topHead = Path()
      ..moveTo(size.width, topY)
      ..lineTo(size.width - 6, topY - 4);
    canvas.drawPath(topHead, paint..style = PaintingStyle.stroke);

    canvas.drawLine(Offset(0, bottomY), Offset(size.width - 2, bottomY), paint);
    final bottomHead = Path()
      ..moveTo(0, bottomY)
      ..lineTo(6, bottomY + 4);
    canvas.drawPath(bottomHead, paint..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.equilibrium != equilibrium;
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
