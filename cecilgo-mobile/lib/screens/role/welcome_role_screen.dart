import 'package:flutter/material.dart';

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

  @override
  Widget build(BuildContext context) {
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
        child: const SafeArea(child: SizedBox.expand()),
      ),
    );
  }
}
