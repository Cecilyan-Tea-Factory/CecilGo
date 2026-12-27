import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/cecilgo_routes.dart';

class _LegalBullet {
  const _LegalBullet({this.lead, required this.text});

  final String? lead;
  final String text;
}

class _LegalSection {
  const _LegalSection({
    required this.title,
    this.paragraphs = const [],
    this.bullets = const [],
    this.footer,
  });

  final String title;
  final List<String> paragraphs;
  final List<_LegalBullet> bullets;
  final String? footer;
}

const List<_LegalSection> _termsSections = [
  _LegalSection(
    title: '1. Acceptance of Terms',
    paragraphs: [
      'By accessing or using the CecilGo mobile application or web portals, you agree to be bound by these Terms of Service and all applicable laws of Sri Lanka. CecilGo is intended strictly for authorized personnel of Ceciliyan Tea Factory—specifically assigned Managers and Administrators—for internal fleet logistics and vehicle monitoring. If you do not agree to these terms, you must not access or use the platform.',
    ],
  ),
  _LegalSection(
    title: '2. Accounts, Roles & Security',
    bullets: [
      _LegalBullet(
        lead: 'Access Credentials: ',
        text:
            'Accounts are registered using an authorized 10-digit Sri Lankan mobile number or assigned alphanumeric ID, paired with a password of at least 8 characters including a special character.',
      ),
      _LegalBullet(
        lead: 'Role-Based Permissions: ',
        text:
            'Access to features is determined by your assigned role (Manager or Admin). You must not attempt to bypass role restrictions or access analytics and controls outside your authorized scope.',
      ),
      _LegalBullet(
        lead: 'Account Recovery & Device Trust: ',
        text:
            'Password resets require a 4-digit One-Time Password (OTP) sent to your registered mobile number. If you enable Remember Device, you are responsible for keeping that physical device locked and secure.',
      ),
      _LegalBullet(
        lead: 'Credential Confidentiality: ',
        text:
            'You are responsible for all activity carried out under your account. Notify the system administrator immediately if you suspect unauthorized access.',
      ),
    ],
  ),
  _LegalSection(
    title: '3. Permitted Use & Restrictions',
    paragraphs: [
      'CecilGo provides real-time vehicle tracking, route playback history, instant notifications, and fleet analytics (including distance traveled, fuel consumption, and operational metrics). You agree to use the platform solely for legitimate factory operations. You must not:',
    ],
    bullets: [
      _LegalBullet(
        text:
            'Share your login credentials, OTP codes, or exported fleet reports with unauthorized third parties.',
      ),
      _LegalBullet(
        text:
            'Interfere with GPS hardware, telemetry feeds, or API endpoints feeding data to CecilGo.',
      ),
      _LegalBullet(
        text:
            'Reverse-engineer, copy, scrape, or redistribute the CecilGo application, interface, or proprietary analytics.',
      ),
      _LegalBullet(
        text:
            'Use tracking data to harass, unlawfully surveil, or monitor individuals outside authorized work shifts and company vehicles.',
      ),
    ],
  ),
  _LegalSection(
    title: '4. Service Availability & Accuracy',
    paragraphs: [
      "While CecilGo strives for continuous, real-time accuracy, live location tracking, route playback, and notification delivery depend on GPS signal quality, mobile network coverage, and third-party infrastructure. Temporary delays, blind spots, or maintenance downtime may occur. Ceciliyan Tea Factory is not liable for operational delays caused by connectivity interruptions or hardware faults outside the platform's control.",
    ],
  ),
  _LegalSection(
    title: '5. Suspension & Termination',
    paragraphs: [
      'Ceciliyan Tea Factory may suspend or revoke your CecilGo account immediately if your role ends, your authorization is withdrawn, or you violate these Terms.',
    ],
  ),
  _LegalSection(
    title: '6. Governing Law',
    paragraphs: [
      'These Terms are governed by the laws of the Democratic Socialist Republic of Sri Lanka. Any disputes arising from the use of CecilGo shall be subject to the exclusive jurisdiction of the courts of Sri Lanka.',
    ],
  ),
];

const List<_LegalSection> _privacySections = [
  _LegalSection(
    title: '1. Data We Collect',
    paragraphs: [
      'We collect only the data necessary to operate and secure fleet logistics (data minimization):',
    ],
    bullets: [
      _LegalBullet(
        lead: 'Account & Authentication Data: ',
        text:
            'Registered 10-digit mobile number or alphanumeric ID, assigned role (Manager or Admin), hashed passwords, and 4-digit OTP verification logs.',
      ),
      _LegalBullet(
        lead: 'Fleet & Location Telemetry: ',
        text:
            'Real-time GPS coordinates, timestamps, route playback history, distance traveled, fuel consumption metrics, and operational vehicle status.',
      ),
      _LegalBullet(
        lead: 'Device & Usage Data: ',
        text:
            'Trusted device tokens (when Remember Device is enabled), notification delivery tokens for the Instant Notify Service, and login/audit logs.',
      ),
    ],
  ),
  _LegalSection(
    title: '2. Purpose & Lawful Basis for Processing',
    paragraphs: [
      'Under Schedule I of the PDPA, we process this data based on legitimate operational interests and employment/contractual necessity to:',
    ],
    bullets: [
      _LegalBullet(
        text:
            'Monitor active factory vehicles and display live location tracking.',
      ),
      _LegalBullet(
        text:
            'Generate historical route playback and fleet analytics (distance, fuel efficiency, and operations).',
      ),
      _LegalBullet(
        text:
            'Deliver instant operational alerts and notifications to Managers and Admins.',
      ),
      _LegalBullet(
        text:
            'Authenticate users, prevent unauthorized access, and maintain system audit trails.',
      ),
    ],
    footer:
        'Data collected for fleet operations and account security is never sold, rented, or repurposed for marketing.',
  ),
  _LegalSection(
    title: '3. Data Sharing & Cross-Border Processing',
    paragraphs: [
      'Access to CecilGo data is restricted to authorized Ceciliyan Tea Factory Managers, Administrators, and vetted technical infrastructure providers (such as cloud hosting, SMS OTP gateways, and push-notification services) bound by strict confidentiality and data-processing obligations. Where cloud infrastructure operates outside Sri Lanka, transfers follow applicable PDPA cross-border safeguards.',
    ],
  ),
  _LegalSection(
    title: '4. Security Measures',
    paragraphs: [
      'We apply appropriate technical and organizational safeguards to protect your data, including:',
    ],
    bullets: [
      _LegalBullet(
        lead: 'Encryption in Transit: ',
        text:
            'All communication between the CecilGo mobile app, web portals, and backend servers is encrypted using TLS (Transport Layer Security).',
      ),
      _LegalBullet(
        lead: 'Access Controls: ',
        text:
            'Strict role-based access control (RBAC) separating Manager and Admin privileges.',
      ),
      _LegalBullet(
        lead: 'Authentication Protection: ',
        text:
            'Enforced password complexity rules (8+ characters with a special character), OTP-based recovery, and encrypted password hashing.',
      ),
    ],
  ),
  _LegalSection(
    title: '5. Data Retention',
    paragraphs: [
      'We retain personal and fleet data only as long as operationally necessary:',
    ],
    bullets: [
      _LegalBullet(
        lead: 'Account Data: ',
        text:
            'Retained while your account remains active and archived or deleted upon offboarding, subject to factory audit requirements.',
      ),
      _LegalBullet(
        lead: 'Route Playback & Telemetry: ',
        text:
            'Retained in accordance with Ceciliyan Tea Factory’s internal fleet auditing and fuel-reconciliation schedule, after which records are aggregated, anonymized, or permanently deleted.',
      ),
      _LegalBullet(
        lead: 'OTP Codes: ',
        text:
            'Expire shortly after generation and are cleared automatically once used or expired.',
      ),
    ],
  ),
  _LegalSection(
    title: '6. Your Rights & Contact',
    paragraphs: [
      'In line with Sri Lanka’s PDPA framework (including data subject rights provisions as they come into operation), you may request access to, correction of, or updates regarding your account information held in CecilGo.',
      'For privacy inquiries, data correction requests, or to report a suspected security issue, contact the Ceciliyan Tea Factory IT / Data Protection Desk through your internal system administrator.',
    ],
  ),
];

/// Presents the Terms of Service bottom sheet with smooth tilt scrolling.
Future<void> showTermsOfServiceSheet(BuildContext context) {
  return CecilGoRoutes.showBlurredSheet<void>(
    context,
    barrierLabel: 'Dismiss Terms of Service',
    builder: (_) => const _LegalDocumentSheet(
      title: 'Terms of Service',
      badge: 'Ceciliyan Tea Factory • Sri Lanka',
      icon: Icons.gavel_rounded,
      sections: _termsSections,
    ),
  );
}

/// Presents the Privacy Policy bottom sheet with smooth tilt scrolling.
Future<void> showPrivacyPolicySheet(BuildContext context) {
  return CecilGoRoutes.showBlurredSheet<void>(
    context,
    barrierLabel: 'Dismiss Privacy Policy',
    builder: (_) => const _LegalDocumentSheet(
      title: 'Privacy Policy',
      badge: 'Sri Lanka PDPA (Act No. 9 of 2022 & No. 22 of 2025)',
      icon: Icons.privacy_tip_outlined,
      intro:
          'This Privacy Policy explains how CecilGo collects, uses, secures, and retains data in compliance with Sri Lanka’s Personal Data Protection Act, No. 9 of 2022 (PDPA), as amended by the Personal Data Protection (Amendment) Act, No. 22 of 2025 (with core obligations commencing January 1, 2027 under Extraordinary Gazette No. 2498/16).',
      sections: _privacySections,
    ),
  );
}

class _LegalDocumentSheet extends StatefulWidget {
  const _LegalDocumentSheet({
    required this.title,
    required this.badge,
    required this.icon,
    this.intro,
    required this.sections,
  });

  final String title;
  final String badge;
  final IconData icon;
  final String? intro;
  final List<_LegalSection> sections;

  @override
  State<_LegalDocumentSheet> createState() => _LegalDocumentSheetState();
}

class _LegalDocumentSheetState extends State<_LegalDocumentSheet> {
  final ValueNotifier<double> _scrollTilt = ValueNotifier<double>(0.0);

  @override
  void dispose() {
    _scrollTilt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.84;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    return Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 460, maxHeight: maxHeight),
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
              // Drag handle + Title header
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 14),
                child: Column(
                  children: [
                    Container(
                      width: 42,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: const Color(0xFFC8D2CC),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE5F5EB),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            widget.icon,
                            color: const Color(0xFF0F4A27),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.title,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 20.5,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0E1612),
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.badge,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF157A3D),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE8EFEA)),

              // Scrollable body with smooth 3D tilt response
              Flexible(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollUpdateNotification) {
                      final delta = notification.scrollDelta ?? 0.0;
                      final next = (delta * -0.0016).clamp(-0.036, 0.036);
                      if ((next - _scrollTilt.value).abs() > 0.0015) {
                        _scrollTilt.value = next;
                      }
                    } else if (notification is ScrollEndNotification) {
                      if (_scrollTilt.value != 0.0) {
                        _scrollTilt.value = 0.0;
                      }
                    }
                    return false;
                  },
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
                    child: ValueListenableBuilder<double>(
                      valueListenable: _scrollTilt,
                      builder: (context, tilt, child) {
                        return TweenAnimationBuilder<double>(
                          tween: Tween<double>(end: tilt),
                          duration: const Duration(milliseconds: 140),
                          curve: Curves.easeOutCubic,
                          builder: (context, smoothTilt, innerChild) {
                            return Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.0006)
                                ..rotateX(smoothTilt),
                              child: innerChild,
                            );
                          },
                          child: child,
                        );
                      },
                      child: RepaintBoundary(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.intro != null) ...[
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F9F6),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFFE1ECE4),
                                  ),
                                ),
                                child: Text(
                                  widget.intro!,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14.2,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF3A4941),
                                    height: 1.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                            ],
                            for (var i = 0; i < widget.sections.length; i++) ...[
                              _LegalSectionBlock(section: widget.sections[i]),
                              if (i < widget.sections.length - 1)
                                const SizedBox(height: 18),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Bottom close CTA
              Container(
                padding: EdgeInsets.fromLTRB(22, 12, 22, 16 + bottomSafe),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Color(0xFFE8EFEA)),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop();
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
                      'Close',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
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

class _LegalSectionBlock extends StatelessWidget {
  const _LegalSectionBlock({required this.section});

  final _LegalSection section;

  @override
  Widget build(BuildContext context) {
    final bodyStyle = GoogleFonts.plusJakartaSans(
      fontSize: 14.5,
      fontWeight: FontWeight.w500,
      color: const Color(0xFF3A4941),
      height: 1.52,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          section.title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF0F3D22),
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 8),
        for (final paragraph in section.paragraphs) ...[
          Text(paragraph, style: bodyStyle),
          const SizedBox(height: 8),
        ],
        for (final bullet in section.bullets) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '•',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF157A3D),
                    height: 1.4,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: bodyStyle,
                      children: [
                        if (bullet.lead != null)
                          TextSpan(
                            text: bullet.lead,
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF14211A),
                            ),
                          ),
                        TextSpan(text: bullet.text),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (section.footer != null) ...[
          const SizedBox(height: 2),
          Text(
            section.footer!,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F3D22),
              height: 1.48,
            ),
          ),
        ],
      ],
    );
  }
}
