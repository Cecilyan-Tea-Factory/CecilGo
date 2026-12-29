import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../models/auth_models.dart';
import '../../../services/auth_service.dart';
import '../../../theme/cecilgo_colors.dart';
import '../../../theme/cecilgo_routes.dart';
import '../../../widgets/login/sri_lanka_mobile_field_login.dart';
import '../../../widgets/onboarding/wordmark_onboarding.dart';
import '../../../widgets/register/legal_document_sheet_register.dart';
import '../login/login_screen.dart';
import '../role/welcome_role_screen.dart';

/// Account registration screen reached from WelcomeRoleScreen ("Continue as [Role]").
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    this.initialRole = CecilGoRole.manager,
    this.onRegisterSubmit,
    this.onRegisterSuccess,
    this.authService,
  });

  final CecilGoRole initialRole;

  /// Callback invoked when validation succeeds with the registration payload.
  /// When omitted, [RegisterScreen] submits directly to the live CecilGo
  /// backend via [authService] (defaults to [AuthService.instance]).
  final ValueChanged<Map<String, dynamic>>? onRegisterSubmit;

  /// Optional callback invoked after live backend registration succeeds.
  final ValueChanged<AuthResponse>? onRegisterSuccess;

  /// Optional [AuthService] override (useful for tests or custom base URLs).
  final AuthService? authService;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static final RegExp _uniqueIdRegex = RegExp(
    r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z0-9-]+$',
  );
  static final RegExp _specialCharRegex = RegExp(r'[^A-Za-z0-9\s]');

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _userIdController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  final ValueNotifier<double> _scrollTilt = ValueNotifier<double>(0.0);

  late CecilGoRole _selectedRole;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _agreedToTerms = false;
  bool _submitted = false;
  bool _isSubmitting = false;

  AuthService get _authService => widget.authService ?? AuthService.instance;

  String? _fullNameError;
  String? _mobileError;
  String? _userIdError;
  String? _passwordError;
  String? _confirmError;
  String? _termsError;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () {
        HapticFeedback.selectionClick();
        showTermsOfServiceSheet(context);
      };
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () {
        HapticFeedback.selectionClick();
        showPrivacyPolicySheet(context);
      };
  }

  @override
  void dispose() {
    _scrollTilt.dispose();
    _fullNameController.dispose();
    _mobileController.dispose();
    _userIdController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  bool get _hasMinLength => _passwordController.text.length >= 8;
  bool get _hasSpecialChar =>
      _specialCharRegex.hasMatch(_passwordController.text);
  bool get _passwordsMatch =>
      _confirmPasswordController.text.isNotEmpty &&
      _confirmPasswordController.text == _passwordController.text;

  double get _strengthProgress {
    var score = 0.0;
    if (_passwordController.text.isNotEmpty) score += 0.25;
    if (_hasMinLength) score += 0.35;
    if (_hasSpecialChar) score += 0.25;
    if (_passwordsMatch) score += 0.15;
    return score.clamp(0.0, 1.0);
  }

  String get _strengthLabel {
    if (_passwordController.text.isEmpty) return 'Not set';
    if (_hasMinLength && _hasSpecialChar && _passwordsMatch) return 'Strong';
    if (_hasMinLength && _hasSpecialChar) return 'Good';
    return 'Weak';
  }

  Color get _strengthColor {
    if (_passwordController.text.isEmpty) return const Color(0xFFB5C0B9);
    if (_hasMinLength && _hasSpecialChar) return const Color(0xFF157A3D);
    return const Color(0xFFD99B26);
  }

  String? _validateFullName(String raw) {
    if (raw.trim().length < 2) {
      return 'Please enter your full name.';
    }
    return null;
  }

  bool _isMobileValid(String raw) {
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 11 && digits.startsWith('94')) {
      digits = digits.substring(2);
    }
    return digits.length == 9 || digits.length == 10;
  }

  String? _validateMobile(String raw) {
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 11 && digits.startsWith('94')) {
      digits = digits.substring(2);
    }
    if (digits.isEmpty) {
      return 'Please enter your mobile number.';
    }
    if (digits.length < 9 || digits.length > 10) {
      return 'Enter a valid 9 or 10 digit mobile number.';
    }
    return null;
  }

  String? _validateUserId(String raw) {
    final value = raw.trim();
    if (value.isEmpty) {
      return 'Please enter the User ID that Admin gave.';
    }
    if (!_uniqueIdRegex.hasMatch(value)) {
      return 'Use letters & numbers (e.g. MGR012).';
    }
    return null;
  }

  String? _validatePassword(String value) {
    if (value.isEmpty) {
      return 'Please enter a password.';
    }
    if (value.length < 8 || !_specialCharRegex.hasMatch(value)) {
      return 'Password must meet all requirements below.';
    }
    return null;
  }

  String? _validateConfirm(String value) {
    if (value.isEmpty) {
      return 'Please confirm your password.';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match.';
    }
    return null;
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final nameErr = _validateFullName(_fullNameController.text);
    final mobErr = _validateMobile(_mobileController.text);
    final idErr = _validateUserId(_userIdController.text);
    final pwErr = _validatePassword(_passwordController.text);
    final confErr = _validateConfirm(_confirmPasswordController.text);
    final termsErr =
        _agreedToTerms ? null : 'Please agree to the Terms & Privacy Policy.';

    setState(() {
      _submitted = true;
      _fullNameError = nameErr;
      _mobileError = mobErr;
      _userIdError = idErr;
      _passwordError = pwErr;
      _confirmError = confErr;
      _termsError = termsErr;
    });

    if (nameErr != null ||
        mobErr != null ||
        idErr != null ||
        pwErr != null ||
        confErr != null ||
        termsErr != null) {
      return;
    }

    var digits = _mobileController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 11 && digits.startsWith('94')) {
      digits = digits.substring(2);
    }
    if (digits.length == 10 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }

    final formattedMobile = '+94 $digits';
    final trimmedName = _fullNameController.text.trim();
    final trimmedUserId = _userIdController.text.trim();

    final payload = <String, dynamic>{
      'role': _selectedRole.id,
      'fullName': trimmedName,
      'mobile': formattedMobile,
      'userId': trimmedUserId,
      'password': _passwordController.text,
    };

    if (widget.onRegisterSubmit != null) {
      widget.onRegisterSubmit!(payload);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final session = await _authService.register(
        role: _selectedRole.id,
        fullName: trimmedName,
        mobile: formattedMobile,
        userId: trimmedUserId,
        password: _passwordController.text,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Registered ${_selectedRole.label} account (${session.user.userId})',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
            ),
            backgroundColor: const Color(0xFF05331B),
            behavior: SnackBarBehavior.floating,
          ),
        );

      if (widget.onRegisterSuccess != null) {
        widget.onRegisterSuccess!(session);
        return;
      }

      Navigator.of(context).pushReplacement(
        CecilGoRoutes.slideFade(LoginScreen(initialRole: _selectedRole)),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        switch (e.code) {
          case 'INVALID_FULL_NAME':
            _fullNameError = e.message;
          case 'INVALID_MOBILE':
          case 'MOBILE_EXISTS':
            _mobileError = e.message;
          case 'INVALID_USER_ID':
          case 'USER_ID_EXISTS':
          case 'USER_ID_NOT_PREAPPROVED':
          case 'ROLE_MISMATCH':
            _userIdError = e.message;
          case 'WEAK_PASSWORD':
            _passwordError = e.message;
        }
      });
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              e.message,
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
            ),
            backgroundColor: const Color(0xFFB42318),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE4F4EC),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFEAF7EE),
              Color(0xFFE1F2E9),
              Color(0xFFD6ECDF),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is ScrollUpdateNotification) {
                    final delta = notification.scrollDelta ?? 0.0;
                    final next = (delta * -0.0016).clamp(-0.038, 0.038);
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
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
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
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Top Branding & Back Button (scrolls with header so it never overlaps inputs)
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              const Center(child: OnboardingWordmark()),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: _RegisterBackButton(
                                  onPressed: () =>
                                      Navigator.of(context).maybePop(),
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: 10),
                        Text(
                          'Register Your Account',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0E1612),
                            letterSpacing: -0.35,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Choose your role and enter your details to get started.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF3A4941),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Role Selector Cards (Manager / Admin)
                        Row(
                          children: [
                            Expanded(
                              child: _RegisterRoleCard(
                                title: 'Manager',
                                subtitle: 'Dispatch',
                                icon: Icons.badge_outlined,
                                selected: _selectedRole == CecilGoRole.manager,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(
                                    () => _selectedRole = CecilGoRole.manager,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _RegisterRoleCard(
                                title: 'Admin',
                                subtitle: 'Fleet Head',
                                icon: Icons.admin_panel_settings_outlined,
                                selected: _selectedRole == CecilGoRole.admin,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(
                                    () => _selectedRole = CecilGoRole.admin,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Role status label row
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'SELECT ACCOUNT ROLE',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF1E2923),
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                            Text(
                              'Active: ${_selectedRole.label}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFFE5A119),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Full Name*
                        _RegisterPillInput(
                          label: 'Full Name*',
                          hintText: 'e.g., John Perera',
                          controller: _fullNameController,
                          prefixIcon: Icons.person_outline_rounded,
                          textInputAction: TextInputAction.next,
                          errorText: _fullNameError,
                          onChanged: (val) {
                            if (_submitted) {
                              setState(
                                () => _fullNameError = _validateFullName(val),
                              );
                            }
                          },
                        ),
                        const SizedBox(height: 14),

                        // Mobile Number* (matches LoginScreen's SriLankaMobileField)
                        SriLankaMobileField(
                          label: 'Mobile Number*',
                          requirementLabel: '',
                          controller: _mobileController,
                          isValid: _isMobileValid(_mobileController.text),
                          errorText: _mobileError,
                          onChanged: (val) {
                            setState(() {
                              if (_submitted) {
                                _mobileError = _validateMobile(val);
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 14),

                        // User ID*
                        _RegisterPillInput(
                          label: 'User ID*',
                          hintText: _selectedRole == CecilGoRole.admin
                              ? 'E.G., ADM012 (CREATE UNIQUE ID)'
                              : 'E.G., MGR012 (CREATE UNIQUE ID)',
                          controller: _userIdController,
                          prefixIcon: Icons.badge_outlined,
                          textInputAction: TextInputAction.next,
                          errorText: _userIdError,
                          onChanged: (val) {
                            if (_submitted) {
                              setState(
                                () => _userIdError = _validateUserId(val),
                              );
                            }
                          },
                        ),
                        const SizedBox(height: 14),

                        // New Password*
                        _RegisterPillInput(
                          label: 'New Password*',
                          hintText: 'Enter password',
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.next,
                          errorText: _passwordError,
                          onChanged: (val) {
                            if (_submitted) {
                              setState(() {
                                _passwordError = _validatePassword(val);
                                _confirmError = _validateConfirm(
                                  _confirmPasswordController.text,
                                );
                              });
                            }
                          },
                          suffixWidget: IconButton(
                            onPressed: () {
                              setState(
                                () => _obscurePassword = !_obscurePassword,
                              );
                            },
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 34,
                              minHeight: 34,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: const Color(0xFF4F5D55),
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Confirm Password*
                        _RegisterPillInput(
                          label: 'Confirm Password*',
                          hintText: 'Re-enter password',
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirm,
                          textInputAction: TextInputAction.done,
                          errorText: _confirmError,
                          onChanged: (val) {
                            if (_submitted) {
                              setState(() {
                                _confirmError = _validateConfirm(val);
                              });
                            }
                          },
                          onSubmitted: (_) => _handleSubmit(),
                          suffixWidget: IconButton(
                            onPressed: () {
                              setState(
                                () => _obscureConfirm = !_obscureConfirm,
                              );
                            },
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 34,
                              minHeight: 34,
                            ),
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: const Color(0xFF4F5D55),
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Password Requirements Card (isolated rebuilds on password typing)
                        AnimatedBuilder(
                          animation: Listenable.merge([
                            _passwordController,
                            _confirmPasswordController,
                          ]),
                          builder: (context, _) {
                            return Container(
                              padding: const EdgeInsets.fromLTRB(
                                18,
                                16,
                                18,
                                18,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F3E6),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: const Color(0xFFE8E4D1),
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x0A0E3B20),
                                    blurRadius: 12,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'PASSWORD REQUIREMENTS',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800,
                                            color: const Color(0xFF1E2923),
                                            letterSpacing: 0.45,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _strengthLabel,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: _strengthColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: _strengthProgress,
                                      minHeight: 5,
                                      backgroundColor: const Color(0xFFE6E3D3),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        _strengthColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  _RegisterRequirementRow(
                                    label: 'At least 8 characters long',
                                    met: _hasMinLength,
                                  ),
                                  const SizedBox(height: 9),
                                  _RegisterRequirementRow(
                                    label: 'Include one special character',
                                    met: _hasSpecialChar,
                                  ),
                                  const SizedBox(height: 9),
                                  _RegisterRequirementRow(
                                    label: 'Passwords match',
                                    met: _passwordsMatch,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),

                        // Terms & Privacy Checkbox Row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() {
                                  _agreedToTerms = !_agreedToTerms;
                                  if (_submitted && _agreedToTerms) {
                                    _termsError = null;
                                  }
                                });
                              },
                              mouseCursor: SystemMouseCursors.click,
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: _agreedToTerms
                                        ? const Color(0xFF05331B)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: _termsError != null
                                          ? const Color(0xFFD92626)
                                          : _agreedToTerms
                                              ? const Color(0xFF05331B)
                                              : const Color(0xFF4F5D55),
                                      width: 1.6,
                                    ),
                                  ),
                                  child: _agreedToTerms
                                      ? const Icon(
                                          Icons.check_rounded,
                                          color: Colors.white,
                                          size: 15,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    _agreedToTerms = !_agreedToTerms;
                                    if (_submitted && _agreedToTerms) {
                                      _termsError = null;
                                    }
                                  });
                                },
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 5),
                                  child: Text.rich(
                                    TextSpan(
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xFF1E2923),
                                        height: 1.4,
                                      ),
                                      children: [
                                        const TextSpan(
                                          text: "I agree to CecilGo's ",
                                        ),
                                        TextSpan(
                                          text: 'Terms of Service',
                                          recognizer: _termsRecognizer,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontWeight: FontWeight.w800,
                                            color: const Color(0xFF0F4A27),
                                            decoration:
                                                TextDecoration.underline,
                                            decorationColor:
                                                const Color(0xFF0F4A27),
                                          ),
                                        ),
                                        const TextSpan(
                                          text:
                                              ' and acknowledge the GPS Fleet Telematics ',
                                        ),
                                        TextSpan(
                                          text: 'Privacy Policy',
                                          recognizer: _privacyRecognizer,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontWeight: FontWeight.w800,
                                            color: const Color(0xFF0F4A27),
                                            decoration:
                                                TextDecoration.underline,
                                            decorationColor:
                                                const Color(0xFF0F4A27),
                                          ),
                                        ),
                                        const TextSpan(text: '.'),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_termsError != null) ...[
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.only(left: 30),
                            child: Text(
                              _termsError!,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFFD92626),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),

                        // Register Now -> Button
                        _RegisterNowButton(
                          onPressed: _handleSubmit,
                          isLoading: _isSubmitting,
                        ),
                        const SizedBox(height: 14),

                        // Already registered? Log In
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Already registered? ',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF4A5550),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                Navigator.of(context).push(
                                  CecilGoRoutes.slideFade(
                                    LoginScreen(initialRole: _selectedRole),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(6),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                child: Text(
                                  'Log In',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: CecilGoColors.crimsonLogin,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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
}

class _RegisterRoleCard extends StatelessWidget {
  const _RegisterRoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF05331B) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? const Color(0x2805331B)
                  : const Color(0x100E3B20),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF0E4D28)
                    : const Color(0xFFF3F2F0),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: selected ? Colors.white : const Color(0xFF2B3530),
                size: 19,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : const Color(0xFF14211A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected
                    ? const Color(0xFF8AD5A4)
                    : const Color(0xFF6B756F),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RegisterPillInput extends StatelessWidget {
  const _RegisterPillInput({
    required this.label,
    required this.hintText,
    required this.controller,
    this.prefixIcon,
    this.obscureText = false,
    this.textInputAction,
    this.errorText,
    this.suffixWidget,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final String hintText;
  final TextEditingController controller;
  final IconData? prefixIcon;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final String? errorText;
  final Widget? suffixWidget;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF14211A),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 46,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: hasError
                  ? const Color(0xFFD92626)
                  : const Color(0xFFE7EFE9),
              width: hasError ? 1.3 : 1.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D0E3B20),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          padding: EdgeInsets.only(
            left: prefixIcon != null ? 16 : 20,
            right: suffixWidget != null ? 8 : 16,
          ),
          child: Row(
            children: [
              if (prefixIcon != null) ...[
                Icon(
                  prefixIcon,
                  color: const Color(0xFF4F5D55),
                  size: 18,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscureText,
                  autocorrect: !obscureText,
                  enableSuggestions: !obscureText,
                  textInputAction: textInputAction,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF14211A),
                  ),
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF96A29B),
                    ),
                    border: InputBorder.none,
                    isCollapsed: true,
                  ),
                ),
              ),
              ?suffixWidget,
            ],
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              errorText!,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFD92626),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _RegisterRequirementRow extends StatelessWidget {
  const _RegisterRequirementRow({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 17,
          height: 17,
          decoration: BoxDecoration(
            color: met ? const Color(0xFF0F4A27) : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(
              color: met ? const Color(0xFF0F4A27) : const Color(0xFFC4CCC7),
              width: 1.5,
            ),
          ),
          child: met
              ? const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 11,
                )
              : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: met ? FontWeight.w600 : FontWeight.w400,
              color: met
                  ? const Color(0xFF14211A)
                  : const Color(0xFF4F5D55),
            ),
          ),
        ),
      ],
    );
  }
}

class _RegisterBackButton extends StatefulWidget {
  const _RegisterBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_RegisterBackButton> createState() => _RegisterBackButtonState();
}

class _RegisterBackButtonState extends State<_RegisterBackButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 95),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeOutBack,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Back to Role Selection',
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFD2E4D8)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x140E3B20),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              splashFactory: InkRipple.splashFactory,
              splashColor: const Color(0xFF0F3D22).withValues(alpha: 0.16),
              highlightColor: const Color(0xFF0F3D22).withValues(alpha: 0.08),
              onHighlightChanged: (highlighted) {
                if (highlighted) {
                  _controller.forward();
                } else {
                  _controller.reverse();
                }
              },
              onTap: () {
                HapticFeedback.lightImpact();
                widget.onPressed();
              },
              child: const Center(
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: Color(0xFF0F3D22),
                  size: 22,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RegisterNowButton extends StatefulWidget {
  const _RegisterNowButton({
    required this.onPressed,
    this.isLoading = false,
  });

  final VoidCallback onPressed;
  final bool isLoading;

  @override
  State<_RegisterNowButton> createState() => _RegisterNowButtonState();
}

class _RegisterNowButtonState extends State<_RegisterNowButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _pressProgress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.955).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeOutBack,
      ),
    );
    _pressProgress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _pressProgress.value;
        return Transform.scale(
          scale: _scale.value,
          child: Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: CecilGoColors.buttonShadowGold.withValues(
                    alpha: 0.30 + (0.18 * t),
                  ),
                  blurRadius: 16 - (6 * t),
                  offset: Offset(0, 5 - (2 * t)),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: CustomPaint(
                painter: _RegisterNowButtonPainter(pressProgress: t),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onHighlightChanged: widget.isLoading
                        ? null
                        : (highlighted) {
                            if (highlighted) {
                              _controller.forward();
                            } else {
                              _controller.reverse();
                            }
                          },
                    onTap: widget.isLoading
                        ? null
                        : () {
                            HapticFeedback.lightImpact();
                            widget.onPressed();
                          },
                    borderRadius: BorderRadius.circular(999),
                    splashFactory: InkRipple.splashFactory,
                    splashColor: CecilGoColors.buttonBorderGold.withValues(
                      alpha: 0.28,
                    ),
                    highlightColor: CecilGoColors.buttonHighlight.withValues(
                      alpha: 0.35,
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: widget.isLoading
                                ? [
                                    const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Registering...',
                                      style: GoogleFonts.plusJakartaSans(
                                        color: Colors.white,
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ]
                                : [
                                    Text(
                                      'Register Now',
                                      style: GoogleFonts.plusJakartaSans(
                                        color: Colors.white,
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                    SizedBox(width: 8 + (4 * t)),
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      color: Colors.white,
                                      size: 19,
                                    ),
                                  ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RegisterNowButtonPainter extends CustomPainter {
  const _RegisterNowButtonPainter({required this.pressProgress});

  final double pressProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(999));

    final baseColor = Color.lerp(
      const Color(0xFF05331B),
      const Color(0xFF0C4D2B),
      pressProgress,
    )!;
    canvas.drawRRect(rrect, Paint()..color = baseColor);

    final borderPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.35, 0.72, 1.0],
        colors: [
          Colors.transparent,
          Color(0x88D4942A),
          CecilGoColors.buttonBorderGold,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 + (0.3 * pressProgress);

    canvas.drawRRect(rrect.deflate(0.6), borderPaint);
  }

  @override
  bool shouldRepaint(covariant _RegisterNowButtonPainter oldDelegate) {
    return oldDelegate.pressProgress != pressProgress;
  }
}
