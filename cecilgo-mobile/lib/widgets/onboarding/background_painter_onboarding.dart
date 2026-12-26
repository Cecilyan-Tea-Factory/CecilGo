import 'dart:ui';

import 'package:flutter/material.dart';

/// Paints the subtle pale mint vector map/route lines and small circular nodes
/// shared across all 3 onboarding feature screens.
class OnboardingBackgroundPainter extends CustomPainter {
  const OnboardingBackgroundPainter();

  static final Paint _gridPaint = Paint()
    ..color = const Color(0xFFCEE3D4).withValues(alpha: 0.35)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.9;

  static final Paint _solidRoute = Paint()
    ..color = const Color(0xFFA7C4B1).withValues(alpha: 0.24)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2
    ..strokeCap = StrokeCap.round;

  static final Paint _dashedRoute = Paint()
    ..color = const Color(0xFF9AB8A5).withValues(alpha: 0.22)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2
    ..strokeCap = StrokeCap.round;

  static final Paint _nodePaint = Paint()
    ..color = const Color(0xFF9BBAA6).withValues(alpha: 0.36)
    ..style = PaintingStyle.fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;

    // Subtle vertical & horizontal map grid lines
    canvas.drawLine(Offset(w * 0.30, 0), Offset(w * 0.30, h), _gridPaint);
    canvas.drawLine(Offset(w * 0.69, 0), Offset(w * 0.69, h), _gridPaint);
    canvas.drawLine(Offset(0, h * 0.43), Offset(w, h * 0.43), _gridPaint);

    // Upper sweeping curve
    final topCurve = Path()
      ..moveTo(w * 0.05, h * 0.05)
      ..cubicTo(w * 0.38, h * 0.14, w * 0.64, h * 0.10, w * 0.98, h * 0.21);
    _drawDashedPath(canvas, topCurve, _dashedRoute, dashWidth: 4, dashSpace: 5);

    // Mid-left to bottom-right route curve
    final midCurve = Path()
      ..moveTo(-w * 0.02, h * 0.35)
      ..cubicTo(w * 0.25, h * 0.44, w * 0.56, h * 0.58, w * 0.96, h * 0.70);
    canvas.drawPath(midCurve, _solidRoute);

    // Sweeping dashed arc across middle-lower area (kept subtle behind text)
    final lowerArc = Path()
      ..moveTo(w * 0.06, h * 0.50)
      ..cubicTo(w * 0.24, h * 0.64, w * 0.58, h * 0.68, w * 0.95, h * 0.74);
    _drawDashedPath(canvas, lowerArc, _dashedRoute, dashWidth: 4, dashSpace: 6);

    // Diagonal cross line
    final diagLine = Path()
      ..moveTo(w * 0.12, h * 0.72)
      ..quadraticBezierTo(w * 0.46, h * 0.64, w * 0.84, h * 0.50);
    canvas.drawPath(diagLine, _solidRoute);

    // Small circular route nodes (kept above the bottom 25% so none sit near the dots)
    for (final offset in [
      Offset(w * 0.57, h * 0.08),
      Offset(w * 0.30, h * 0.51),
      Offset(w * 0.51, h * 0.64),
    ]) {
      canvas.drawCircle(offset, 3.6, _nodePaint);
    }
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
