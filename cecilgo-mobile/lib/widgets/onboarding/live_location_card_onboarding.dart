import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../cecilgo_logo_mark_welcomescreen.dart';

/// Feature Screen 01 hero card: Live Location Tracking.
class LiveLocationCard extends StatefulWidget {
  const LiveLocationCard({super.key});

  @override
  State<LiveLocationCard> createState() => _LiveLocationCardState();
}

class _LiveLocationCardState extends State<LiveLocationCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140E3B20),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;
            final pinSize = (w * 0.17).clamp(44.0, 62.0);
            final pinCenterX = w * 0.75;
            final pinTipY = h * 0.30;

            return Stack(
              children: [
                // Grid, route curve, pulsing glow, and delivery van
                Positioned.fill(
                  child: RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: _LiveLocationPainter(
                            pulseProgress: _pulseController.value,
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // "4G LIVE" pill badge above the van
                Positioned(
                  left: w * 0.31,
                  top: h * 0.30,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8FF59E),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1F188038),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.sensors_rounded,
                          size: 13,
                          color: Color(0xFF0A4722),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '4G LIVE',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0A4722),
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // CecilGo pin at the top-right destination
                Positioned(
                  left: pinCenterX - (pinSize * 0.5),
                  top: pinTipY - (pinSize * 1.24),
                  child: CecilGoLogoMark(width: pinSize),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LiveLocationPainter extends CustomPainter {
  const _LiveLocationPainter({required this.pulseProgress});

  final double pulseProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Subtle dashed crosshair grid
    final gridPaint = Paint()
      ..color = const Color(0xFFD5E1D9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    _drawDashedLine(
      canvas,
      Offset(w * 0.5, 0),
      Offset(w * 0.5, h),
      gridPaint,
      dash: 4,
      gap: 4,
    );
    _drawDashedLine(
      canvas,
      Offset(0, h * 0.5),
      Offset(w, h * 0.5),
      gridPaint,
      dash: 4,
      gap: 4,
    );

    // 2. Pulsing concentric green rings at top-right pin tip
    final pulseCenter = Offset(w * 0.75, h * 0.29);
    final baseRadius = w * 0.095;
    final animatedOffset = pulseProgress * (w * 0.035);

    canvas.drawCircle(
      pulseCenter,
      baseRadius * 2.0 + animatedOffset * 0.6,
      Paint()
        ..color = const Color(0xFF8BE89C).withValues(
          alpha: (0.28 - pulseProgress * 0.12).clamp(0.08, 0.30),
        ),
    );
    canvas.drawCircle(
      pulseCenter,
      baseRadius * 1.35 + animatedOffset * 0.35,
      Paint()..color = const Color(0xFF8BE89C).withValues(alpha: 0.34),
    );
    canvas.drawCircle(
      pulseCenter,
      baseRadius * 0.75,
      Paint()..color = const Color(0xFF69DA7E).withValues(alpha: 0.32),
    );

    // 3. Curved green route line (soft base + dark green dashes)
    final routePath = Path()
      ..moveTo(w * 0.16, h * 0.78)
      ..cubicTo(
        w * 0.28,
        h * 0.74,
        w * 0.36,
        h * 0.62,
        w * 0.50,
        h * 0.55,
      )
      ..cubicTo(
        w * 0.62,
        h * 0.48,
        w * 0.69,
        h * 0.38,
        w * 0.75,
        h * 0.29,
      );

    canvas.drawPath(
      routePath,
      Paint()
        ..color = const Color(0xFFB5E9BE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    _drawDashedPath(
      canvas,
      routePath,
      Paint()
        ..color = const Color(0xFF1F6A38)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
      dashWidth: 8,
      dashSpace: 7,
    );

    // 4. Origin ring dot (bottom-left)
    final origin = Offset(w * 0.16, h * 0.78);
    canvas.drawCircle(origin, 7.5, Paint()..color = const Color(0xFF0A4823));
    canvas.drawCircle(origin, 4.2, Paint()..color = Colors.white);
    canvas.drawCircle(origin, 2.2, Paint()..color = const Color(0xFF0A4823));

    // 5. Center delivery van with green leaf emblem
    _drawDeliveryVan(canvas, Offset(w * 0.50, h * 0.55), w * 0.31);
  }

  void _drawDeliveryVan(Canvas canvas, Offset center, double vanWidth) {
    final vw = vanWidth;
    final vh = vw * 0.48;
    final left = center.dx - vw * 0.5;
    final top = center.dy - vh * 0.55;

    // Ground shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx + vw * 0.02, top + vh + vh * 0.14),
        width: vw * 1.06,
        height: vh * 0.16,
      ),
      Paint()..color = const Color(0x160A361C),
    );

    // Van silhouette
    final vanPath = Path()
      ..moveTo(left + vw * 0.04, top)
      ..lineTo(left + vw * 0.68, top)
      ..quadraticBezierTo(
        left + vw * 0.76,
        top,
        left + vw * 0.82,
        top + vh * 0.24,
      )
      ..lineTo(left + vw * 0.90, top + vh * 0.42)
      ..quadraticBezierTo(
        left + vw,
        top + vh * 0.48,
        left + vw,
        top + vh * 0.74,
      )
      ..lineTo(left + vw, top + vh * 0.90)
      ..quadraticBezierTo(
        left + vw,
        top + vh,
        left + vw * 0.92,
        top + vh,
      )
      ..lineTo(left + vw * 0.04, top + vh)
      ..quadraticBezierTo(left, top + vh, left, top + vh * 0.90)
      ..lineTo(left, top + vh * 0.10)
      ..quadraticBezierTo(left, top, left + vw * 0.04, top)
      ..close();

    canvas.drawPath(vanPath, Paint()..color = const Color(0xFF0B4623));

    // Side & cab windows
    final windowPaint = Paint()..color = const Color(0xFFD5E9DA);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          left + vw * 0.54,
          top + vh * 0.16,
          vw * 0.12,
          vh * 0.30,
        ),
        const Radius.circular(3),
      ),
      windowPaint,
    );

    final windshield = Path()
      ..moveTo(left + vw * 0.69, top + vh * 0.16)
      ..lineTo(left + vw * 0.76, top + vh * 0.16)
      ..lineTo(left + vw * 0.85, top + vh * 0.46)
      ..lineTo(left + vw * 0.69, top + vh * 0.46)
      ..close();
    canvas.drawPath(windshield, windowPaint);

    // Leaf emblem on cargo side
    final leafPath = Path()
      ..moveTo(left + vw * 0.20, top + vh * 0.38)
      ..quadraticBezierTo(
        left + vw * 0.34,
        top + vh * 0.22,
        left + vw * 0.44,
        top + vh * 0.50,
      )
      ..quadraticBezierTo(
        left + vw * 0.30,
        top + vh * 0.62,
        left + vw * 0.20,
        top + vh * 0.38,
      )
      ..close();
    canvas.drawPath(leafPath, Paint()..color = const Color(0xFF60C866));

    // Leaf stem/vein
    canvas.drawLine(
      Offset(left + vw * 0.22, top + vh * 0.40),
      Offset(left + vw * 0.39, top + vh * 0.48),
      Paint()
        ..color = const Color(0xFF0B4623)
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round,
    );

    // Tail light & headlight accents
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top + vh * 0.62, vw * 0.03, vh * 0.16),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFD93829),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left + vw * 0.94, top + vh * 0.66, vw * 0.05, vh * 0.12),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFF5A623),
    );

    // Wheels
    final wheelRadius = vh * 0.20;
    for (final wx in [left + vw * 0.24, left + vw * 0.78]) {
      final wy = top + vh * 0.96;
      canvas.drawCircle(Offset(wx, wy), wheelRadius + 2, Paint()..color = Colors.white);
      canvas.drawCircle(
        Offset(wx, wy),
        wheelRadius,
        Paint()..color = const Color(0xFF101C15),
      );
      canvas.drawCircle(
        Offset(wx, wy),
        wheelRadius * 0.42,
        Paint()..color = Colors.white,
      );
    }
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);
    _drawDashedPath(canvas, path, paint, dashWidth: dash, dashSpace: gap);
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
  bool shouldRepaint(covariant _LiveLocationPainter oldDelegate) {
    return oldDelegate.pulseProgress != pulseProgress;
  }
}
