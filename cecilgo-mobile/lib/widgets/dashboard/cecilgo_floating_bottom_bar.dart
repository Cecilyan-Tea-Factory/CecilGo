import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/cecilgo_colors.dart';

/// Shared navigation tabs for both Manager and Admin sections of CecilGo.
enum CecilGoNavTab {
  home(label: 'Home', tooltip: 'Home'),
  map(label: 'Location', tooltip: 'Location'),
  vehicle(label: 'Vehicle', tooltip: 'Vehicle'),
  drivers(label: 'Drivers', tooltip: 'Drivers'),
  reports(label: 'Reports', tooltip: 'Reports'),
  profile(label: 'Profile', tooltip: 'Profile');

  const CecilGoNavTab({
    required this.label,
    required this.tooltip,
  });

  final String label;
  final String tooltip;
}

/// Reusable page scaffold that keeps the liquid-morphing
/// [CecilGoFloatingBottomBar] visible across all Manager (6 tabs) and Admin
/// (5 tabs) section screens with consistent mint background framing and safe
/// areas.
class CecilGoSectionScaffold extends StatelessWidget {
  const CecilGoSectionScaffold({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.body,
    this.unreadAlertsCount = 0,
    this.isAdmin = false,
  });

  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final Widget body;
  final int unreadAlertsCount;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CecilGoColors.mintBackgroundTop,
      extendBody: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              CecilGoColors.mintBackgroundTop,
              CecilGoColors.mintBackgroundBottom,
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: body,
            ),
          ),
        ),
      ),
      bottomNavigationBar: CecilGoFloatingBottomBar(
        selectedIndex: selectedIndex,
        onItemSelected: onItemSelected,
        unreadAlertsCount: unreadAlertsCount,
        isAdmin: isAdmin,
      ),
    );
  }
}

/// Floating capsule bottom navigation bar for CecilGo featuring a fluid
/// liquid-droplet morphing pill transition.
///
/// - **Manager section (`isAdmin: false`) — 6 tabs**:
///   Home | Location | Vehicle | Drivers | Reports | Profile
/// - **Admin section (`isAdmin: true`) — 5 tabs**:
///   Home | Location | Management | Reports | Profile
class CecilGoFloatingBottomBar extends StatefulWidget {
  const CecilGoFloatingBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    this.unreadAlertsCount = 0,
    this.isAdmin = false,
  });

  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final int unreadAlertsCount;
  final bool isAdmin;

  @override
  State<CecilGoFloatingBottomBar> createState() =>
      _CecilGoFloatingBottomBarState();
}

class _CecilGoFloatingBottomBarState extends State<CecilGoFloatingBottomBar>
    with SingleTickerProviderStateMixin {
  static const Color _activeFill = Color(0xFFE9F5EC);
  static const Color _activeBorder = Color(0xFF3A8D49);
  static const Color _activeForeground = Color(0xFF0F4C24);
  static const Color _inactiveIcon = Color(0xFFA4ACB5);

  static const double _barHeight = 62.0;
  static const double _pillHeight = 40.0;
  static const double _horizontalPadding = 10.0;
  static const double _activeFlex = 2.65;
  static const double _inactiveFlex = 1.0;

  late final AnimationController _controller;
  late int _fromIndex;
  late int _toIndex;

  @override
  void initState() {
    super.initState();
    _fromIndex = widget.selectedIndex;
    _toIndex = widget.selectedIndex;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 440),
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant CecilGoFloatingBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      _fromIndex = oldWidget.selectedIndex;
      _toIndex = widget.selectedIndex;
      // Scale duration slightly by distance for natural liquid travel speed.
      final distance = (_toIndex - _fromIndex).abs();
      _controller.duration = Duration(
        milliseconds: (390 + (distance * 32)).clamp(410, 540),
      );
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Computes deterministic horizontal slot rects `(left, width)` for all
  /// [count] tabs when [activeIdx] is expanded.
  List<({double left, double width})> _computeSlotRects(
    double totalWidth,
    int count,
    int activeIdx,
  ) {
    final totalFlex = _activeFlex + (_inactiveFlex * (count - 1));
    final unitWidth = totalWidth / totalFlex;
    final rects = <({double left, double width})>[];
    var cursor = 0.0;
    for (var i = 0; i < count; i++) {
      final w = unitWidth * (i == activeIdx ? _activeFlex : _inactiveFlex);
      rects.add((left: cursor, width: w));
      cursor += w;
    }
    return rects;
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.isAdmin
        ? <_BottomBarTabSpec>[
            const _BottomBarTabSpec(
              label: 'Home',
              tooltip: 'Home',
              icon: Icons.home_rounded,
            ),
            const _BottomBarTabSpec(
              label: 'Location',
              tooltip: 'Location',
              icon: Icons.location_on_outlined,
            ),
            const _BottomBarTabSpec(
              label: 'Management',
              tooltip: 'Management',
              icon: Icons.business_center_outlined,
            ),
            _BottomBarTabSpec(
              label: 'Reports',
              tooltip: 'Reports',
              customIconBuilder: (color, size) =>
                  _AscendingBarsIcon(color: color, size: size),
              showDot: widget.unreadAlertsCount > 0,
            ),
            const _BottomBarTabSpec(
              label: 'Profile',
              tooltip: 'Profile',
              icon: Icons.person_outline_rounded,
            ),
          ]
        : <_BottomBarTabSpec>[
            const _BottomBarTabSpec(
              label: 'Home',
              tooltip: 'Home',
              icon: Icons.home_rounded,
            ),
            const _BottomBarTabSpec(
              label: 'Location',
              tooltip: 'Location',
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
              showDot: widget.unreadAlertsCount > 0,
            ),
            const _BottomBarTabSpec(
              label: 'Profile',
              tooltip: 'Profile',
              icon: Icons.person_outline_rounded,
            ),
          ];

    final maxIndex = items.length - 1;
    final safeFrom = _fromIndex.clamp(0, maxIndex);
    final safeTo = _toIndex.clamp(0, maxIndex);

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
            child: Container(
              height: _barHeight,
              padding: const EdgeInsets.symmetric(
                horizontal: _horizontalPadding,
              ),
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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final trackWidth = constraints.maxWidth;
                  final trackHeight = constraints.maxHeight;
                  final fromSlots = _computeSlotRects(
                    trackWidth,
                    items.length,
                    safeFrom,
                  );
                  final toSlots = _computeSlotRects(
                    trackWidth,
                    items.length,
                    safeTo,
                  );

                  return AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final t = _controller.value;
                      final slotT = Curves.easeInOutCubic.transform(t);
                      final movingRight = safeTo >= safeFrom;
                      final travelSpan = (safeTo - safeFrom).abs();

                      // Asymmetric lead & trail curves create genuine liquid
                      // stretching: leading edge rushes ahead with a soft
                      // elastic settle while trailing edge catches up fluidly.
                      final leadCurve = travelSpan == 0
                          ? 1.0
                          : const Cubic(0.22, 1.08, 0.36, 1.0).transform(
                              (t / 0.86).clamp(0.0, 1.0),
                            );
                      final trailCurve = travelSpan == 0
                          ? 1.0
                          : Curves.easeInOutCubic.transform(
                              ((t - 0.14) / 0.86).clamp(0.0, 1.0),
                            );

                      final startSlot = fromSlots[safeFrom];
                      final endSlot = toSlots[safeTo];
                      final startLeft = startSlot.left + 2;
                      final startRight = startSlot.left + startSlot.width - 2;
                      final endLeft = endSlot.left + 2;
                      final endRight = endSlot.left + endSlot.width - 2;

                      final double pillLeft;
                      final double pillRight;
                      if (movingRight) {
                        pillLeft = lerpDouble(startLeft, endLeft, trailCurve)!;
                        pillRight = lerpDouble(startRight, endRight, leadCurve)!;
                      } else {
                        pillLeft = lerpDouble(startLeft, endLeft, leadCurve)!;
                        pillRight = lerpDouble(startRight, endRight, trailCurve)!;
                      }

                      // Clamp within track bounds in case of gentle overshoot.
                      final clampedLeft = pillLeft.clamp(0.0, trackWidth - 36);
                      final clampedRight =
                          pillRight.clamp(clampedLeft + 36, trackWidth);

                      // Liquid volume conservation: while stretching mid-flight,
                      // the droplet subtly thins at its waist and rebounds into
                      // a plump capsule on arrival.
                      final stretchFactor = travelSpan == 0
                          ? 0.0
                          : math.sin(t * math.pi) *
                              (0.55 + (travelSpan.clamp(1, 4) * 0.14));

                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Liquid morphing pill layer
                          Positioned.fill(
                            child: IgnorePointer(
                              child: RepaintBoundary(
                                child: CustomPaint(
                                  painter: _LiquidPillPainter(
                                    left: clampedLeft,
                                    right: clampedRight,
                                    pillHeight: _pillHeight,
                                    stretchFactor: stretchFactor,
                                    glossProgress: t,
                                    fillColor: _activeFill,
                                    borderColor: _activeBorder,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Fluidly positioned interactive tab slots
                          for (var i = 0; i < items.length; i++)
                            _buildAnimatedSlot(
                              index: i,
                              item: items[i],
                              left: lerpDouble(
                                fromSlots[i].left,
                                toSlots[i].left,
                                slotT,
                              )!,
                              width: lerpDouble(
                                fromSlots[i].width,
                                toSlots[i].width,
                                slotT,
                              )!,
                              height: trackHeight,
                              t: t,
                            ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedSlot({
    required int index,
    required _BottomBarTabSpec item,
    required double left,
    required double width,
    required double height,
    required double t,
  }) {
    final isTarget = index == _toIndex;
    final wasSource = index == _fromIndex && _fromIndex != _toIndex;

    final double activeProgress;
    if (isTarget) {
      activeProgress = _fromIndex == _toIndex
          ? 1.0
          : Curves.easeOutCubic.transform(
              ((t - 0.18) / 0.82).clamp(0.0, 1.0),
            );
    } else if (wasSource) {
      activeProgress = 1.0 -
          Curves.easeInCubic.transform(
            (t / 0.45).clamp(0.0, 1.0),
          );
    } else {
      activeProgress = 0.0;
    }

    final iconColor = Color.lerp(_inactiveIcon, _activeForeground, activeProgress)!;
    final iconSize = lerpDouble(23.0, 20.0, activeProgress)!;

    // Gentle buoyant pop as the liquid droplet arrives at the selected icon.
    final arrivalBounce = isTarget && _fromIndex != _toIndex
        ? 1.0 + (math.sin(((t - 0.35).clamp(0.0, 0.65) / 0.65) * math.pi) * 0.10)
        : 1.0;

    final labelOpacity = isTarget
        ? Curves.easeOut.transform(((t - 0.32) / 0.58).clamp(0.0, 1.0))
        : 0.0;

    return Positioned(
      left: left,
      top: 0,
      width: width,
      height: height,
      child: Tooltip(
        message: item.tooltip,
        child: Semantics(
          button: true,
          selected: isTarget,
          label: item.tooltip,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                widget.onItemSelected(index);
              },
              borderRadius: BorderRadius.circular(999),
              splashColor: _activeBorder.withValues(alpha: 0.12),
              highlightColor: _activeBorder.withValues(alpha: 0.06),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform.scale(
                          scale: arrivalBounce,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              _buildIcon(
                                item,
                                color: iconColor,
                                size: iconSize,
                              ),
                              if (item.showDot && !isTarget)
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
                        ),
                        if (isTarget) ...[
                          SizedBox(width: 6 * activeProgress),
                          Opacity(
                            opacity: _fromIndex == _toIndex ? 1.0 : labelOpacity,
                            child: Transform.translate(
                              offset: Offset(
                                (_fromIndex == _toIndex)
                                    ? 0
                                    : (1.0 - labelOpacity) *
                                        (_toIndex > _fromIndex ? -5.0 : 5.0),
                                0,
                              ),
                              child: Text(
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

/// Paints a smooth liquid-droplet capsule that subtly pinches inward along its
/// top and bottom center waist while gliding between tabs, then settles into a
/// crisp rounded pill with a soft inner sheen.
class _LiquidPillPainter extends CustomPainter {
  const _LiquidPillPainter({
    required this.left,
    required this.right,
    required this.pillHeight,
    required this.stretchFactor,
    required this.glossProgress,
    required this.fillColor,
    required this.borderColor,
  });

  final double left;
  final double right;
  final double pillHeight;
  final double stretchFactor;
  final double glossProgress;
  final Color fillColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final width = (right - left).clamp(pillHeight, size.width);
    final centerY = size.height / 2;

    // Slight vertical squash while stretched horizontally (liquid volume feel).
    final dynamicHeight = pillHeight - (stretchFactor * 3.0);
    final radius = dynamicHeight / 2;
    final top = centerY - radius;
    final bottom = centerY + radius;
    final midX = left + (width / 2);

    // Concave droplet waist pinch during mid-flight travel.
    final waistPinch = (stretchFactor * 4.2).clamp(0.0, radius * 0.34);

    final Path pillPath;
    if (waistPinch <= 0.15) {
      pillPath = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(left, top, left + width, bottom),
            Radius.circular(radius),
          ),
        );
    } else {
      final capLeftX = left + radius;
      final capRightX = left + width - radius;
      pillPath = Path()
        // Start at top-left end of straight segment
        ..moveTo(capLeftX, top)
        // Top edge curves smoothly inward like liquid surface tension
        ..quadraticBezierTo(midX, top + waistPinch, capRightX, top)
        // Right semicircle cap
        ..arcTo(
          Rect.fromCircle(center: Offset(capRightX, centerY), radius: radius),
          -math.pi / 2,
          math.pi,
          false,
        )
        // Bottom edge curves smoothly inward
        ..quadraticBezierTo(midX, bottom - waistPinch, capLeftX, bottom)
        // Left semicircle cap
        ..arcTo(
          Rect.fromCircle(center: Offset(capLeftX, centerY), radius: radius),
          math.pi / 2,
          math.pi,
          false,
        )
        ..close();
    }

    // Subtle soft glow under the liquid droplet while moving.
    if (stretchFactor > 0.02) {
      canvas.drawPath(
        pillPath,
        Paint()
          ..color = borderColor.withValues(alpha: 0.10 * stretchFactor)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }

    // Main mint liquid fill
    canvas.drawPath(
      pillPath,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill,
    );

    // Specular liquid sheen sweeping softly across the capsule top
    final sheenX = lerpDouble(left, left + width, glossProgress)!;
    final sheenPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment(
          ((sheenX - left) / width) * 2 - 1,
          -0.65,
        ),
        radius: 1.15,
        colors: [
          Colors.white.withValues(alpha: 0.52),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTRB(left, top, left + width, bottom));
    canvas.drawPath(pillPath, sheenPaint);

    // Crisp forest-green outer border
    canvas.drawPath(
      pillPath,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _LiquidPillPainter oldDelegate) {
    return oldDelegate.left != left ||
        oldDelegate.right != right ||
        oldDelegate.stretchFactor != stretchFactor ||
        oldDelegate.glossProgress != glossProgress ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor;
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

    final h1 = barWidth;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(startX, bottom - h1, barWidth, h1),
        radius,
      ),
      paint,
    );

    final h2 = size.height * 0.44;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(startX + barWidth + gap, bottom - h2, barWidth, h2),
        radius,
      ),
      paint,
    );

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
