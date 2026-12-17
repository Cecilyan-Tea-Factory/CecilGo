import 'dart:ui';

import 'package:flutter/material.dart';

/// Paints the pale mint-to-sage background gradient and subtle vector route
/// lines and nodes for WelcomeRoleScreen.
class RoleBackgroundPainter extends CustomPainter {
  const RoleBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final solidRoute = Paint()
      ..color = const Color(0xFF9EBCA8).withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;

    final dashedRoute = Paint()
      ..color = const Color(0xFF95B4A0).withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    // Upper-left to right dashed arc
    final topDashed = Path()
      ..moveTo(w * 0.02, h * 0.09)
      ..cubicTo(w * 0.34, h * 0.17, w * 0.65, h * 0.12, w * 0.68, h * 0.34);
    _drawDashedPath(canvas, topDashed, dashedRoute, dashWidth: 3.5, dashSpace: 5.5);

    // Left vertical sweeping dashed curve
    final leftArc = Path()
      ..moveTo(w * 0.20, h * 0.04)
      ..cubicTo(w * 0.32, h * 0.28, w * 0.04, h * 0.46, w * 0.08, h * 0.56)
      ..cubicTo(w * 0.14, h * 0.66, w * 0.28, h * 0.72, w * 0.38, h * 0.76);
    _drawDashedPath(canvas, leftArc, dashedRoute, dashWidth: 2.5, dashSpace: 5.5);

    // Sweeping solid curve across upper-mid
    final midSolid = Path()
      ..moveTo(w * 0.02, h * 0.36)
      ..cubicTo(w * 0.30, h * 0.24, w * 0.68, h * 0.28, w * 0.99, h * 0.15);
    canvas.drawPath(midSolid, solidRoute);

    // Lower-right sweeping dashed route
    final lowerDashed = Path()
      ..moveTo(w * 0.68, h * 0.34)
      ..cubicTo(w * 0.58, h * 0.45, w * 0.44, h * 0.52, w * 0.48, h * 0.58)
      ..cubicTo(w * 0.56, h * 0.65, w * 0.78, h * 0.69, w * 0.98, h * 0.73);
    _drawDashedPath(
      canvas,
      lowerDashed,
      dashedRoute,
      dashWidth: 4.0,
      dashSpace: 6.0,
    );

    // Subtle circular route nodes
    final nodePaint = Paint()
      ..color = const Color(0xFF93B39F).withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;

    for (final offset in [
      Offset(w * 0.34, h * 0.32),
      Offset(w * 0.50, h * 0.70),
    ]) {
      canvas.drawCircle(offset, 4.0, nodePaint);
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
