import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../core/theme.dart';
import '../../data/globe_land_dots.dart';
import '../../data/university_locations.dart';

/// Pure Flutter orthographic globe. Shows land dots and university pins,
/// supports drag to rotate with inertia and a slow auto rotate when idle.
class UniversityGlobe extends StatefulWidget {
  const UniversityGlobe({
    super.key,
    required this.universityNames,
    required this.onSelect,
  });

  /// Only these names get pins, so the caller's region filter can drive it.
  final List<String> universityNames;

  /// Called with every pin within the tap radius, nearest first.
  final void Function(List<String> names) onSelect;

  @override
  State<UniversityGlobe> createState() => _UniversityGlobeState();
}

class _PinPoint {
  final String name;
  final double lat;
  final double lng;
  const _PinPoint(this.name, this.lat, this.lng);
}

class _UniversityGlobeState extends State<UniversityGlobe>
    with SingleTickerProviderStateMixin {
  // Rotation state: lng is yaw (around vertical axis), lat is pitch (tilt).
  double _rotLng = 55.0;
  double _rotLat = 25.0;

  double _dragVelLng = 0.0;
  double _dragVelLat = 0.0;

  Offset? _lastDragLocal;
  bool _dragging = false;
  bool _reduceMotion = false;

  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  late List<_PinPoint> _pins;

  double _paintedRadius = 0.0;

  @override
  void initState() {
    super.initState();
    _pins = _buildPins();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void didUpdateWidget(UniversityGlobe oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.universityNames != widget.universityNames) {
      _pins = _buildPins();
    }
  }

  List<_PinPoint> _buildPins() {
    final pins = <_PinPoint>[];
    for (final name in widget.universityNames) {
      final loc = universityLocations[name];
      if (loc != null) {
        pins.add(_PinPoint(name, loc.lat, loc.lng));
      }
    }
    return pins;
  }

  void _onTick(Duration elapsed) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    _reduceMotion = reduceMotion;

    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }
    final dtMs = (elapsed - _lastTick).inMilliseconds;
    _lastTick = elapsed;
    if (dtMs <= 0) return;
    final dt = dtMs / 1000.0;

    if (_dragging) return;

    if (reduceMotion) {
      _dragVelLng = 0.0;
      _dragVelLat = 0.0;
      return;
    }

    final hasInertia = _dragVelLng.abs() > 0.01 || _dragVelLat.abs() > 0.01;
    if (hasInertia) {
      _rotLng += _dragVelLng * dt;
      _rotLat += _dragVelLat * dt;
      _rotLat = _rotLat.clamp(-70.0, 70.0);
      const decay = 0.90;
      final decayFactor = math.pow(decay, dtMs / 16.0).toDouble();
      _dragVelLng *= decayFactor;
      _dragVelLat *= decayFactor;
      setState(() {});
    } else {
      // Slow idle auto rotation.
      const degreesPerSecond = 4.0;
      _rotLng += degreesPerSecond * dt;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    _dragging = true;
    _dragVelLng = 0.0;
    _dragVelLat = 0.0;
    _lastDragLocal = details.localPosition;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final last = _lastDragLocal;
    _lastDragLocal = details.localPosition;
    if (last == null) return;
    final dx = details.localPosition.dx - last.dx;
    final dy = details.localPosition.dy - last.dy;

    const sensitivity = 0.35;
    // Dragging right must move the surface right, which means decreasing
    // the centre longitude, so dLng carries the opposite sign of dx.
    // Dragging down must move the surface down, which means increasing
    // the centre latitude, so dLat carries the same sign as dy.
    final dLng = -dx * sensitivity;
    final dLat = dy * sensitivity;

    setState(() {
      _rotLng += dLng;
      _rotLat = (_rotLat + dLat).clamp(-70.0, 70.0);
    });

    if (!_reduceMotion) {
      _dragVelLng = dLng * 30.0;
      _dragVelLat = dLat * 30.0;
    }
  }

  void _onPanEnd(DragEndDetails details) {
    _dragging = false;
    _lastDragLocal = null;
    if (_reduceMotion) {
      _dragVelLng = 0.0;
      _dragVelLat = 0.0;
    }
  }

  void _onTapUp(TapUpDetails details) {
    final radius = _paintedRadius;
    if (radius <= 0) return;
    final hits = <(String, double)>[];
    final center = Offset(radius, radius);
    final rotLat = _rotLat * math.pi / 180.0;
    final rotLng = _rotLng * math.pi / 180.0;

    for (final pin in _pins) {
      final projected = _project(pin.lat, pin.lng, rotLat, rotLng, radius);
      if (projected == null) continue;
      final dist = (projected - details.localPosition).distance;
      if (dist <= 16.0) {
        hits.add((pin.name, (projected - center).distance));
      }
    }

    if (hits.isEmpty) return;
    hits.sort((a, b) {
      final da = (a.$2);
      final db = (b.$2);
      return da.compareTo(db);
    });
    widget.onSelect(hits.map((h) => h.$1).toList());
  }

  /// Projects a lat/lng point to screen space using an orthographic
  /// projection. Returns null when the point is on the far hemisphere.
  Offset? _project(
    double lat,
    double lng,
    double rotLat,
    double rotLng,
    double radius,
  ) {
    final latRad = lat * math.pi / 180.0;
    final lngRad = lng * math.pi / 180.0;

    // Point on unit sphere.
    final x0 = math.cos(latRad) * math.sin(lngRad);
    final y0 = math.sin(latRad);
    final z0 = math.cos(latRad) * math.cos(lngRad);

    // Rotate by -rotLng around the vertical axis.
    final cosLng = math.cos(-rotLng);
    final sinLng = math.sin(-rotLng);
    final x1 = x0 * cosLng + z0 * sinLng;
    final z1 = -x0 * sinLng + z0 * cosLng;
    final y1 = y0;

    // Rotate by rotLat around the horizontal axis.
    final cosLat = math.cos(rotLat);
    final sinLat = math.sin(rotLat);
    final y2 = y1 * cosLat - z1 * sinLat;
    final z2 = y1 * sinLat + z1 * cosLat;
    final x2 = x1;

    if (z2 < 0) return null;

    final cx = radius + x2 * radius;
    final cy = radius - y2 * radius;
    return Offset(cx, cy);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    _reduceMotion = reduceMotion;

    return LayoutBuilder(
      builder: (context, constraints) {
        var side = constraints.maxWidth;
        if (!side.isFinite || side <= 0) side = 0;
        side = side.clamp(0.0, 520.0);

        if (side < 1) {
          return const SizedBox.shrink();
        }

        return Center(
          child: Semantics(
            label:
                'Interactive globe showing ${_pins.length} universities. '
                'Drag to rotate.',
            child: AspectRatio(
              aspectRatio: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: side, maxHeight: side),
                child: GestureDetector(
                  onPanStart: _onPanStart,
                  onPanUpdate: _onPanUpdate,
                  onPanEnd: _onPanEnd,
                  onTapUp: _onTapUp,
                  child: LayoutBuilder(
                    builder: (context, innerConstraints) {
                      // Use the size actually painted into, not the outer
                      // layout's requested size, so taps always match what
                      // is drawn.
                      _paintedRadius =
                          math.min(
                            innerConstraints.maxWidth,
                            innerConstraints.maxHeight,
                          ) /
                          2;
                      return CustomPaint(
                        size: Size(
                          innerConstraints.maxWidth,
                          innerConstraints.maxHeight,
                        ),
                        painter: _GlobePainter(
                          rotLat: _rotLat,
                          rotLng: _rotLng,
                          pins: _pins,
                          backgroundColor: AppColors.surfaceElevated,
                          edgeColor: AppColors.primaryGlow,
                          dotColor: AppColors.textSecondary,
                          pinColor: AppColors.primary,
                          pinGlowColor: AppColors.primaryGlow,
                          borderColor: AppColors.border,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GlobePainter extends CustomPainter {
  final double rotLat;
  final double rotLng;
  final List<_PinPoint> pins;
  final Color backgroundColor;
  final Color edgeColor;
  final Color dotColor;
  final Color pinColor;
  final Color pinGlowColor;
  final Color borderColor;

  _GlobePainter({
    required this.rotLat,
    required this.rotLng,
    required this.pins,
    required this.backgroundColor,
    required this.edgeColor,
    required this.dotColor,
    required this.pinColor,
    required this.pinGlowColor,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) / 2;
    if (radius <= 0) return;
    final center = Offset(radius, radius);

    final spherePaint = Paint()..color = backgroundColor;
    canvas.drawCircle(center, radius, spherePaint);

    final edgePaint = Paint()
      ..shader = RadialGradient(
        colors: [backgroundColor.withAlpha(0), edgeColor],
        stops: const [0.78, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, edgePaint);

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = borderColor;
    canvas.drawCircle(center, radius, borderPaint);

    final rotLatRad = rotLat * math.pi / 180.0;
    final rotLngRad = rotLng * math.pi / 180.0;

    final dotPaint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < globeLandDots.length - 1; i += 2) {
      final lat = globeLandDots[i];
      final lng = globeLandDots[i + 1];
      final result = _projectWithDepth(lat, lng, rotLatRad, rotLngRad, radius);
      if (result == null) continue;
      final offset = result.$1;
      final depth = result.$2;

      final fade = 0.35 + depth * 0.65;
      final dotRadius = 0.9 + depth * 1.1;
      dotPaint.color = dotColor.withAlpha((dotColor.a * fade * 255).round());
      canvas.drawCircle(center + offset, dotRadius, dotPaint);
    }

    final pinGlowPaint = Paint()..style = PaintingStyle.fill;
    final pinPaint = Paint()..style = PaintingStyle.fill;

    for (final pin in pins) {
      final result = _projectWithDepth(
        pin.lat,
        pin.lng,
        rotLatRad,
        rotLngRad,
        radius,
      );
      if (result == null) continue;
      final offset = result.$1;
      final depth = result.$2;

      final fade = 0.5 + depth * 0.5;
      final point = center + offset;

      pinGlowPaint.color = pinGlowColor.withAlpha(
        (pinGlowColor.a * fade * 255).round(),
      );
      canvas.drawCircle(point, 7.0, pinGlowPaint);

      pinPaint.color = pinColor.withAlpha((pinColor.a * fade * 255).round());
      canvas.drawCircle(point, 3.2, pinPaint);
    }
  }

  /// Projects lat/lng to an offset from the sphere center plus a depth
  /// value in [0, 1] (1 is facing the viewer directly, near 0 is near the
  /// visible edge). Returns null for points on the far hemisphere.
  (Offset, double)? _projectWithDepth(
    double lat,
    double lng,
    double rotLatRad,
    double rotLngRad,
    double radius,
  ) {
    final latRad = lat * math.pi / 180.0;
    final lngRad = lng * math.pi / 180.0;

    final x0 = math.cos(latRad) * math.sin(lngRad);
    final y0 = math.sin(latRad);
    final z0 = math.cos(latRad) * math.cos(lngRad);

    final cosLng = math.cos(-rotLngRad);
    final sinLng = math.sin(-rotLngRad);
    final x1 = x0 * cosLng + z0 * sinLng;
    final z1 = -x0 * sinLng + z0 * cosLng;
    final y1 = y0;

    final cosLat = math.cos(rotLatRad);
    final sinLat = math.sin(rotLatRad);
    final y2 = y1 * cosLat - z1 * sinLat;
    final z2 = y1 * sinLat + z1 * cosLat;
    final x2 = x1;

    if (z2 < 0) return null;

    final offset = Offset(x2 * radius, -y2 * radius);
    return (offset, z2.clamp(0.0, 1.0));
  }

  @override
  bool shouldRepaint(covariant _GlobePainter oldDelegate) {
    return oldDelegate.rotLat != rotLat ||
        oldDelegate.rotLng != rotLng ||
        oldDelegate.pins != pins ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.pinColor != pinColor;
  }
}
