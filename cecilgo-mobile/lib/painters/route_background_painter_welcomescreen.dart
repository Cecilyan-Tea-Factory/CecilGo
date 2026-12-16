import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/cecilgo_colors.dart';

/// Paints delicate, sweeping Bezier logistics routes, dashed accents,
/// and hollow route nodes across the welcome screen background.
class RouteBackgroundPainter extends CustomPainter {
  const RouteBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final sageThin = Paint()
      ..color = CecilGoColors.sageRoute.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;

    final sageMedium = Paint()
      ..color = CecilGoColors.sageRoute.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round;

    final goldPaint = Paint()
      ..color = CecilGoColors.goldRoute.withValues(alpha: 0.40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    final limePaint = Paint()
      ..color = CecilGoColors.limeRoute.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    // 1. Upper-left sweeping sage curves
    final leftArc1 = Path()
      ..moveTo(w * 0.25, -h * 0.02)
      ..cubicTo(w * 0.24, h * 0.22, w * 0.19, h * 0.44, -w * 0.02, h * 0.54);
    canvas.drawPath(leftArc1, sageMedium);

    final leftArc2 = Path()
      ..moveTo(w * 0.265, -h * 0.02)
      ..cubicTo(w * 0.245, h * 0.23, w * 0.14, h * 0.41, -w * 0.02, h * 0.48);
    canvas.drawPath(leftArc2, sageThin);

    final topLeftFaint = Path()
      ..moveTo(-w * 0.02, h * 0.17)
      ..quadraticBezierTo(w * 0.11, h * 0.11, w * 0.15, -h * 0.01);
    canvas.drawPath(topLeftFaint, sageThin);

    // 2. Top-left to right lime-green diagonal curve
    final limeCurve = Path()
      ..moveTo(w * 0.22, -h * 0.01)
      ..cubicTo(w * 0.46, h * 0.12, w * 0.71, h * 0.26, w * 1.02, h * 0.23);
    canvas.drawPath(limeCurve, limePaint);

    // 3. Top-right to left warm gold/amber curve
    final topGoldCurve = Path()
      ..moveTo(w * 0.77, -h * 0.01)
      ..cubicTo(w * 0.56, h * 0.10, w * 0.30, h * 0.25, -w * 0.02, h * 0.235);
    canvas.drawPath(topGoldCurve, goldPaint);

    // 4. Right side long sweeping sage route
    final rightSweep = Path()
      ..moveTo(w * 0.89, -h * 0.01)
      ..cubicTo(w * 0.78, h * 0.18, w * 0.72, h * 0.32, w * 0.82, h * 0.42)
      ..cubicTo(w * 0.90, h * 0.51, w * 0.96, h * 0.63, w * 1.01, h * 0.73);
    canvas.drawPath(rightSweep, sageMedium);

    final rightBranch = Path()
      ..moveTo(w * 0.82, h * 0.42)
      ..cubicTo(w * 0.87, h * 0.56, w * 0.93, h * 0.74, w * 0.97, h * 0.98);
    canvas.drawPath(rightBranch, sageThin);

    // 5. Mid-left to bottom-right crossing sage routes
    final midSweep1 = Path()
      ..moveTo(-w * 0.02, h * 0.415)
      ..cubicTo(w * 0.36, h * 0.49, w * 0.62, h * 0.68, w * 0.73, h * 0.94);
    canvas.drawPath(midSweep1, sageMedium);

    final midSweep2 = Path()
      ..moveTo(-w * 0.02, h * 0.51)
      ..cubicTo(w * 0.32, h * 0.63, w * 0.68, h * 0.72, w * 0.98, h * 0.87);
    canvas.drawPath(midSweep2, sageThin);

    // 6. Lower-middle warm gold/amber arc with subtle dashed accent
    final lowerGoldArc = Path()
      ..moveTo(-w * 0.02, h * 0.72)
      ..cubicTo(w * 0.23, h * 0.66, w * 0.56, h * 0.70, w * 0.92, h * 0.90);
    canvas.drawPath(lowerGoldArc, goldPaint);

    final lowerGoldDashed = Path()
      ..moveTo(-w * 0.02, h * 0.728)
      ..cubicTo(w * 0.23, h * 0.67, w * 0.55, h * 0.71, w * 0.90, h * 0.91);
    _drawDashedPath(
      canvas,
      lowerGoldDashed,
      goldPaint..strokeWidth = 1.1,
      dashWidth: 5.0,
      dashSpace: 4.5,
    );

    // 7. Subtle dashed sage accent near bottom-left
    final bottomLeftDashed = Path()
      ..moveTo(-w * 0.02, h * 0.89)
      ..quadraticBezierTo(w * 0.22, h * 0.86, w * 0.46, h * 0.90);
    _drawDashedPath(
      canvas,
      bottomLeftDashed,
      sageThin,
      dashWidth: 4.5,
      dashSpace: 4.0,
    );

    // 8. Hollow circular route nodes / pins
    _drawRouteNode(
      canvas,
      Offset(w * 0.185, h * 0.125),
      radius: 3.5,
      strokeColor: CecilGoColors.sageRoute.withValues(alpha: 0.65),
    );
    _drawRouteNode(
      canvas,
      Offset(w * 0.105, h * 0.235),
      radius: 3.5,
      strokeColor: CecilGoColors.goldRoute.withValues(alpha: 0.70),
    );
    _drawRouteNode(
      canvas,
      Offset(w * 0.865, h * 0.05),
      radius: 3.8,
      strokeColor: CecilGoColors.sageRoute.withValues(alpha: 0.75),
    );
    _drawRouteNode(
      canvas,
      Offset(w * 0.82, h * 0.42),
      radius: 5.8,
      strokeColor: CecilGoColors.sageRoute.withValues(alpha: 0.85),
      doubleRing: true,
    );
    _drawRouteNode(
      canvas,
      Offset(w * 0.995, h * 0.545),
      radius: 3.5,
      strokeColor: CecilGoColors.sageRoute.withValues(alpha: 0.65),
    );
  }

  void _drawRouteNode(
    Canvas canvas,
    Offset center, {
    required double radius,
    required Color strokeColor,
    bool doubleRing = false,
  }) {
    final fillPaint = Paint()
      ..color = CecilGoColors.mintBackgroundTop
      ..style = PaintingStyle.fill;

    final ringPaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(center, radius, fillPaint);
    canvas.drawCircle(center, radius, ringPaint);

    if (doubleRing) {
      canvas.drawCircle(
        center,
        radius * 0.45,
        ringPaint..strokeWidth = 1.4,
      );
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
