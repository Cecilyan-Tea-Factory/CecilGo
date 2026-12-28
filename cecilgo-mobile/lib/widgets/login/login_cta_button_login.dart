import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/cecilgo_colors.dart';

/// Main CTA button for LoginScreen matching the Get Started pill style.
class LoginShiftButton extends StatefulWidget {
  const LoginShiftButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  final VoidCallback onPressed;
  final bool isLoading;

  @override
  State<LoginShiftButton> createState() => _LoginShiftButtonState();
}

class _LoginShiftButtonState extends State<LoginShiftButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _pressProgress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.955).animate(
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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _pressProgress.value;
        return Transform.scale(
          scale: _scale.value,
          child: Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: CecilGoColors.buttonShadowGold.withValues(
                    alpha: 0.22 + (0.16 * t),
                  ),
                  blurRadius: 14 - (6 * t),
                  offset: Offset(0, 4 - (2 * t)),
                ),
                BoxShadow(
                  color: const Color(0xFF05331B).withValues(alpha: 0.22),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: CustomPaint(
                painter: _LoginShiftButtonPainter(pressProgress: t),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onHighlightChanged: widget.isLoading
                        ? null
                        : (highlighted) {
                            if (highlighted) {
                              _controller.forward();
                            } else {
                              _controller.reverse();
                            }
                          },
                    onTap: widget.isLoading
                        ? null
                        : () {
                            HapticFeedback.lightImpact();
                            widget.onPressed();
                          },
                    borderRadius: BorderRadius.circular(999),
                    splashFactory: InkRipple.splashFactory,
                    splashColor:
                        CecilGoColors.buttonBorderGold.withValues(alpha: 0.28),
                    highlightColor:
                        CecilGoColors.buttonHighlight.withValues(alpha: 0.35),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: widget.isLoading
                            ? [
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Logging In...',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ]
                            : [
                                Text(
                                  'Log In to Shift',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                SizedBox(width: 8 + (4 * t)),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                              ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LoginShiftButtonPainter extends CustomPainter {
  const _LoginShiftButtonPainter({required this.pressProgress});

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

    // Subtle warm amber/gold top accent glow
    final borderPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.0, 0.25, 0.80, 1.0],
        colors: [
          Color(0x99D4942A),
          Colors.transparent,
          Colors.transparent,
          Color(0x55D4942A),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 + (0.3 * pressProgress);

    canvas.drawRRect(rrect.deflate(0.6), borderPaint);
  }

  @override
  bool shouldRepaint(covariant _LoginShiftButtonPainter oldDelegate) {
    return oldDelegate.pressProgress != pressProgress;
  }
}
