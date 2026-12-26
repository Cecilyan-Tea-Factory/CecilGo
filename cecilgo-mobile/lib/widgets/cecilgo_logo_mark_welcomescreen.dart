import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/cecilgo_colors.dart';

/// Displays the CecilGo pin logo mark from assets with a vector CustomPainter fallback.
class CecilGoLogoMark extends StatelessWidget {
  const CecilGoLogoMark({super.key, this.width = 140});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/cecilgo_logo.png',
      width: width,
      cacheWidth: 480,
      gaplessPlayback: true,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, error, stackTrace) {
        return CustomPaint(
          size: Size(width, width * 1.38),
          painter: const CecilGoLogoPainter(),
        );
      },
    );
  }
}

/// Vector fallback painter for the CecilGo map-pin logo mark:
/// concentric forest-green "C" & "G" road bands, delivery van silhouette,
/// vibrant green tea leaf, and metallic gold pointed tip.
class CecilGoLogoPainter extends CustomPainter {
  const CecilGoLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = w * 0.39;

    final pinPaint = Paint()
      ..color = CecilGoColors.forestPin
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..strokeCap = StrokeCap.round;

    // Outer map-pin silhouette
    final outerPin = Path()
      ..moveTo(cx, h * 0.96)
      ..cubicTo(w * 0.14, h * 0.72, w * 0.06, h * 0.52, w * 0.06, cy)
      ..arcToPoint(
        Offset(w * 0.94, cy),
        radius: Radius.circular(w * 0.44),
        clockwise: true,
      )
      ..cubicTo(w * 0.94, h * 0.52, w * 0.86, h * 0.72, cx, h * 0.96)
      ..close();
    canvas.drawPath(outerPin, pinPaint);

    // Inner concentric "C" / "G" road band
    final innerArcRect = Rect.fromCircle(
      center: Offset(cx, cy),
      radius: w * 0.34,
    );
    canvas.drawArc(
      innerArcRect,
      -math.pi * 0.12,
      -math.pi * 1.35,
      false,
      pinPaint..strokeWidth = w * 0.048,
    );

    // Horizontal "G" crossbar connecting into the pin
    canvas.drawLine(
      Offset(w * 0.62, cy + w * 0.08),
      Offset(w * 0.93, cy + w * 0.08),
      pinPaint..strokeWidth = w * 0.05,
    );

    // Delivery van silhouette in the upper cavity
    final vanPaint = Paint()
      ..color = CecilGoColors.forestPin
      ..style = PaintingStyle.fill;

    final vanBody = Path()
      ..moveTo(w * 0.30, cy - w * 0.10)
      ..lineTo(w * 0.60, cy - w * 0.10)
      ..lineTo(w * 0.69, cy - w * 0.02)
      ..lineTo(w * 0.73, cy + w * 0.02)
      ..lineTo(w * 0.73, cy + w * 0.06)
      ..lineTo(w * 0.30, cy + w * 0.06)
      ..close();
    canvas.drawPath(vanBody, vanPaint);

    // Van windshield cutout
    final windshield = Path()
      ..moveTo(w * 0.58, cy - w * 0.075)
      ..lineTo(w * 0.66, cy - w * 0.015)
      ..lineTo(w * 0.58, cy - w * 0.015)
      ..close();
    canvas.drawPath(
      windshield,
      Paint()..color = CecilGoColors.mintBackgroundTop,
    );

    // Van wheels
    for (final wx in [w * 0.39, w * 0.64]) {
      canvas.drawCircle(
        Offset(wx, cy + w * 0.065),
        w * 0.048,
        Paint()..color = CecilGoColors.mintBackgroundTop,
      );
      canvas.drawCircle(
        Offset(wx, cy + w * 0.065),
        w * 0.036,
        vanPaint,
      );
      canvas.drawCircle(
        Offset(wx, cy + w * 0.065),
        w * 0.015,
        Paint()..color = CecilGoColors.mintBackgroundTop,
      );
    }

    // Vibrant green tea leaf in the lower curve
    final leafPath = Path()
      ..moveTo(w * 0.36, h * 0.69)
      ..quadraticBezierTo(w * 0.34, h * 0.50, w * 0.69, h * 0.49)
      ..quadraticBezierTo(w * 0.67, h * 0.69, w * 0.36, h * 0.69)
      ..close();
    canvas.drawPath(
      leafPath,
      Paint()..color = CecilGoColors.leafGreen,
    );

    // Leaf central vein
    final veinPath = Path()
      ..moveTo(w * 0.35, h * 0.72)
      ..quadraticBezierTo(w * 0.45, h * 0.58, w * 0.63, h * 0.53);
    canvas.drawPath(
      veinPath,
      Paint()
        ..color = CecilGoColors.mintBackgroundTop
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.025
        ..strokeCap = StrokeCap.round,
    );

    // Metallic gold pointed tip at the bottom of the pin
    final goldTip = Path()
      ..moveTo(w * 0.36, h * 0.84)
      ..quadraticBezierTo(cx, h * 0.92, w * 0.64, h * 0.84)
      ..lineTo(cx, h * 0.97)
      ..close();
    canvas.drawPath(
      goldTip,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            CecilGoColors.goldGradientStart,
            CecilGoColors.goldTip,
            CecilGoColors.goldGradientEnd,
          ],
        ).createShader(Rect.fromLTWH(w * 0.36, h * 0.84, w * 0.28, h * 0.13)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
