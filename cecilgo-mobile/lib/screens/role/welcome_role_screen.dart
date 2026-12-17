import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../widgets/cecilgo_logo_mark_welcomescreen.dart';
import '../../widgets/onboarding/wordmark_onboarding.dart';
import '../../widgets/role/continue_role_button_role.dart';
import '../../widgets/role/role_selection_card_role.dart';

/// Available workspace roles on WelcomeRoleScreen.
enum CecilGoRole {
  manager(id: 'manager', label: 'Manager'),
  admin(id: 'admin', label: 'Admin');

  const CecilGoRole({required this.id, required this.label});

  final String id;
  final String label;
}

/// Welcome / Role Selection screen for CecilGo.
class WelcomeRoleScreen extends StatefulWidget {
  const WelcomeRoleScreen({
    super.key,
    this.onContinue,
  });

  /// Callback invoked with `'manager'` or `'admin'` when tapping Continue.
  final ValueChanged<String>? onContinue;

  @override
  State<WelcomeRoleScreen> createState() => _WelcomeRoleScreenState();
}

class _WelcomeRoleScreenState extends State<WelcomeRoleScreen> {
  CecilGoRole _selectedRole = CecilGoRole.manager;

  void _handleContinue(BuildContext context) {
    if (widget.onContinue != null) {
      widget.onContinue!(_selectedRole.id);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Continuing to ${_selectedRole.label} workspace...',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
        ),
        backgroundColor: const Color(0xFF05331B),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final logoWidth = (screenWidth * 0.28).clamp(96.0, 120.0);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.72, 0.90, 1.0],
            colors: [
              Color(0xFFEAF7EE),
              Color(0xFFE5F4EA),
              Color(0xFFD2E9DA),
              Color(0xFFB3D6BF),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isCompact = constraints.maxHeight < 580;

                  final content = SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (isCompact)
                            const SizedBox(height: 16)
                          else
                            const Spacer(flex: 2),
                          CecilGoLogoMark(width: logoWidth),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: const Color(0xFFC2E7CD),
                                width: 1.2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x140E3B20),
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const OnboardingWordmark(),
                          ),
                          SizedBox(height: isCompact ? 18 : 26),
                          Text(
                            'Welcome to CecilGo',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: isCompact ? 23 : 26,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0F3D22),
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Select your role to access your estate\nworkspace',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: isCompact ? 13.2 : 14,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF526059),
                              height: 1.4,
                            ),
                          ),
                          if (isCompact)
                            const SizedBox(height: 24)
                          else
                            const Spacer(flex: 3),
                          RoleSelectionCard(
                            label: CecilGoRole.manager.label,
                            icon: Icons.assessment_outlined,
                            selected: _selectedRole == CecilGoRole.manager,
                            onTap: () => setState(
                              () => _selectedRole = CecilGoRole.manager,
                            ),
                          ),
                          const SizedBox(height: 16),
                          RoleSelectionCard(
                            label: CecilGoRole.admin.label,
                            icon: Icons.admin_panel_settings_outlined,
                            selected: _selectedRole == CecilGoRole.admin,
                            onTap: () => setState(
                              () => _selectedRole = CecilGoRole.admin,
                            ),
                          ),
                          if (isCompact)
                            const SizedBox(height: 28)
                          else
                            const Spacer(flex: 4),
                          ContinueRoleButton(
                            roleLabel: _selectedRole.label,
                            onPressed: () => _handleContinue(context),
                          ),
                          SizedBox(height: isCompact ? 20 : 28),
                        ],
                      ),
                    ),
                  );

                  if (isCompact) {
                    return SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: content,
                    );
                  }

                  return SizedBox(
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                    child: content,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
