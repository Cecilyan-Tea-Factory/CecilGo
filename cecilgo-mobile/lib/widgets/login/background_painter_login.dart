import 'dart:ui';

import 'package:flutter/material.dart';

/// Paints subtle vector dashed/solid route lines
/// on the LoginScreen pale mint background.
class LoginBackgroundPainter extends CustomPainter {
  const LoginBackgroundPainter();

  static final Paint _solidRoute = Paint()
    ..color = const Color(0xFF9EBCA8).withValues(alpha: 0.40)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.3
    ..strokeCap = StrokeCap.round;

  static final Paint _dashedRoute = Paint()
    ..color = const Color(0xFF95B4A0).withValues(alpha: 0.42)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;

    final topDashed = Path()
      ..moveTo(w * 0.02, h * 0.08)
      ..cubicTo(w * 0.35, h * 0.16, w * 0.65, h * 0.11, w * 0.68, h * 0.31);
    _drawDashedPath(canvas, topDashed, _dashedRoute, dashWidth: 3.5, dashSpace: 5.5);

    final leftArc = Path()
      ..moveTo(w * 0.19, h * 0.04)
      ..cubicTo(w * 0.30, h * 0.25, w * 0.08, h * 0.45, w * 0.12, h * 0.56)
      ..cubicTo(w * 0.16, h * 0.66, w * 0.28, h * 0.72, w * 0.37, h * 0.77);
    _drawDashedPath(canvas, leftArc, _dashedRoute, dashWidth: 2.5, dashSpace: 5.5);

    final midSolid = Path()
      ..moveTo(w * 0.02, h * 0.36)
      ..cubicTo(w * 0.30, h * 0.23, w * 0.68, h * 0.27, w * 0.99, h * 0.15);
    canvas.drawPath(midSolid, _solidRoute);

    final lowerDashed = Path()
      ..moveTo(w * 0.68, h * 0.31)
      ..cubicTo(w * 0.60, h * 0.44, w * 0.56, h * 0.56, w * 0.68, h * 0.66)
      ..cubicTo(w * 0.78, h * 0.73, w * 0.88, h * 0.75, w * 0.98, h * 0.77);
    _drawDashedPath(
      canvas,
      lowerDashed,
      _dashedRoute,
      dashWidth: 4.0,
      dashSpace: 6.0,
    );
  }

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dashWidth,
    required double dashSpace,
  }) {
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final double next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
