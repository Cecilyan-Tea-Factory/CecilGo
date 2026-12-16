import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/cecilgo_colors.dart';

/// Pill-shaped primary CTA button with evergreen fill, subtle right-edge
/// crescent highlight, warm amber bottom border, golden drop shadow, and
/// tactile press/release animation.
class GetStartedButton extends StatefulWidget {
  const GetStartedButton({
    super.key,
    required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  State<GetStartedButton> createState() => _GetStartedButtonState();
}

class _GetStartedButtonState extends State<GetStartedButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _pressProgress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.955).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeOutBack,
      ),
    );
    _pressProgress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails _) {
    _controller.reverse();
  }

  void _handleTapCancel() {
    _controller.reverse();
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final buttonWidth =
        (MediaQuery.sizeOf(context).width * 0.68).clamp(200.0, 270.0);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _pressProgress.value;
        final shadowBlur = 16.0 - (7.0 * t);
        final shadowOffsetY = 4.0 - (2.0 * t);

        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            width: buttonWidth,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: CecilGoColors.buttonShadowGold.withValues(
                    alpha: 0.33 + (0.20 * t),
                  ),
                  blurRadius: shadowBlur,
                  offset: Offset(0, shadowOffsetY),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: CustomPaint(
                painter: _GetStartedButtonPainter(pressProgress: t),
                child: child,
              ),
            ),
          ),
        );
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _handleTap,
          onTapDown: _handleTapDown,
          onTapUp: _handleTapUp,
          onTapCancel: _handleTapCancel,
          borderRadius: BorderRadius.circular(28),
          splashFactory: InkSparkle.splashFactory,
          splashColor: CecilGoColors.buttonBorderGold.withValues(alpha: 0.28),
          highlightColor: CecilGoColors.buttonHighlight.withValues(alpha: 0.35),
          child: Center(
            child: Text(
              'Get Started',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GetStartedButtonPainter extends CustomPainter {
  const _GetStartedButtonPainter({required this.pressProgress});

  final double pressProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(28));

    // Base dark evergreen fill (slightly lifted on press)
    final baseColor = Color.lerp(
      CecilGoColors.buttonEvergreen,
      const Color(0xFF103A20),
      pressProgress,
    )!;
    canvas.drawRRect(
      rrect,
      Paint()..color = baseColor,
    );

    // Subtle curved lighter forest-green crescent along the right inner edge
    canvas.save();
    canvas.clipRRect(rrect);
    final crescentCenter = Offset(size.width * 0.90, size.height * 0.46);
    canvas.drawCircle(
      crescentCenter,
      size.height * 0.62,
      Paint()..color = CecilGoColors.buttonHighlight,
    );
    canvas.drawCircle(
      Offset(size.width * 0.84, size.height * 0.46),
      size.height * 0.62,
      Paint()..color = baseColor,
    );
    canvas.restore();

    // Thin warm amber/gold bottom-edge border (brightens slightly on press)
    final borderPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.35 - (0.15 * pressProgress), 0.72, 1.0],
        colors: [
          Colors.transparent,
          Color.lerp(
            const Color(0x88D4942A),
            const Color(0xCCD4942A),
            pressProgress,
          )!,
          CecilGoColors.buttonBorderGold,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 + (0.4 * pressProgress);

    canvas.drawRRect(rrect.deflate(0.6), borderPaint);
  }

  @override
  bool shouldRepaint(covariant _GetStartedButtonPainter oldDelegate) {
    return oldDelegate.pressProgress != pressProgress;
  }
}
