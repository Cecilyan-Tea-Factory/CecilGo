import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/auth_models.dart';
import '../../theme/cecilgo_routes.dart';
import '../../utils/profile_image_picker.dart';
import '../cecilgo_logo_mark_welcomescreen.dart';
import 'admin_notification_bell_button.dart';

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
  Uint8List? _profileImageBytes;
  int _idlingMinutes = 20;
  String _selectedLanguage = 'English';

  late String _fullName;
  late String _mobile;
  late String _email;

  @override
  void initState() {
    super.initState();
    _fullName = widget.user.fullName;
    _mobile = widget.user.mobile;
    final normalized = widget.user.userId.toLowerCase().replaceAll(' ', '');
    _email = (normalized.isEmpty || normalized == 'adm-01')
        ? 'manager@cecilgo.lk'
        : '$normalized@cecilgo.lk';
  }

  String get _displayEmail => _email;

  void _showLanguageSheet() {
    HapticFeedback.selectionClick();
    var tempSelected = _selectedLanguage;
    const languages = ['English', 'Tamil', 'Sinhala'];

    CecilGoRoutes.showBlurredSheet<void>(
      context,
      barrierLabel: 'Language',
      builder: (sheetContext) {
        final bottomSafe = MediaQuery.paddingOf(sheetContext).bottom;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Material(
              color: Colors.transparent,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE7F3EB),
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(32)),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x33071F11),
                        blurRadius: 28,
                        offset: Offset(0, -6),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(22, 14, 22, 24 + bottomSafe),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Centered horizontal drag handle
                        Center(
                          child: Container(
                            width: 140,
                            height: 3.5,
                            decoration: BoxDecoration(
                              color: const Color(0xFF9EA8A1),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Title
                        Text(
                          'Language',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF14211A),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // White options card: English | Tamil | Sinhala
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x100E3B20),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              for (var i = 0; i < languages.length; i++) ...[
                                if (i > 0)
                                  const Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 16),
                                    child: Divider(
                                      height: 1,
                                      color: Color(0xFFEDF2EE),
                                    ),
                                  ),
                                InkWell(
                                  borderRadius: BorderRadius.vertical(
                                    top: i == 0
                                        ? const Radius.circular(22)
                                        : Radius.zero,
                                    bottom: i == languages.length - 1
                                        ? const Radius.circular(22)
                                        : Radius.zero,
                                  ),
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setSheetState(
                                      () => tempSelected = languages[i],
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 15,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            languages[i],
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14.2,
                                              fontWeight:
                                                  tempSelected == languages[i]
                                                      ? FontWeight.w800
                                                      : FontWeight.w600,
                                              color: const Color(0xFF14211A),
                                            ),
                                          ),
                                        ),
                                        if (tempSelected == languages[i])
                                          Container(
                                            width: 22,
                                            height: 22,
                                            decoration: const BoxDecoration(
                                              color: Color(0xFF0F7A3E),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.check_rounded,
                                              size: 14,
                                              color: Colors.white,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Save Changes Button
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () {
                              HapticFeedback.mediumImpact();
                              setState(() => _selectedLanguage = tempSelected);
                              Navigator.of(sheetContext).pop();
                              ScaffoldMessenger.of(context)
                                ..clearSnackBars()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Language updated to $_selectedLanguage.',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    backgroundColor: const Color(0xFF0A4A25),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF05331B),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            child: Text(
                              'Save Changes',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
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
        );
      },
    );
  }

  void _showAboutCecilGoSheet() {
    HapticFeedback.selectionClick();
    CecilGoRoutes.showBlurredSheet<void>(
      context,
      barrierLabel: 'About CecilGo',
      builder: (sheetContext) {
        final bottomSafe = MediaQuery.paddingOf(sheetContext).bottom;
        return Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFE7F3EB),
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x33071F11),
                    blurRadius: 28,
                    offset: Offset(0, -6),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(24, 14, 24, 34 + bottomSafe),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Centered horizontal grabber handle
                    Center(
                      child: Container(
                        width: 140,
                        height: 3.5,
                        decoration: BoxDecoration(
                          color: const Color(0xFF9EA8A1),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // "About" in muted sage green
                    Text(
                      'About',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 29,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF6F9981),
                        height: 1.05,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 2),

                    // "Cecil" (evergreen) + "Go" (gold)
                    Text.rich(
                      TextSpan(
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 39,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                          letterSpacing: -1.0,
                        ),
                        children: const [
                          TextSpan(
                            text: 'Cecil',
                            style: TextStyle(color: Color(0xFF053B1D)),
                          ),
                          TextSpan(
                            text: 'Go',
                            style: TextStyle(color: Color(0xFFF2B400)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Project Description Paragraph
                    Text(
                      'CecilGo is a real-time vehicle location tracking and monitoring system developed for Cecilyan Tea Factory, Sri Lanka. It is designed to help management efficiently monitor and manage the factory\'s vehicle fleet through GPS-based tracking, route monitoring, and operational activity tracking. The system provides visibility into vehicle movements, helps identify route deviations, excessive idling, unauthorized trips, and GPS connectivity issues, while offering access to vehicle location history and activity reports. CecilGo aims to improve fleet visibility, operational efficiency, and vehicle monitoring through a simple and user-friendly mobile experience.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF283A30),
                        height: 1.52,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showPhotoPickerOptions({
    required bool hasPhoto,
    required ValueChanged<Uint8List?> onPhotoChanged,
  }) async {
    HapticFeedback.selectionClick();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFEEF6F0),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                const SizedBox(height: 14),
                Text(
                  'Change Profile Picture',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0A4A25),
                  ),
                ),
                const SizedBox(height: 14),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  tileColor: Colors.white,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE7F2EA),
                    child: Icon(
                      Icons.photo_library_rounded,
                      color: Color(0xFF0A4A25),
                    ),
                  ),
                  title: Text(
                    'Choose Photo from Device',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF13261B),
                    ),
                  ),
                  subtitle: Text(
                    'JPG, PNG or WebP image',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: const Color(0xFF5D6A62),
                    ),
                  ),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    final bytes = await pickProfileImageBytes();
                    if (bytes != null) {
                      onPhotoChanged(bytes);
                    }
                  },
                ),
                if (hasPhoto) ...[
                  const SizedBox(height: 10),
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    tileColor: Colors.white,
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFDECEC),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFB42318),
                      ),
                    ),
                    title: Text(
                      'Remove Current Photo',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFB42318),
                      ),
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      onPhotoChanged(null);
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPersonalInformationSheet() {
    HapticFeedback.selectionClick();
    CecilGoRoutes.showBlurredSheet<void>(
      context,
      barrierLabel: 'Personal Information',
      builder: (sheetContext) {
        return _PersonalInformationSheet(
          fullName: _fullName,
          mobile: _mobile,
          email: _email,
          userId: widget.user.userId,
          roleLabel: widget.user.role.toUpperCase(),
          initialImageBytes: _profileImageBytes,
          onPickImage: ({
            required bool hasPhoto,
            required ValueChanged<Uint8List?> onPhotoChanged,
          }) =>
              _showPhotoPickerOptions(
                hasPhoto: hasPhoto,
                onPhotoChanged: onPhotoChanged,
              ),
          onSave: ({
            required String fullName,
            required String mobile,
            required String email,
            Uint8List? profileImageBytes,
          }) {
            setState(() {
              _fullName = fullName;
              _mobile = mobile;
              _email = email;
              _profileImageBytes = profileImageBytes;
            });
            Navigator.of(sheetContext).pop();
            ScaffoldMessenger.of(context)
              ..clearSnackBars()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    'Personal information updated.',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  backgroundColor: const Color(0xFF0A4A25),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          },
        );
      },
    );
  }

  void _showPrivacySecuritySheet() {
    HapticFeedback.selectionClick();
    CecilGoRoutes.showBlurredSheet<void>(
      context,
      barrierLabel: 'Privacy & Security',
      builder: (sheetContext) {
        final bottomSafe = MediaQuery.paddingOf(sheetContext).bottom;
        final maxSheetHeight = MediaQuery.sizeOf(sheetContext).height * 0.80;

        return Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 460,
              maxHeight: maxSheetHeight,
            ),
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFE7F3EB),
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x33071F11),
                    blurRadius: 28,
                    offset: Offset(0, -6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  // Top centered grabber handle
                  Center(
                    child: Container(
                      width: 140,
                      height: 3.5,
                      decoration: BoxDecoration(
                        color: const Color(0xFF9EA8A1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Title
                  Text(
                    'Privacy & Security',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF14211A),
                      letterSpacing: -0.25,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Scrollable Privacy Policy content
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(22, 2, 22, 26 + bottomSafe),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF283A30),
                                height: 1.48,
                              ),
                              children: const [
                                TextSpan(text: 'CecilGo is built to keep '),
                                TextSpan(
                                  text: 'Cecilyan Tea Factory\'s',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                                TextSpan(
                                  text:
                                      ' fleet operations safe, efficient, and transparent while respecting driver privacy. Below is how your data is collected, used, and protected.',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          const _PolicySection(
                            heading: '1. What Information We Collect',
                            bullets: [
                              (
                                title: 'Active Shift Telemetry',
                                body:
                                    'Real-time GPS coordinates, vehicle speed, heading, and movement status (moving vs. idle).',
                              ),
                              (
                                title: 'Trip & Fuel Records',
                                body:
                                    'Trip start/end timestamps, route distance covered, fuel refill logs, and operational alerts (such as prolonged idling or overspeeding).',
                              ),
                              (
                                title: 'Profile & Vehicle Details',
                                body:
                                    'Your name, employee/driver ID, contact number, and assigned lorry registration number.',
                              ),
                              (
                                title: 'No Personal Device Access',
                                body:
                                    'CecilGo never accesses your personal contacts, photos, messages, call logs, or non-work apps.',
                              ),
                            ],
                          ),
                          const _PolicySection(
                            heading: '2. Shift-Only Tracking Guarantee',
                            bullets: [
                              (
                                title: 'Active Duty Only',
                                body:
                                    'Location tracking begins only when you sign in and start an active transport shift.',
                              ),
                              (
                                title: 'Automatic Off-Duty Stop',
                                body:
                                    'The moment you end your shift or log out, GPS tracking stops automatically. Your personal off-hours travel is never recorded or monitored.',
                              ),
                            ],
                          ),
                          const _PolicySection(
                            heading: '3. How Your Data Is Used',
                            bullets: [
                              (
                                title: 'Fleet Coordination',
                                body:
                                    'Helps factory dispatchers monitor live vehicle progress and manage schedules smoothly.',
                              ),
                              (
                                title: 'Fuel & Route Efficiency',
                                body:
                                    'Identifies fuel consumption patterns, unnecessary idle time, and route bottlenecks to reduce operating costs.',
                              ),
                              (
                                title: 'Driver & Vehicle Safety',
                                body:
                                    'Supports timely maintenance scheduling and flags hazardous driving conditions or route deviations early.',
                              ),
                            ],
                          ),
                          const _PolicySection(
                            heading: '4. Security & Data Protection',
                            bullets: [
                              (
                                title: 'Encrypted Communications',
                                body:
                                    'All GPS data, login sessions, and dashboard requests are secured with end-to-end TLS encryption to prevent interception over mobile networks.',
                              ),
                              (
                                title: 'Encrypted Storage & Passwords',
                                body:
                                    'Account passwords are cryptographically hashed, and stored fleet records are protected with database-level encryption.',
                              ),
                              (
                                title: 'Strict Role-Based Access',
                                body:
                                    'Only authorized Cecilyan Tea Factory supervisors and administrators can view fleet analytics. Drivers can view only their own shift history and vehicle logs.',
                              ),
                              (
                                title: 'Audit Accountability',
                                body:
                                    'Every administrative view or edit to trip and fuel records is logged with user and timestamp details.',
                              ),
                            ],
                          ),
                          const _PolicySection(
                            heading:
                                '5. Data Retention & Your Rights (PDPA Alignment)',
                            bullets: [
                              (
                                title: 'Limited Retention',
                                body:
                                    'Detailed route breadcrumb logs are retained for 90 days for operational audits and fuel reconciliation, after which only summarized trip distances and fuel totals are kept.',
                              ),
                              (
                                title: 'No Third-Party Selling',
                                body:
                                    'Your data is never sold, rented, or shared with advertisers or external parties.',
                              ),
                              (
                                title: 'Access & Corrections',
                                body:
                                    'In alignment with Sri Lanka\'s Personal Data Protection Act (PDPA), you may request a copy of your recorded trip logs or ask factory administrators to correct any inaccurate profile or fuel entries.',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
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
                const Spacer(),
                const AdminNotificationBellButton(),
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
                // Circular Avatar with green-gold gradient border + edit camera badge
                GestureDetector(
                  onTap: () => _showPhotoPickerOptions(
                    hasPhoto: _profileImageBytes != null,
                    onPhotoChanged: (bytes) {
                      setState(() => _profileImageBytes = bytes);
                      ScaffoldMessenger.of(context)
                        ..clearSnackBars()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              bytes != null
                                  ? 'Profile picture updated.'
                                  : 'Profile picture removed.',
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
                  child: Stack(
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
                          backgroundImage: _profileImageBytes != null
                              ? MemoryImage(_profileImageBytes!)
                              : null,
                          child: _profileImageBytes != null
                              ? null
                              : Text(
                                  _fullName.isNotEmpty
                                      ? _fullName[0].toUpperCase()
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
                        right: 0,
                        bottom: 2,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5C400),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.2),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            size: 13.5,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Name
                Text(
                  _fullName,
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
                onTap: _showPersonalInformationSheet,
              ),
              const _TileDivider(),
              _MenuRowTile(
                icon: Icons.security_rounded,
                label: 'Privacy & Security',
                onTap: _showPrivacySecuritySheet,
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
                onTap: _showAboutCecilGoSheet,
              ),
              const _TileDivider(),
              _MenuRowTile(
                icon: Icons.language_rounded,
                label: 'Language',
                onTap: _showLanguageSheet,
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

/// Mint-tinted "Personal Information" bottom sheet popup matching the
/// CecilGo Admin Profile edit design.
class _PersonalInformationSheet extends StatefulWidget {
  const _PersonalInformationSheet({
    required this.fullName,
    required this.mobile,
    required this.email,
    required this.userId,
    required this.roleLabel,
    required this.onPickImage,
    required this.onSave,
    this.initialImageBytes,
  });

  final String fullName;
  final String mobile;
  final String email;
  final String userId;
  final String roleLabel;
  final Uint8List? initialImageBytes;
  final Future<void> Function({
    required bool hasPhoto,
    required ValueChanged<Uint8List?> onPhotoChanged,
  }) onPickImage;
  final void Function({
    required String fullName,
    required String mobile,
    required String email,
    Uint8List? profileImageBytes,
  }) onSave;

  @override
  State<_PersonalInformationSheet> createState() =>
      _PersonalInformationSheetState();
}

class _PersonalInformationSheetState extends State<_PersonalInformationSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _emailController;
  late final TextEditingController _userIdController;
  Uint8List? _selectedImageBytes;

  @override
  void initState() {
    super.initState();
    _selectedImageBytes = widget.initialImageBytes;
    _nameController = TextEditingController(text: widget.fullName);
    var localDigits = widget.mobile.replaceFirst('+94', '').trim();
    if (localDigits.isEmpty) {
      localDigits = '77 123 8940';
    }
    _mobileController = TextEditingController(text: localDigits);
    _emailController = TextEditingController(text: widget.email);
    _userIdController = TextEditingController(text: widget.userId);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _userIdController.dispose();
    super.dispose();
  }

  void _handleSave() {
    HapticFeedback.mediumImpact();
    final updatedName = _nameController.text.trim();

    widget.onSave(
      fullName: updatedName.isEmpty ? widget.fullName : updatedName,
      mobile: widget.mobile,
      email: widget.email,
      profileImageBytes: _selectedImageBytes,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    return Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFFE7F3EB),
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x33071F11),
                  blurRadius: 28,
                  offset: Offset(0, -6),
                ),
              ],
            ),
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(22, 12, 22, 24 + bottomSafe),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top drag grabber handle
                  Center(
                    child: Container(
                      width: 140,
                      height: 3.5,
                      decoration: BoxDecoration(
                        color: const Color(0xFF9EA8A1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Title
                  Text(
                    'Personal Information',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF14211A),
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Centered Avatar with green-gold gradient ring + yellow camera badge
                  Center(
                    child: Stack(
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
                            radius: 42,
                            backgroundColor: const Color(0xFF1A4F30),
                            backgroundImage: _selectedImageBytes != null
                                ? MemoryImage(_selectedImageBytes!)
                                : null,
                            child: _selectedImageBytes != null
                                ? null
                                : Text(
                                    _nameController.text.isNotEmpty
                                        ? _nameController.text[0].toUpperCase()
                                        : 'A',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 2,
                          child: GestureDetector(
                            onTap: () => widget.onPickImage(
                              hasPhoto: _selectedImageBytes != null,
                              onPhotoChanged: (bytes) {
                                if (mounted) {
                                  setState(() => _selectedImageBytes = bytes);
                                }
                              },
                            ),
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5C400),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFE7F3EB),
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 13.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Role Badge Pill
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4.5,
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
                            widget.roleLabel,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF6E4308),
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Full Name
                  _SheetPillField(
                    label: 'Full Name',
                    controller: _nameController,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 12),

                  // Mobile Number (non-editable)
                  _SheetPillField(
                    label: 'Mobile Number',
                    controller: _mobileController,
                    readOnly: true,
                    prefixWidget: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '+94',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF425449),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 1.2,
                          height: 18,
                          color: const Color(0xFFB7CEBE),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ),
                    suffixIcon: const Icon(
                      Icons.lock_outline_rounded,
                      size: 16,
                      color: Color(0xFF6B7B72),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Mail address (non-editable)
                  _SheetPillField(
                    label: 'Mail address',
                    controller: _emailController,
                    readOnly: true,
                    suffixIcon: const Icon(
                      Icons.lock_outline_rounded,
                      size: 16,
                      color: Color(0xFF6B7B72),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Unique User ID (non-editable)
                  _SheetPillField(
                    label: 'Unique User ID',
                    controller: _userIdController,
                    readOnly: true,
                    suffixIcon: const Icon(
                      Icons.lock_outline_rounded,
                      size: 16,
                      color: Color(0xFF6B7B72),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Save Changes CTA Button
                  Center(
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _handleSave,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF05331B),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: Text(
                          'Save Changes',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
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
      ),
    );
  }
}

class _SheetPillField extends StatelessWidget {
  const _SheetPillField({
    required this.label,
    required this.controller,
    this.prefixWidget,
    this.suffixIcon,
    this.textInputAction,
    this.readOnly = false,
  });

  final String label;
  final TextEditingController controller;
  final Widget? prefixWidget;
  final Widget? suffixIcon;
  final TextInputAction? textInputAction;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 5),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.8,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0E4722),
            ),
          ),
        ),
        Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: readOnly ? const Color(0xFFF3F8F5) : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: readOnly
                ? Border.all(color: const Color(0xFFD2E4D8))
                : null,
            boxShadow: readOnly
                ? null
                : const [
                    BoxShadow(
                      color: Color(0x140E3B20),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
          ),
          child: Row(
            children: [
              ?prefixWidget,
              Expanded(
                child: TextField(
                  controller: controller,
                  readOnly: readOnly,
                  enabled: !readOnly,
                  canRequestFocus: !readOnly,
                  enableInteractiveSelection: !readOnly,
                  textInputAction: textInputAction,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: readOnly
                        ? const Color(0xFF55655C)
                        : const Color(0xFF14241B),
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isCollapsed: true,
                  ),
                ),
              ),
              if (suffixIcon != null) ...[
                const SizedBox(width: 8),
                suffixIcon!,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({
    required this.heading,
    required this.bullets,
  });

  final String heading;
  final List<({String title, String body})> bullets;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.2,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF14211A),
            ),
          ),
          const SizedBox(height: 6),
          for (final item in bullets) ...[
            Padding(
              padding: const EdgeInsets.only(left: 6, bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '•  ',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF14211A),
                      height: 1.45,
                    ),
                  ),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.6,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF283A30),
                          height: 1.45,
                        ),
                        children: [
                          TextSpan(
                            text: '${item.title}: ',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          TextSpan(text: item.body),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
