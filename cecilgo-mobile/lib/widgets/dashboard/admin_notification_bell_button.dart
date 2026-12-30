import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared dark-green notification bell icon placed at the top-right of every
/// Admin section screen. Tapping drops down the Fleet Notifications panel
/// from the top of the screen.
class AdminNotificationBellButton extends StatefulWidget {
  const AdminNotificationBellButton({super.key});

  @override
  State<AdminNotificationBellButton> createState() =>
      _AdminNotificationBellButtonState();
}

class _AdminNotificationBellButtonState
    extends State<AdminNotificationBellButton> {
  bool _hasUnread = true;

  static const List<_AdminAlertItem> _alerts = [
    _AdminAlertItem(
      title: 'VC-105 Extended Idling',
      subtitle: 'Tea Factory Access • Idling for 14 mins',
      timeAgo: '4m ago',
      icon: Icons.hourglass_bottom_rounded,
      accent: Color(0xFFD98218),
    ),
    _AdminAlertItem(
      title: 'VC-401 Arriving at Weighbridge',
      subtitle: 'Kalawana Rd • 38 km/h • 78% Fuel',
      timeAgo: '12m ago',
      icon: Icons.local_shipping_outlined,
      accent: Color(0xFF0A4A25),
    ),
    _AdminAlertItem(
      title: 'New User Pending Approval',
      subtitle: 'Saman Perera requested Estate Manager access',
      timeAgo: '28m ago',
      icon: Icons.person_add_alt_1_rounded,
      accent: Color(0xFF1E78D6),
    ),
    _AdminAlertItem(
      title: 'Fuel Fill Logged • WP-2081',
      subtitle: '42.0 L recorded at Factory Fuel Bay',
      timeAgo: '1h ago',
      icon: Icons.local_gas_station_rounded,
      accent: Color(0xFF147439),
    ),
  ];

  void _openNotificationsTopSheet() {
    HapticFeedback.selectionClick();
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Notifications',
      barrierColor: const Color(0x4D07180E),
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (dialogContext, _, _) {
        final topSafe = MediaQuery.paddingOf(dialogContext).top;
        return Align(
          alignment: Alignment.topCenter,
          child: Material(
            color: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(20, topSafe + 14, 20, 18),
                decoration: const BoxDecoration(
                  color: Color(0xFFEEF6F0),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x33052010),
                      blurRadius: 24,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.notifications_rounded,
                          size: 20,
                          color: Color(0xFF0A4A25),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Notifications',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0A4A25),
                          ),
                        ),
                        const Spacer(),
                        if (_hasUnread)
                          TextButton(
                            onPressed: () {
                              setState(() => _hasUnread = false);
                              Navigator.of(dialogContext).pop();
                            },
                            child: Text(
                              'Mark all read',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0A4A25),
                              ),
                            ),
                          ),
                        IconButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: Color(0xFF3E5346),
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (final alert in _alerts) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFDCEADF)),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 19,
                              backgroundColor:
                                  alert.accent.withValues(alpha: 0.12),
                              child: Icon(
                                alert.icon,
                                size: 18,
                                color: alert.accent,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    alert.title,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF13261B),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    alert.subtitle,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      color: const Color(0xFF5D6A62),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              alert.timeAgo,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF7B8C82),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFB5C4BA),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: curved,
                  builder: (_, _) {
                    final sigma = 4.0 * curved.value;
                    if (sigma < 0.08) return const SizedBox.expand();
                    return BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                      child: const SizedBox.expand(),
                    );
                  },
                ),
              ),
            ),
            SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, -1),
                end: Offset.zero,
              ).animate(curved),
              child: FadeTransition(
                opacity: curved,
                child: child,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Notifications',
      child: InkResponse(
        onTap: _openNotificationsTopSheet,
        radius: 22,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.notifications_rounded,
                size: 25,
                color: Color(0xFF0A4A25),
              ),
              if (_hasUnread)
                Positioned(
                  right: 1,
                  top: 1,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5C400),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFEEF6F0),
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminAlertItem {
  const _AdminAlertItem({
    required this.title,
    required this.subtitle,
    required this.timeAgo,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String subtitle;
  final String timeAgo;
  final IconData icon;
  final Color accent;
}
