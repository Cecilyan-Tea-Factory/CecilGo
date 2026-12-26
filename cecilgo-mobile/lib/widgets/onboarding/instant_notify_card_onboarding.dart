import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Feature Screen 03 hero card: Real-Time Alerts.
class InstantNotifyCard extends StatelessWidget {
  const InstantNotifyCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 18),
          padding: const EdgeInsets.fromLTRB(14, 30, 14, 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x140E3B20),
                blurRadius: 28,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _NotificationRow(
                icon: Icons.near_me_outlined,
                iconBg: Color(0xFFFFEAD5),
                iconColor: Color(0xFFE07A22),
                title: 'Geofence Alert',
                time: 'Just now',
                subtitle: 'Lorry entered Estate Sector 4',
                highlighted: false,
              ),
              SizedBox(height: 6),
              _NotificationRow(
                icon: Icons.local_shipping_outlined,
                iconBg: Color(0xFF0D532B),
                iconColor: Colors.white,
                title: 'Collection Shift Active',
                time: '9m ago',
                subtitle: 'Driver Kamal is 3 estates away',
                highlighted: true,
              ),
              SizedBox(height: 6),
              _NotificationRow(
                icon: Icons.verified_outlined,
                iconBg: Color(0xFFCFF6D8),
                iconColor: Color(0xFF157F3D),
                title: 'Weighbridge Logged',
                time: '12m ago',
                subtitle: '1,450 kg green leaf recorded',
                highlighted: false,
              ),
            ],
          ),
        ),

        // Floating circular primary forest-green bell badge centered at the top
        Positioned(
          top: 0,
          child: Container(
            width: 50,
            height: 50,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x1E0E3B20),
                  blurRadius: 14,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: Color(0xFF0F3D22),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_active_outlined,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.time,
    required this.subtitle,
    required this.highlighted,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String time;
  final String subtitle;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: highlighted ? const Color(0xFFE7F5EC) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlighted
              ? const Color(0xFFCDE8D5)
              : const Color(0xFFEDF2EE),
        ),
        boxShadow: highlighted
            ? const [
                BoxShadow(
                  color: Color(0x120B5228),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: highlighted
                              ? const Color(0xFF0B4624)
                              : const Color(0xFF151E19),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      time,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: highlighted
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: highlighted
                            ? const Color(0xFF127A3E)
                            : const Color(0xFF7D8882),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF47544D),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
