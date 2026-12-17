import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Stadium/pill-shaped role selection card with an animated 3/4 left-to-right
/// green selection gradient fill, tinted icon badge, and animated checkmark.
class RoleSelectionCard extends StatelessWidget {
  const RoleSelectionCard({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: selected ? 1.0 : 0.0),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) {
        final borderColor = Color.lerp(
          const Color(0xFFD5DDD8),
          const Color(0xFF0D4A25),
          t,
        )!;
        final borderWidth = 1.1 + (0.5 * t);

        final iconBgColor = Color.lerp(
          const Color(0xFFE9ECEA),
          const Color(0xFF7CD68F),
          t,
        )!;
        final iconRimColor = Color.lerp(
          Colors.transparent,
          const Color(0xFF53BA6A),
          t,
        )!;

        return Container(
          height: 64,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: borderColor, width: borderWidth),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0E3B20).withValues(
                  alpha: 0.06 + (0.04 * t),
                ),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Stack(
              children: [
                // Animated left-to-right 3/4 green gradient fill
                if (t > 0.001)
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: t,
                        heightFactor: 1.0,
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              stops: [0.0, 0.65, 0.78, 1.0],
                              colors: [
                                Color(0xFF6EC07E),
                                Color(0xFF6EC07E),
                                Color(0x996EC07E),
                                Colors.white,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // Interactive tap surface & content
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onTap();
                    },
                    borderRadius: BorderRadius.circular(999),
                    splashColor:
                        const Color(0xFF0D4A25).withValues(alpha: 0.10),
                    highlightColor:
                        const Color(0xFF0D4A25).withValues(alpha: 0.05),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Left circular icon badge
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: iconBgColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: iconRimColor,
                                  width: 1.2,
                                ),
                              ),
                              child: Icon(
                                icon,
                                color: const Color(0xFF1A251F),
                                size: 22,
                              ),
                            ),
                          ),

                          // Centered bold role label
                          Text(
                            label,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF101C15),
                              letterSpacing: -0.2,
                            ),
                          ),

                          // Right solid dark green checkmark badge
                          Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: Opacity(
                                opacity: t,
                                child: Transform.scale(
                                  scale: 0.55 + (0.45 * t),
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF157A3D),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
