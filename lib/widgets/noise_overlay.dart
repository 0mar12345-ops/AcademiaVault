import 'dart:math';
import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Barely-visible grain painted over the background so it doesn't read
/// as flat/sterile. Fixed seed so the pattern is stable across rebuilds.
class NoiseOverlay extends StatelessWidget {
  final double opacity;
  const NoiseOverlay({super.key, this.opacity = 0.05});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: CustomPaint(
          painter: _NoisePainter(isLight: AppColors.isLight),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _NoisePainter extends CustomPainter {
  static const _tile = 96.0;
  static const _dotsPerTile = 70;

  final bool isLight;
  _NoisePainter({required this.isLight});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (isLight ? Colors.black : Colors.white).withAlpha(60);
    var tileIndex = 0;
    for (double y = 0; y < size.height; y += _tile) {
      for (double x = 0; x < size.width; x += _tile) {
        final random = Random(tileIndex);
        for (var i = 0; i < _dotsPerTile; i++) {
          final dx = x + random.nextDouble() * _tile;
          final dy = y + random.nextDouble() * _tile;
          canvas.drawRect(Rect.fromLTWH(dx, dy, 1, 1), paint);
        }
        tileIndex++;
      }
    }
  }

  @override
  bool shouldRepaint(_NoisePainter oldDelegate) =>
      oldDelegate.isLight != isLight;
}
