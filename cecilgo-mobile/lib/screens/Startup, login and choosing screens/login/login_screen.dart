import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../models/auth_models.dart';
import '../../../services/auth_service.dart';
import '../../../theme/cecilgo_routes.dart';
import '../../../widgets/cecilgo_logo_mark_welcomescreen.dart';
import '../../../widgets/login/background_painter_login.dart';
import '../../../widgets/login/forgot_password_sheet_login.dart';
import '../../../widgets/login/login_cta_button_login.dart';
import '../../../widgets/login/pill_text_field_login.dart';
import '../../../widgets/login/role_selector_pill_login.dart';
import '../../../widgets/login/sri_lanka_mobile_field_login.dart';
import '../../../widgets/onboarding/wordmark_onboarding.dart';
import '../../dashboard/dashboard_screen.dart';
import '../onboarding/feature_onboarding_screen.dart';
import '../role/welcome_role_screen.dart';
import 'create_new_password_screen.dart';

enum _LoginIdentifierMode { userId, mobile }

/// Login screen for CecilGo supporting Manager and Admin roles.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.initialRole = CecilGoRole.manager,
    this.onLoginSubmit,
    this.onLoginSuccess,
    this.authService,
  });

  final CecilGoRole initialRole;

  /// Callback invoked when validation succeeds with
  /// `{ 'role': ..., 'identifier': ..., 'password': ..., 'rememberDevice': ... }`.
  /// When omitted, [LoginScreen] submits directly to the live CecilGo backend
  /// via [authService] (defaults to [AuthService.instance]).
  final ValueChanged<Map<String, dynamic>>? onLoginSubmit;

  /// Optional callback invoked after live backend authentication succeeds.
  final ValueChanged<AuthResponse>? onLoginSuccess;

  /// Optional [AuthService] override (useful for tests or custom base URLs).
  final AuthService? authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static final RegExp _uniqueIdRegex = RegExp(
    r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z0-9-]+$',
  );
  static final RegExp _specialCharRegex = RegExp(r'[^A-Za-z0-9\s]');

  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _identifierFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  late CecilGoRole _selectedRole;
  _LoginIdentifierMode _identifierMode = _LoginIdentifierMode.userId;
  bool _obscurePassword = true;
  bool _rememberDevice = true;
  bool _submitted = false;
  bool _isSubmitting = false;
  bool _hasCredentialFailure = false;
  String? _identifierError;
  String? _passwordError;

  AuthService get _authService => widget.authService ?? AuthService.instance;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
  }

  @override
  void dispose() {
    _identifierFocusNode.dispose();
    _passwordFocusNode.dispose();
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _isIdentifierValid(String raw) {
    final value = raw.trim();
    if (_identifierMode == _LoginIdentifierMode.mobile) {
      final digits = value.replaceAll(RegExp(r'\D'), '');
      return digits.length == 9 || digits.length == 10;
    }
    return _uniqueIdRegex.hasMatch(value);
  }

  bool _isPasswordValid(String value) {
    return value.length >= 8 && _specialCharRegex.hasMatch(value);
  }

  String get _roleUserIdExample =>
      _selectedRole == CecilGoRole.admin ? 'ADM5643' : 'MGR034';

  String? _validateIdentifier(String raw) {
    final value = raw.trim();
    if (_identifierMode == _LoginIdentifierMode.mobile) {
      final digits = value.replaceAll(RegExp(r'\D'), '');
      if (digits.isEmpty) {
        return 'Enter your registered mobile number.';
      }
      if (digits.length < 9 || digits.length > 10) {
        return 'Enter a valid 9 or 10 digit mobile number.';
      }
      return null;
    }

    if (value.isEmpty) {
      return 'Enter your User ID.';
    }
    if (!_uniqueIdRegex.hasMatch(value)) {
      return 'Use an ID with letters & numbers (e.g. $_roleUserIdExample).';
    }
    return null;
  }

  void _switchIdentifierMode(_LoginIdentifierMode mode) {
    if (_identifierMode == mode) return;
    HapticFeedback.selectionClick();
    setState(() {
      _identifierMode = mode;
      _identifierController.clear();
      _identifierError = null;
      _hasCredentialFailure = false;
    });
  }

  String _formatCredentialErrorMessage(ApiException e) {
    int? remainingAttempts;
    if (e.details is Map && e.details['remainingAttempts'] is num) {
      remainingAttempts = (e.details['remainingAttempts'] as num).toInt();
    } else {
      final match = RegExp(
        r'(\d+)\s+attempt\(s\)\s+remaining',
      ).firstMatch(e.message);
      if (match != null) {
        remainingAttempts = int.tryParse(match.group(1) ?? '');
      }
    }

    if (e.code == 'ACCOUNT_LOCKED' || remainingAttempts == 0) {
      return 'Too many failed attempts. Try again shortly or tap Forgot Password.';
    }

    final prefix = _identifierMode == _LoginIdentifierMode.mobile
        ? 'Incorrect mobile number or password.'
        : 'Incorrect User ID or password.';

    if (remainingAttempts != null && remainingAttempts > 0) {
      final attemptsLabel = remainingAttempts == 1
          ? '1 attempt left'
          : '$remainingAttempts attempts left';
      return '$prefix $attemptsLabel.';
    }

    return prefix;
  }

  String? _validatePassword(String value) {
    if (value.isEmpty) {
      return 'Enter your password.';
    }
    if (!_isPasswordValid(value)) {
      return 'Password needs 8+ characters and at least 1 special character.';
    }
    return null;
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;
    final idErr = _validateIdentifier(_identifierController.text);
    final pwErr = _validatePassword(_passwordController.text);

    setState(() {
      _submitted = true;
      _hasCredentialFailure = false;
      _identifierError = idErr;
      _passwordError = pwErr;
    });

    if (idErr != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _identifierFocusNode.requestFocus();
      });
      return;
    }
    if (pwErr != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _passwordFocusNode.requestFocus();
      });
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();

    final String formattedIdentifier;
    if (_identifierMode == _LoginIdentifierMode.mobile) {
      var digits = _identifierController.text.replaceAll(RegExp(r'\D'), '');
      if (digits.length == 10 && digits.startsWith('0')) {
        digits = digits.substring(1);
      }
      formattedIdentifier = '+94 $digits';
    } else {
      formattedIdentifier = _identifierController.text.trim();
    }

    final payload = <String, dynamic>{
      'role': _selectedRole.id,
      'identifier': formattedIdentifier,
      'password': _passwordController.text,
      'rememberDevice': _rememberDevice,
    };

    if (widget.onLoginSubmit != null) {
      widget.onLoginSubmit!(payload);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final session = await _authService.login(
        role: _selectedRole.id,
        identifier: formattedIdentifier,
        password: _passwordController.text,
        rememberDevice: _rememberDevice,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Welcome back, ${session.user.fullName} (${session.user.userId})',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
            ),
            backgroundColor: const Color(0xFF05331B),
            behavior: SnackBarBehavior.floating,
          ),
        );

      if (widget.onLoginSuccess != null) {
        widget.onLoginSuccess!(session);
        return;
      }

      Navigator.of(context).pushAndRemoveUntil(
        CecilGoRoutes.slideFade(
          DashboardScreen(
            user: session.user,
            authService: _authService,
          ),
        ),
        (route) => false,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      final isIdentifierError =
          e.code == 'INVALID_USER_ID' || e.code == 'INVALID_MOBILE';
      final isCredentialError =
          e.code == 'INVALID_CREDENTIALS' || e.code == 'ACCOUNT_LOCKED';
      setState(() {
        if (isIdentifierError) {
          _identifierError = e.message;
        } else if (isCredentialError) {
          _hasCredentialFailure = true;
          _passwordError = _formatCredentialErrorMessage(e);
        } else {
          _passwordError = e.message;
        }
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (isIdentifierError) {
          _identifierFocusNode.requestFocus();
        } else {
          _passwordFocusNode.requestFocus();
        }
      });
      if (!isCredentialError && !isIdentifierError) {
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
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _navigateToRegister() {
    Navigator.of(context).push(
      CecilGoRoutes.slideFade(const FeatureOnboardingScreen()),
    );
  }

  Future<void> _showForgotPasswordSheet({String? initialPhone}) async {
    HapticFeedback.selectionClick();
    await showForgotPasswordPopup(
      context,
      initialPhone: initialPhone ?? _identifierController.text.trim(),
      onSendOtpAsync: (phone) {
        return _authService.sendForgotPasswordOtp(mobile: phone);
      },
      onVerifyOtpAsync: (phone, code) {
        return _authService.verifyForgotPasswordOtp(
          mobile: phone,
          code: code,
        );
      },
      onOtpVerified: (verifyResponse) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).clearSnackBars();
        Navigator.of(context).push(
          CecilGoRoutes.slideFade(
            CreateNewPasswordScreen(
              phoneNumber: verifyResponse.mobile,
              resetToken: verifyResponse.resetToken,
              authService: _authService,
            ),
          ),
        );
      },
      onContactSupport: _showAdminSupportSheet,
    );
  }

  void _showAdminSupportSheet() {
    HapticFeedback.selectionClick();
    CecilGoRoutes.showBlurredSheet<void>(
      context,
      barrierLabel: 'Dismiss Admin Support',
      builder: (sheetContext) {
        return Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD5DFD8),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Contact Tea Factory Admin',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 19.5,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F3D22),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Need help with your User ID or shift access? Reach out to estate dispatch support:',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF4A5550),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const _SupportContactRow(
                    icon: Icons.phone_outlined,
                    label: 'Factory Dispatch Desk',
                    value: '+94 11 234 5678',
                  ),
                  const SizedBox(height: 10),
                  const _SupportContactRow(
                    icon: Icons.email_outlined,
                    label: 'Admin Support Email',
                    value: 'support@cecilgo.lk',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final logoWidth = (screenWidth * 0.21).clamp(76.0, 98.0);
    final identifierValid = _isIdentifierValid(_identifierController.text);

    return Scaffold(
      backgroundColor: const Color(0xFFEAF7EE),
      body: Stack(
        children: [
          const Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: LoginBackgroundPainter(),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 12),

                          // Top Branding
                          CecilGoLogoMark(width: logoWidth),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 6,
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

                          const SizedBox(height: 16),

                          // Header
                          Text(
                            'Welcome Back',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0F3D22),
                              letterSpacing: -0.35,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Industrial Tea Leaf Collection & Fleet Logistics',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF4A5550),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Interactive Role Selector Pill
                          LoginRoleSelectorPill(
                            selectedRole: _selectedRole,
                            onRoleChanged: (role) {
                              setState(() => _selectedRole = role);
                            },
                          ),

                          const SizedBox(height: 20),

                          // Segmented choice: User ID vs Mobile Number
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCEEE2),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _IdentifierModeTab(
                                    label: 'User ID',
                                    icon: Icons.badge_outlined,
                                    selected: _identifierMode ==
                                        _LoginIdentifierMode.userId,
                                    onTap: () => _switchIdentifierMode(
                                      _LoginIdentifierMode.userId,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: _IdentifierModeTab(
                                    label: 'Mobile Number',
                                    icon: Icons.phone_android_rounded,
                                    selected: _identifierMode ==
                                        _LoginIdentifierMode.mobile,
                                    onTap: () => _switchIdentifierMode(
                                      _LoginIdentifierMode.mobile,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Mobile Number or User ID Field
                          if (_identifierMode == _LoginIdentifierMode.mobile)
                            SriLankaMobileField(
                              controller: _identifierController,
                              focusNode: _identifierFocusNode,
                              isValid:
                                  identifierValid && !_hasCredentialFailure,
                              errorText: _identifierError,
                              onChanged: (value) {
                                setState(() {
                                  if (_hasCredentialFailure) {
                                    _hasCredentialFailure = false;
                                    _passwordError = null;
                                  }
                                  if (_submitted) {
                                    _identifierError =
                                        _validateIdentifier(value);
                                  }
                                });
                              },
                            )
                          else
                            LoginPillField(
                              label: 'User ID',
                              requirementLabel: 'REQUIRED',
                              controller: _identifierController,
                              focusNode: _identifierFocusNode,
                              hintText: _roleUserIdExample,
                              prefixIcon: Icons.badge_outlined,
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.next,
                              errorText: _identifierError,
                              onChanged: (value) {
                                setState(() {
                                  if (_hasCredentialFailure) {
                                    _hasCredentialFailure = false;
                                    _passwordError = null;
                                  }
                                  if (_submitted) {
                                    _identifierError =
                                        _validateIdentifier(value);
                                  }
                                });
                              },
                              suffixWidget:
                                  (identifierValid && !_hasCredentialFailure)
                                      ? const Icon(
                                          Icons.check_circle_rounded,
                                          color: Color(0xFF157A3D),
                                          size: 20,
                                        )
                                      : null,
                            ),

                          const SizedBox(height: 18),

                          // Password Field
                          LoginPillField(
                            label: 'Password',
                            requirementLabel: '8+ CHARS & 1 SPECIAL',
                            controller: _passwordController,
                            focusNode: _passwordFocusNode,
                            hintText: 'Enter your password',
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            errorText: _passwordError,
                            onChanged: (value) {
                              if (_submitted || _hasCredentialFailure) {
                                setState(() {
                                  _hasCredentialFailure = false;
                                  _passwordError = _validatePassword(value);
                                });
                              }
                            },
                            onSubmitted: (_) => _handleSubmit(),
                            suffixWidget: IconButton(
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                                _passwordFocusNode.requestFocus();
                              },
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: const Color(0xFF3E4B43),
                                size: 20,
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Remember Device & Forgot Password Row
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                InkWell(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() {
                                      _rememberDevice = !_rememberDevice;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 2,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 180,
                                          ),
                                          width: 20,
                                          height: 20,
                                          decoration: BoxDecoration(
                                            color: _rememberDevice
                                                ? const Color(0xFF05331B)
                                                : Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                              color: _rememberDevice
                                                  ? const Color(0xFF05331B)
                                                  : const Color(0xFFB5C2BA),
                                              width: 1.5,
                                            ),
                                          ),
                                          child: _rememberDevice
                                              ? const Icon(
                                                  Icons.check_rounded,
                                                  color: Colors.white,
                                                  size: 14,
                                                )
                                              : null,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Remember Device',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF1A2620),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: _showForgotPasswordSheet,
                                  borderRadius: BorderRadius.circular(6),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 4,
                                    ),
                                    child: Text(
                                      'Forgot Password?',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF8A6315),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Main CTA Button
                          LoginShiftButton(
                            onPressed: _handleSubmit,
                            isLoading: _isSubmitting,
                          ),

                          const SizedBox(height: 16),

                          // Register Your Account prompt
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'No Account?  ',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF4A5550),
                                ),
                              ),
                              InkWell(
                                onTap: _navigateToRegister,
                                borderRadius: BorderRadius.circular(6),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                    vertical: 2,
                                  ),
                                  child: Text(
                                    'Register Your Account',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF0F3D22),
                                      decoration: TextDecoration.underline,
                                      decorationColor: const Color(0xFF0F3D22),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 28),

                          // Contact Tea Factory Admin prompt
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Having trouble logging in?  ',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF4A5550),
                                ),
                              ),
                              InkWell(
                                onTap: _showAdminSupportSheet,
                                borderRadius: BorderRadius.circular(6),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                    vertical: 2,
                                  ),
                                  child: Text(
                                    'Contact Tea Factory Admin',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF0F3D22),
                                      decoration: TextDecoration.underline,
                                      decorationColor: const Color(0xFF0F3D22),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Top-left circular back button directly to Get Started
                    Positioned(
                      top: 12,
                      left: 18,
                      child: _LoginBackButton(
                        onPressed: () => Navigator.of(context)
                            .popUntil((route) => route.isFirst),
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

class _LoginBackButton extends StatefulWidget {
  const _LoginBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_LoginBackButton> createState() => _LoginBackButtonState();
}

class _LoginBackButtonState extends State<_LoginBackButton>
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
      message: 'Back to Get Started',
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

class _IdentifierModeTab extends StatelessWidget {
  const _IdentifierModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x140E3B20),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected
                  ? const Color(0xFF0F3D22)
                  : const Color(0xFF4F5D55),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? const Color(0xFF0F3D22)
                      : const Color(0xFF4F5D55),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportContactRow extends StatelessWidget {
  const _SupportContactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8F4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF0F3D22), size: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF526059),
                ),
              ),
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F3D22),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
