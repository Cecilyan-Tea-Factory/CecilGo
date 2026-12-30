import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/auth_models.dart';
import '../../theme/cecilgo_routes.dart';
import '../cecilgo_logo_mark_welcomescreen.dart';

/// Admin Profile & Preferences screen matching the CecilGo identity card,
/// grouped Account / Preferences / Support option cards, and Logout pill.
class AdminProfileView extends StatefulWidget {
  const AdminProfileView({
    super.key,
    required this.user,
    required this.onLogout,
    this.isLoggingOut = false,
  });

  final CecilGoUser user;
  final VoidCallback onLogout;
  final bool isLoggingOut;

  @override
  State<AdminProfileView> createState() => _AdminProfileViewState();
}

class _AdminProfileViewState extends State<AdminProfileView> {
  static const List<int> _idleOptions = [10, 15, 20, 30];

  bool _notificationsEnabled = true;
  int _idlingMinutes = 20;
  String _selectedLanguage = 'English';

  String get _displayEmail {
    final normalized = widget.user.userId.toLowerCase().replaceAll(' ', '');
    if (normalized.isEmpty || normalized == 'adm-01') {
      return 'manager@cecilgo.lk';
    }
    return '$normalized@cecilgo.lk';
  }

  void _showInfoSheet(String title, List<({String label, String value})> rows) {
    HapticFeedback.selectionClick();
    CecilGoRoutes.showBlurredSheet<void>(
      context,
      barrierLabel: title,
      builder: (sheetContext) {
        return Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCAD7CF),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0E2919),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final row in rows) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F9F6),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE0ECE4)),
                      ),
                      child: Row(
                        children: [
                          Text(
                            row.label,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF5D7065),
                            ),
                          ),
                          const Spacer(),
                          Flexible(
                            child: Text(
                              row.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.2,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF102A1B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _cycleIdlingThreshold() {
    HapticFeedback.selectionClick();
    final currentIndex = _idleOptions.indexOf(_idlingMinutes);
    final nextIndex = (currentIndex + 1) % _idleOptions.length;
    setState(() => _idlingMinutes = _idleOptions[nextIndex]);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Idling Alert threshold updated to $_idlingMinutes min.',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFF0A4A25),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Header: CecilGo Pin + "Profile"
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
            child: Row(
              children: [
                const CecilGoLogoMark(width: 28),
                const SizedBox(width: 10),
                Text(
                  'Profile',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0E4722),
                    letterSpacing: -0.4,
                  ),
                ),
              ],
            ),
          ),

          // 2. Profile Identity Card
          Container(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFE5EFE8)),
              gradient: const LinearGradient(
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
                stops: [0.0, 0.35, 0.72, 1.0],
                colors: [
                  Color(0xFFFFF6EC),
                  Colors.white,
                  Colors.white,
                  Color(0xFFEFF8F1),
                ],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x140E3B20),
                  blurRadius: 20,
                  offset: Offset(0, 7),
                ),
              ],
            ),
            child: Column(
              children: [
                // Circular Avatar with green-gold gradient border + check badge
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF0F6B35),
                            Color(0xFFD99B26),
                            Color(0xFF0A4A25),
                          ],
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: const Color(0xFF1A4F30),
                        child: Text(
                          widget.user.fullName.isNotEmpty
                              ? widget.user.fullName[0].toUpperCase()
                              : 'A',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A4A25),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.2),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Name
                Text(
                  widget.user.fullName,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0E4722),
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 6),

                // Role Badge: ADMIN
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBE7C6),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.shield_rounded,
                        size: 13,
                        color: Color(0xFF7D4C08),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.user.role.toUpperCase(),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.8,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF6E4308),
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Email row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.mail_outline_rounded,
                      size: 14,
                      color: Color(0xFF1A6B38),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        _displayEmail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.2,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF56685E),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Organization pill
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDF6EF),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.eco_rounded,
                        size: 13,
                        color: Color(0xFF196E39),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'Cecilyan Natural Tea Estates PLC',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.8,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF284232),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 3. Account Section
          const _SectionHeading('Account'),
          _OptionsGroupCard(
            children: [
              _MenuRowTile(
                icon: Icons.person_rounded,
                label: 'Personal Information',
                onTap: () => _showInfoSheet('Personal Information', [
                  (label: 'Full Name', value: widget.user.fullName),
                  (label: 'User ID', value: widget.user.userId),
                  (label: 'Mobile', value: widget.user.mobile),
                  (label: 'Email', value: _displayEmail),
                ]),
              ),
              const _TileDivider(),
              _MenuRowTile(
                icon: Icons.security_rounded,
                label: 'Privacy & Security',
                onTap: () => _showInfoSheet('Privacy & Security', [
                  (label: 'Authentication', value: 'JWT + bcrypt'),
                  (label: 'Session Guard', value: 'Active'),
                  (label: 'Account Lockout', value: '5 failed attempts'),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 4. Preferences Section
          const _SectionHeading('Preferences'),
          _OptionsGroupCard(
            children: [
              _CustomRowTile(
                icon: Icons.notifications_rounded,
                label: 'Notifications',
                trailing: Transform.scale(
                  scale: 0.86,
                  child: Switch(
                    value: _notificationsEnabled,
                    onChanged: (val) {
                      HapticFeedback.selectionClick();
                      setState(() => _notificationsEnabled = val);
                    },
                    activeThumbColor: Colors.white,
                    activeTrackColor: const Color(0xFF0A4A25),
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: const Color(0xFFC5D0C9),
                  ),
                ),
              ),
              const _TileDivider(),
              _CustomRowTile(
                icon: Icons.hourglass_empty_rounded,
                label: 'Idling Alert',
                onTap: _cycleIdlingThreshold,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7F5EC),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$_idlingMinutes min',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0E4722),
                        ),
                      ),
                      const SizedBox(width: 3),
                      const Icon(
                        Icons.unfold_more_rounded,
                        size: 14,
                        color: Color(0xFF4F6458),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 5. Support Section
          const _SectionHeading('Support'),
          _OptionsGroupCard(
            children: [
              _MenuRowTile(
                icon: Icons.info_outline_rounded,
                label: 'About CecilGo',
                onTap: () => _showInfoSheet('About CecilGo', [
                  (label: 'Application', value: 'CecilGo Fleet Monitor'),
                  (label: 'Version', value: '1.0.0 (IS5109)'),
                  (label: 'Partner', value: 'Cecilyan Tea Factory'),
                ]),
              ),
              const _TileDivider(),
              _MenuRowTile(
                icon: Icons.language_rounded,
                label: 'Language',
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _selectedLanguage = _selectedLanguage == 'English'
                        ? 'සිංහල'
                        : _selectedLanguage == 'සිංහල'
                            ? 'தமிழ்'
                            : 'English';
                  });
                  ScaffoldMessenger.of(context)
                    ..clearSnackBars()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          'Language preference: $_selectedLanguage',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        backgroundColor: const Color(0xFF0A4A25),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                },
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 6. Soft Pink Logout Button
          SizedBox(
            height: 48,
            child: Material(
              color: const Color(0xFFFCDAD7),
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: widget.isLoggingOut ? null : widget.onLogout,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.logout_rounded,
                      size: 19,
                      color: Color(0xFFA61F1F),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.isLoggingOut ? 'Signing Out...' : 'Logout',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFA61F1F),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 8),
      child: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 13.8,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF0E4722),
        ),
      ),
    );
  }
}

class _OptionsGroupCard extends StatelessWidget {
  const _OptionsGroupCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE5EFE8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x100E3B20),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _MenuRowTile extends StatelessWidget {
  const _MenuRowTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _CustomRowTile(
      icon: icon,
      label: label,
      onTap: onTap,
      trailing: const Icon(
        Icons.chevron_right_rounded,
        size: 20,
        color: Color(0xFF7B8C83),
      ),
    );
  }
}

class _CustomRowTile extends StatelessWidget {
  const _CustomRowTile({
    required this.icon,
    required this.label,
    required this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Color(0xFFEAF4EC),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 19,
                color: const Color(0xFF0E4722),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.8,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF14241B),
                ),
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _TileDivider extends StatelessWidget {
  const _TileDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Divider(
        height: 1,
        color: Color(0xFFEDF2EE),
      ),
    );
  }
}
