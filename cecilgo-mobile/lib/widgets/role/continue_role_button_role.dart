import 'package:flutter/material.dart';

/// Dynamic bottom CTA button matching the initial Get Started pill style
/// with animated role text ("Continue as Manager" / "Continue as Admin") and
/// a warm amber/gold right arrow.
class ContinueRoleButton extends StatefulWidget {
  const ContinueRoleButton({
    super.key,
    required this.roleLabel,
    required this.onPressed,
  });

  final String roleLabel;
  final VoidCallback onPressed;

  @override
  State<ContinueRoleButton> createState() => _ContinueRoleButtonState();
}

class _ContinueRoleButtonState extends State<ContinueRoleButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
      reverseDuration: const Duration(milliseconds: 220),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox(height: 56);
  }
}

class _ContinueButtonPainter extends CustomPainter {
  const _ContinueButtonPainter({required this.pressProgress});

  final double pressProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(999));

    final baseColor = Color.lerp(
      const Color(0xFF05331B),
      const Color(0xFF0C4D2B),
      pressProgress,
    )!;
    canvas.drawRRect(rrect, Paint()..color = baseColor);

    final borderPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.0, 0.25, 0.78, 1.0],
        colors: [
          Color(0x99D4942A),
          Colors.transparent,
          Colors.transparent,
          Color(0x66D4942A),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 + (0.3 * pressProgress);

    canvas.drawRRect(rrect.deflate(0.6), borderPaint);
  }

  @override
  bool shouldRepaint(covariant _ContinueButtonPainter oldDelegate) {
    return oldDelegate.pressProgress != pressProgress;
  }
}
