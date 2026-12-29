import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Floating capsule bottom navigation bar for CecilGo matching the 6-tab
/// expanding green pill design:
/// Home | Map | Vehicle | Drivers | Reports | Profile
class CecilGoFloatingBottomBar extends StatelessWidget {
  const CecilGoFloatingBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    this.unreadAlertsCount = 0,
  });

  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final int unreadAlertsCount;

  static const Color _activeFill = Color(0xFFE9F5EC);
  static const Color _activeBorder = Color(0xFF3A8D49);
  static const Color _activeForeground = Color(0xFF0F4C24);
  static const Color _inactiveIcon = Color(0xFFA4ACB5);

  @override
  Widget build(BuildContext context) {
    final items = <_BottomBarTabSpec>[
      const _BottomBarTabSpec(
        label: 'Home',
        tooltip: 'Home',
        icon: Icons.home_rounded,
      ),
      const _BottomBarTabSpec(
        label: 'Map',
        tooltip: 'Live Map',
        icon: Icons.location_on_outlined,
      ),
      const _BottomBarTabSpec(
        label: 'Vehicle',
        tooltip: 'Vehicle',
        icon: Icons.local_shipping_outlined,
      ),
      const _BottomBarTabSpec(
        label: 'Drivers',
        tooltip: 'Drivers',
        icon: Icons.groups_rounded,
      ),
      _BottomBarTabSpec(
        label: 'Reports',
        tooltip: 'Reports',
        customIconBuilder: (color, size) =>
            _AscendingBarsIcon(color: color, size: size),
        showDot: unreadAlertsCount > 0,
      ),
      const _BottomBarTabSpec(
        label: 'Profile',
        tooltip: 'Profile',
        icon: Icons.person_outline_rounded,
      ),
    ];

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
            child: Container(
              height: 62,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: const Color(0xFFEDF2EE),
                  width: 1,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x180E3B20),
                    blurRadius: 24,
                    spreadRadius: 0,
                    offset: Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  final isSelected = index == selectedIndex;

                  return Flexible(
                    flex: isSelected ? 3 : 1,
                    child: Align(
                      alignment: Alignment.center,
                      child: Tooltip(
                        message: item.tooltip,
                        child: Semantics(
                          button: true,
                          selected: isSelected,
                          label: item.tooltip,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                onItemSelected(index);
                              },
                              borderRadius: BorderRadius.circular(999),
                              splashColor: _activeBorder.withValues(alpha: 0.14),
                              highlightColor:
                                  _activeBorder.withValues(alpha: 0.08),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                padding: EdgeInsets.symmetric(
                                  horizontal: isSelected ? 13 : 8,
                                  vertical: isSelected ? 8 : 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? _activeFill
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: isSelected
                                        ? _activeBorder
                                        : Colors.transparent,
                                    width: 1.25,
                                  ),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          _buildIcon(
                                            item,
                                            color: isSelected
                                                ? _activeForeground
                                                : _inactiveIcon,
                                            size: isSelected ? 20 : 23,
                                          ),
                                          if (item.showDot && !isSelected)
                                            Positioned(
                                              right: -3,
                                              top: -2,
                                              child: Container(
                                                width: 7,
                                                height: 7,
                                                decoration: const BoxDecoration(
                                                  color: Color(0xFFD92626),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      if (isSelected) ...[
                                        const SizedBox(width: 6),
                                        Text(
                                          item.label,
                                          maxLines: 1,
                                          softWrap: false,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: _activeForeground,
                                            letterSpacing: -0.2,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(
    _BottomBarTabSpec item, {
    required Color color,
    required double size,
  }) {
    if (item.customIconBuilder != null) {
      return item.customIconBuilder!(color, size);
    }
    return Icon(item.icon, color: color, size: size);
  }
}

class _BottomBarTabSpec {
  const _BottomBarTabSpec({
    required this.label,
    required this.tooltip,
    this.icon,
    this.customIconBuilder,
    this.showDot = false,
  });

  final String label;
  final String tooltip;
  final IconData? icon;
  final Widget Function(Color color, double size)? customIconBuilder;
  final bool showDot;
}

/// Crisp 3-bar ascending rounded analytics/signal icon matching the attached
/// bottom bar design (small left dot, medium center bar, tall right bar).
class _AscendingBarsIcon extends StatelessWidget {
  const _AscendingBarsIcon({
    required this.color,
    required this.size,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AscendingBarsPainter(color: color),
      ),
    );
  }
}

class _AscendingBarsPainter extends CustomPainter {
  const _AscendingBarsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final barWidth = size.width * 0.21;
    final radius = Radius.circular(barWidth / 2);
    final bottom = size.height * 0.86;
    final gap = size.width * 0.11;
    final totalW = (barWidth * 3) + (gap * 2);
    final startX = (size.width - totalW) / 2;

    // Bar 1 (short rounded dot on left)
    final h1 = barWidth;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(startX, bottom - h1, barWidth, h1),
        radius,
      ),
      paint,
    );

    // Bar 2 (medium bar in center)
    final h2 = size.height * 0.44;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(startX + barWidth + gap, bottom - h2, barWidth, h2),
        radius,
      ),
      paint,
    );

    // Bar 3 (tall bar on right)
    final h3 = size.height * 0.70;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          startX + (barWidth + gap) * 2,
          bottom - h3,
          barWidth,
          h3,
        ),
        radius,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _AscendingBarsPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
