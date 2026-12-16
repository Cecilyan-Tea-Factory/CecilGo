import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Feature Screen 03 hero card: Instant Notify Service.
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
          padding: const EdgeInsets.fromLTRB(14, 34, 14, 16),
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
                subtitle: 'Vehicle entered Metro Hub 4',
                highlighted: false,
              ),
              SizedBox(height: 8),
              _NotificationRow(
                icon: Icons.bolt_rounded,
                iconBg: Color(0xFF0D532B),
                iconColor: Colors.white,
                title: 'Out For Delivery',
                time: '12m ago',
                subtitle: 'EV Courier Alex is 3 stops away',
                highlighted: true,
              ),
              SizedBox(height: 8),
              _NotificationRow(
                icon: Icons.verified_outlined,
                iconBg: Color(0xFFCFF6D8),
                iconColor: Color(0xFF157F3D),
                title: 'Eco-Route Completed',
                time: '9m ago',
                subtitle: '1.8 kg CO₂ offset logged',
                highlighted: false,
              ),
            ],
          ),
        ),

        // Floating circular dark brown/amber bell badge centered at the top
        Positioned(
          top: 0,
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: const [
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
                  color: Color(0xFF4D3100),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_active_outlined,
                  color: Colors.white,
                  size: 20,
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
                          fontSize: 12.5,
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
                        fontSize: 10.5,
                        fontWeight: highlighted
                            ? FontWeight.w700
                            : FontWeight.w500,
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
                    fontSize: 11.5,
                    fontWeight: FontWeight.w400,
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
