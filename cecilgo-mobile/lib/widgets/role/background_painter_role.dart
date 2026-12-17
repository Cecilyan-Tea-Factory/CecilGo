import 'dart:ui';

import 'package:flutter/material.dart';

/// Paints the pale mint-to-sage background gradient and subtle vector route
/// lines and nodes for WelcomeRoleScreen.
class RoleBackgroundPainter extends CustomPainter {
  const RoleBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {}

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
