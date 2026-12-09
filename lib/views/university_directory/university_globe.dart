import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../core/theme.dart';
import '../../data/globe_land_dots.dart';
import '../../data/university_locations.dart';

const double _minZoom = 1.0;
const double _maxZoom = 6.0;
const double _autoRotatePauseZoom = 1.2;

/// Pure Flutter orthographic globe. Shows land dots and university pins,
/// supports drag to rotate with inertia, pinch and wheel zoom, and a slow
/// auto rotate when idle.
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
    with TickerProviderStateMixin {
  // Rotation state: lng is yaw (around vertical axis), lat is pitch (tilt).
  double _rotLng = 55.0;
  double _rotLat = 25.0;

  double _zoom = _minZoom;

  double _dragVelLng = 0.0;
  double _dragVelLat = 0.0;

  Offset? _lastFocalPoint;
  double _scaleStartZoom = _minZoom;
  bool _dragging = false;
  bool _reduceMotion = false;

  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  late final AnimationController _zoomAnimCtrl;
  Animation<double>? _zoomAnim;

  late List<_PinPoint> _pins;

  // The radius the globe would have at zoom 1.0, fitted to the painted box.
  double _paintedRadius = 0.0;

  @override
  void initState() {
    super.initState();
    _pins = _buildPins();
    _ticker = createTicker(_onTick)..start();
    _zoomAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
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
    } else if (_zoom <= _autoRotatePauseZoom) {
      // Slow idle auto rotation, paused while zoomed in.
      const degreesPerSecond = 4.0;
      _rotLng += degreesPerSecond * dt;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _zoomAnimCtrl.dispose();
    super.dispose();
  }

  void _onScaleStart(ScaleStartDetails details) {
    _dragging = true;
    _dragVelLng = 0.0;
    _dragVelLat = 0.0;
    _lastFocalPoint = details.focalPoint;
    _scaleStartZoom = _zoom;
    _zoomAnimCtrl.stop();
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final last = _lastFocalPoint;
    _lastFocalPoint = details.focalPoint;

    if (details.pointerCount > 1) {
      final target = (_scaleStartZoom * details.scale).clamp(
        _minZoom,
        _maxZoom,
      );
      setState(() => _zoom = target);
    }

    if (last == null) return;
    final dx = details.focalPoint.dx - last.dx;
    final dy = details.focalPoint.dy - last.dy;

    // Dragging right must move the surface right, which means decreasing
    // the centre longitude, so dLng carries the opposite sign of dx.
    // Dragging down must move the surface down, which means increasing
    // the centre latitude, so dLat carries the same sign as dy.
    // Sensitivity divides by zoom so dragging stays controllable up close.
    const baseSensitivity = 0.35;
    final sensitivity = baseSensitivity / _zoom;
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

  void _onScaleEnd(ScaleEndDetails details) {
    _dragging = false;
    _lastFocalPoint = null;
    if (_reduceMotion) {
      _dragVelLng = 0.0;
      _dragVelLat = 0.0;
    }
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final scrollingUp = event.scrollDelta.dy < 0;
    final canZoomIn = _zoom < _maxZoom - 0.001;
    final canZoomOut = _zoom > _minZoom + 0.001;
    if ((scrollingUp && !canZoomIn) || (!scrollingUp && !canZoomOut)) {
      // Already at a limit in this direction, let the page scroll instead
      // of trapping the pointer signal here.
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      _handlePointerScroll,
    );
  }

  void _handlePointerScroll(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    _zoomAnimCtrl.stop();
    final factor = math.exp(-event.scrollDelta.dy * 0.0012);
    final target = (_zoom * factor).clamp(_minZoom, _maxZoom);
    setState(() => _zoom = target);
  }

  void _animateZoomTo(double target) {
    final clamped = target.clamp(_minZoom, _maxZoom);
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _zoomAnimCtrl.stop();
      setState(() => _zoom = clamped);
      return;
    }
    final begin = _zoom;
    _zoomAnimCtrl
      ..stop()
      ..reset();
    _zoomAnim = Tween<double>(begin: begin, end: clamped).animate(
      CurvedAnimation(parent: _zoomAnimCtrl, curve: Curves.easeOut),
    );
    void listener() {
      setState(() => _zoom = _zoomAnim!.value);
    }

    _zoomAnim!.addListener(listener);
    _zoomAnimCtrl.forward().whenCompleteOrCancel(() {
      _zoomAnim?.removeListener(listener);
    });
  }

  void _zoomIn() => _animateZoomTo(_zoom * 1.5);

  void _zoomOut() => _animateZoomTo(_zoom / 1.5);

  void _onTapUp(TapUpDetails details) {
    final baseRadius = _paintedRadius;
    if (baseRadius <= 0) return;
    final radius = baseRadius * _zoom;
    final hits = <(String, double)>[];
    final center = Offset(baseRadius, baseRadius);
    final rotLat = _rotLat * math.pi / 180.0;
    final rotLng = _rotLng * math.pi / 180.0;

    for (final pin in _pins) {
      final projected = _project(pin.lat, pin.lng, rotLat, rotLng, radius);
      if (projected == null) continue;
      final point = center + projected;
      final dist = (point - details.localPosition).distance;
      if (dist <= 16.0) {
        hits.add((pin.name, projected.distance));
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

  /// Projects a lat/lng point to an offset from the sphere centre using an
  /// orthographic projection at the given radius. Returns null when the
  /// point is on the far hemisphere.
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

    return Offset(x2 * radius, -y2 * radius);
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
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Listener(
                        onPointerSignal: _onPointerSignal,
                        child: GestureDetector(
                          onScaleStart: _onScaleStart,
                          onScaleUpdate: _onScaleUpdate,
                          onScaleEnd: _onScaleEnd,
                          onTapUp: _onTapUp,
                          child: LayoutBuilder(
                            builder: (context, innerConstraints) {
                              // Use the size actually painted into, not the
                              // outer layout's requested size, so taps
                              // always match what is drawn.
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
                                  zoom: _zoom,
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
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: _ZoomControls(
                        canZoomIn: _zoom < _maxZoom - 0.001,
                        canZoomOut: _zoom > _minZoom + 0.001,
                        onZoomIn: _zoomIn,
                        onZoomOut: _zoomOut,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ZoomControls extends StatelessWidget {
  final bool canZoomIn;
  final bool canZoomOut;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  const _ZoomControls({
    required this.canZoomIn,
    required this.canZoomOut,
    required this.onZoomIn,
    required this.onZoomOut,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ZoomButton(
          icon: Icons.add,
          tooltip: 'Zoom in',
          enabled: canZoomIn,
          onPressed: onZoomIn,
        ),
        const SizedBox(height: 6),
        _ZoomButton(
          icon: Icons.remove,
          tooltip: 'Zoom out',
          enabled: canZoomOut,
          onPressed: onZoomOut,
        ),
      ],
    );
  }
}

class _ZoomButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback onPressed;

  const _ZoomButton({
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: tooltip,
      button: true,
      enabled: enabled,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: enabled ? onPressed : null,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 18,
                color: enabled ? AppColors.textPrimary : AppColors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlobePainter extends CustomPainter {
  final double rotLat;
  final double rotLng;
  final double zoom;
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
    required this.zoom,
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
    final baseRadius = math.min(size.width, size.height) / 2;
    if (baseRadius <= 0) return;
    final radius = baseRadius * zoom;
    final center = Offset(baseRadius, baseRadius);

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height));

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

    // Subtle growth with zoom, kept small so it reads as depth rather than
    // the dots simply getting bigger.
    final dotZoomFactor = 1.0 + (zoom - 1.0) * 0.1;

    final dotPaint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < globeLandDots.length - 1; i += 2) {
      final lat = globeLandDots[i];
      final lng = globeLandDots[i + 1];
      final result = _projectWithDepth(lat, lng, rotLatRad, rotLngRad, radius);
      if (result == null) continue;
      final offset = result.$1;
      final depth = result.$2;

      final fade = 0.35 + depth * 0.65;
      final dotRadius = (0.9 + depth * 1.1) * dotZoomFactor;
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

      // Pins keep the same on screen size at every zoom, so zooming in
      // spreads them apart instead of making them bigger.
      pinGlowPaint.color = pinGlowColor.withAlpha(
        (pinGlowColor.a * fade * 255).round(),
      );
      canvas.drawCircle(point, 7.0, pinGlowPaint);

      pinPaint.color = pinColor.withAlpha((pinColor.a * fade * 255).round());
      canvas.drawCircle(point, 3.2, pinPaint);
    }

    canvas.restore();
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
        oldDelegate.zoom != zoom ||
        oldDelegate.pins != pins ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.pinColor != pinColor;
  }
}
