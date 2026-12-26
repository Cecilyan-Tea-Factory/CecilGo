import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/cecilgo_colors.dart';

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
                    alpha: 0.25 + (0.18 * t),
                  ),
                  blurRadius: 16 - (6 * t),
                  offset: Offset(0, 5 - (2 * t)),
                ),
                BoxShadow(
                  color: const Color(0xFF05331B).withValues(alpha: 0.22),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: CustomPaint(
                painter: _ContinueButtonPainter(pressProgress: t),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onHighlightChanged: (highlighted) {
                      if (highlighted) {
                        _controller.forward();
                      } else {
                        _controller.reverse();
                      }
                    },
                    onTap: () {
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
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, anim) {
                                  return FadeTransition(
                                    opacity: anim,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, 0.18),
                                        end: Offset.zero,
                                      ).animate(anim),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Text(
                                  'Continue as ${widget.roleLabel}',
                                  key: ValueKey<String>(widget.roleLabel),
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ),
                              SizedBox(width: 8 + (4 * t)),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                color: Color(0xFFE89A1E),
                                size: 20,
                              ),
                            ],
                          ),
                        ),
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

    // Subtle warm amber/gold top & bottom edge accent glow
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
