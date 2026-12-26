import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../screens/Startup, login and choosing screens/role/welcome_role_screen.dart';
import '../../theme/cecilgo_routes.dart';

/// Clickable soft mint pill displaying the active login role
/// ("Logging in as: Manager" / "Logging in as: Admin") with a dropdown chevron.
class LoginRoleSelectorPill extends StatelessWidget {
  const LoginRoleSelectorPill({
    super.key,
    required this.selectedRole,
    required this.onRoleChanged,
  });

  final CecilGoRole selectedRole;
  final ValueChanged<CecilGoRole> onRoleChanged;

  Future<void> _showRolePicker(BuildContext context) async {
    HapticFeedback.selectionClick();
    final chosen = await CecilGoRoutes.showBlurredSheet<CecilGoRole>(
      context,
      barrierLabel: 'Dismiss Role Picker',
      builder: (context) {
        return Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD5DFD8),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select Login Role',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18.5,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F3D22),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final role in CecilGoRole.values)
                    ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      tileColor: role == selectedRole
                          ? const Color(0xFFE7F5EC)
                          : Colors.transparent,
                      leading: Icon(
                        role == CecilGoRole.manager
                            ? Icons.assessment_outlined
                            : Icons.admin_panel_settings_outlined,
                        color: const Color(0xFF0F3D22),
                      ),
                      title: Text(
                        role.label,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF101C15),
                        ),
                      ),
                      trailing: role == selectedRole
                          ? const Icon(
                              Icons.check_circle_rounded,
                              color: Color(0xFF157A3D),
                            )
                          : null,
                      onTap: () => Navigator.of(context).pop(role),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (chosen != null && chosen != selectedRole) {
      onRoleChanged(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFD2F1DC),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: () => _showRolePicker(context),
        borderRadius: BorderRadius.circular(999),
        splashColor: const Color(0xFF0F3D22).withValues(alpha: 0.12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.badge_outlined,
                size: 16,
                color: Color(0xFF0F3D22),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Logging in as: ${selectedRole.label}',
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F3D22),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.arrow_drop_down_rounded,
                size: 20,
                color: Color(0xFF0F3D22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
