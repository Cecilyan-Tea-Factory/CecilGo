import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/cecilgo_colors.dart';

/// Renders the "CecilGo" brand wordmark with deep forest green "Cecil"
/// and metallic gold gradient "Go" connected by a road-loop swoop.
class CecilGoWordmark extends StatelessWidget {
  const CecilGoWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    final baseStyle = GoogleFonts.plusJakartaSans(
      fontSize: 38,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      height: 1.0,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Cecil',
          style: baseStyle.copyWith(color: CecilGoColors.wordmarkGreen),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  CecilGoColors.goldGradientStart,
                  CecilGoColors.goldGradientEnd,
                ],
              ).createShader(bounds),
              child: Text(
                'Go',
                style: baseStyle.copyWith(color: Colors.white),
              ),
            ),
            Positioned(
              left: 16,
              right: 8,
              bottom: -1,
              height: 10,
              child: CustomPaint(
                painter: _GoRoadLoopPainter(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GoRoadLoopPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          CecilGoColors.goldGradientStart,
          CecilGoColors.goldGradientEnd,
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height * 0.65)
      ..cubicTo(
        size.width * 0.35,
        size.height * 0.95,
        size.width * 0.65,
        size.height * 0.15,
        size.width,
        size.height * 0.40,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
