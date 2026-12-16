import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Top-left CecilGo wordmark used across the onboarding feature screens
/// ("Cecil" in #0F3D22, "Go" in #E89A1E).
class OnboardingWordmark extends StatelessWidget {
  const OnboardingWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    final style = GoogleFonts.plusJakartaSans(
      fontSize: 22,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.4,
      height: 1.0,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Cecil',
          style: style.copyWith(color: const Color(0xFF0F3D22)),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Text(
              'Go',
              style: style.copyWith(color: const Color(0xFFE89A1E)),
            ),
            Positioned(
              left: 9,
              right: 4,
              bottom: -1,
              height: 6,
              child: CustomPaint(
                painter: _MiniSwoopPainter(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MiniSwoopPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE89A1E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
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
