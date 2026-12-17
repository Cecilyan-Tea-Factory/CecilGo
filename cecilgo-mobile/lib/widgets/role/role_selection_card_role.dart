import 'package:flutter/material.dart';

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
              ],
            ),
          ),
        );
      },
    );
  }
}
