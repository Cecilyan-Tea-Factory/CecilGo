import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../models/auth_models.dart';
import '../../../services/auth_service.dart';
import '../../../theme/cecilgo_colors.dart';
import '../../../widgets/login/password_reset_success_sheet_login.dart';

/// Create New Password screen shown smoothly after OTP verification succeeds.
class CreateNewPasswordScreen extends StatefulWidget {
  const CreateNewPasswordScreen({
    super.key,
    this.phoneNumber,
    this.resetToken,
    this.authService,
    this.onPasswordReset,
  });

  final String? phoneNumber;
  final String? resetToken;
  final AuthService? authService;
  final ValueChanged<String>? onPasswordReset;

  @override
  State<CreateNewPasswordScreen> createState() =>
      _CreateNewPasswordScreenState();
}

class _CreateNewPasswordScreenState extends State<CreateNewPasswordScreen> {
  static final RegExp _specialCharRegex = RegExp(r'[^A-Za-z0-9\s]');

  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  final FocusNode _passwordFocusNode = FocusNode();
  final FocusNode _confirmFocusNode = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _submitted = false;
  bool _isResetting = false;
  String? _passwordError;
  String? _confirmError;

  AuthService get _authService => widget.authService ?? AuthService.instance;

  @override
  void dispose() {
    _passwordFocusNode.dispose();
    _confirmFocusNode.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool get _hasMinLength => _passwordController.text.length >= 8;
  bool get _hasSpecialChar =>
      _specialCharRegex.hasMatch(_passwordController.text);
  bool get _passwordsMatch =>
      _confirmController.text.isNotEmpty &&
      _confirmController.text == _passwordController.text;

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

  String? _validateNewPassword(String value) {
    if (value.isEmpty) {
      return 'Please enter a new password.';
    }
    if (value.length < 8 || !_specialCharRegex.hasMatch(value)) {
      return 'Password must meet all requirements below.';
    }
    return null;
  }

  String? _validateConfirmPassword(String value) {
    if (value.isEmpty) {
      return 'Please confirm your new password.';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match.';
    }
    return null;
  }

  Future<void> _handleResetPassword() async {
    if (_isResetting) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final pwErr = _validateNewPassword(_passwordController.text);
    final confirmErr = _validateConfirmPassword(_confirmController.text);

    setState(() {
      _submitted = true;
      _passwordError = pwErr;
      _confirmError = confirmErr;
    });

    if (pwErr != null || confirmErr != null) {
      return;
    }

    _isResetting = true;
    HapticFeedback.mediumImpact();
    try {
      final hasLiveResetContext = widget.phoneNumber != null &&
          widget.phoneNumber!.isNotEmpty &&
          widget.resetToken != null &&
          widget.resetToken!.isNotEmpty;

      final result = await showPasswordResetSuccessPopup(
        context,
        onExecuteReset: hasLiveResetContext
            ? () async {
                await _authService.resetPassword(
                  mobile: widget.phoneNumber!,
                  resetToken: widget.resetToken!,
                  newPassword: _passwordController.text,
                );
              }
            : null,
      );

      if (!mounted) return;
      if (result == true) {
        widget.onPasswordReset?.call(_passwordController.text);
        // Let the success sheet finish sliding down before transitioning back
        // to LoginScreen so the two animations don't collide.
        await Future<void>.delayed(const Duration(milliseconds: 220));
        if (!mounted) return;
        Navigator.of(context).maybePop();
      } else if (result is ApiException) {
        setState(() {
          if (result.code == 'WEAK_PASSWORD') {
            _passwordError = result.message;
          }
        });
        if (result.code == 'WEAK_PASSWORD') {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _passwordFocusNode.requestFocus();
          });
        }
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(
                result.message,
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
              ),
              backgroundColor: const Color(0xFFB42318),
              behavior: SnackBarBehavior.floating,
            ),
          );
      } else if (result != null && result != false) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Could not reset password. Please try again.',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
              ),
              backgroundColor: const Color(0xFFB42318),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } finally {
      _isResetting = false;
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
              Color(0xFFE8F6EE),
              Color(0xFFE1F2E9),
              Color(0xFFD6ECDF),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const SizedBox(height: 56),

                                  // Centered Security Emblem
                                  Center(
                                    child: Container(
                                      width: 72,
                                      height: 72,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFD2EFE0),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white.withValues(
                                            alpha: 0.8,
                                          ),
                                          width: 2,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Container(
                                        width: 52,
                                        height: 52,
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Color(0x140E3B20),
                                              blurRadius: 12,
                                              offset: Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: const Icon(
                                          Icons.lock_reset_rounded,
                                          color: Color(0xFF0F4A27),
                                          size: 28,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),

                                  // Title
                                  Text(
                                    'Create New Password',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF0F3D22),
                                      letterSpacing: -0.35,
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  // Subtitle
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    child: Text(
                                      'Your new password must be unique and different from your previous credentials to ensure account safety.',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xFF4D5C54),
                                        height: 1.45,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 26),

                                  // New Password*
                                  _PasswordPillInput(
                                    label: 'New Password*',
                                    hintText: 'Enter new password',
                                    controller: _passwordController,
                                    focusNode: _passwordFocusNode,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.next,
                                    errorText: _passwordError,
                                    onToggleObscure: () {
                                      setState(
                                        () => _obscurePassword =
                                            !_obscurePassword,
                                      );
                                      _passwordFocusNode.requestFocus();
                                    },
                                    onChanged: (val) {
                                      if (_submitted) {
                                        setState(() {
                                          _passwordError =
                                              _validateNewPassword(val);
                                          _confirmError =
                                              _validateConfirmPassword(
                                                _confirmController.text,
                                              );
                                        });
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 18),

                                  // Confirm New Password*
                                  _PasswordPillInput(
                                    label: 'Confirm New Password*',
                                    hintText: 'Re-enter new password',
                                    controller: _confirmController,
                                    focusNode: _confirmFocusNode,
                                    obscureText: _obscureConfirm,
                                    textInputAction: TextInputAction.done,
                                    errorText: _confirmError,
                                    onToggleObscure: () {
                                      setState(
                                        () => _obscureConfirm =
                                            !_obscureConfirm,
                                      );
                                      _confirmFocusNode.requestFocus();
                                    },
                                    onChanged: (val) {
                                      if (_submitted) {
                                        setState(() {
                                          _confirmError =
                                              _validateConfirmPassword(val);
                                        });
                                      }
                                    },
                                    onSubmitted: (_) => _handleResetPassword(),
                                  ),
                                  const SizedBox(height: 22),

                                  // Password Requirements + Strength Card (isolated rebuilds)
                                  AnimatedBuilder(
                                    animation: Listenable.merge([
                                      _passwordController,
                                      _confirmController,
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
                                          borderRadius:
                                              BorderRadius.circular(18),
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
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    'PASSWORD REQUIREMENTS',
                                                    style: GoogleFonts
                                                        .plusJakartaSans(
                                                      fontSize: 12.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: const Color(
                                                        0xFF1E2923,
                                                      ),
                                                      letterSpacing: 0.45,
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  _strengthLabel,
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: _strengthColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              child: LinearProgressIndicator(
                                                value: _strengthProgress,
                                                minHeight: 5,
                                                backgroundColor: const Color(
                                                  0xFFE6E3D3,
                                                ),
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                      Color
                                                    >(_strengthColor),
                                              ),
                                            ),
                                            const SizedBox(height: 14),
                                            _RequirementRow(
                                              label:
                                                  'At least 8 characters long',
                                              met: _hasMinLength,
                                            ),
                                            const SizedBox(height: 9),
                                            _RequirementRow(
                                              label:
                                                  'Include one special character',
                                              met: _hasSpecialChar,
                                            ),
                                            const SizedBox(height: 9),
                                            _RequirementRow(
                                              label: 'Passwords match',
                                              met: _passwordsMatch,
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),

                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 24,
                                  bottom: 18,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Reset Password CTA Button
                                    _ResetPasswordButton(
                                      onPressed: _handleResetPassword,
                                    ),
                                    const SizedBox(height: 14),

                                    // Subtle footer caption
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.verified_user_outlined,
                                          size: 14,
                                          color: Color(0xFF5A6B62),
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            'Protected by CecilGo Estate Security',
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF5A6B62),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Top-left Back Button back to LoginScreen
                      Positioned(
                        top: 12,
                        left: 18,
                        child: _CreatePasswordBackButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ),
                    ],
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

class _PasswordPillInput extends StatelessWidget {
  const _PasswordPillInput({
    required this.label,
    required this.hintText,
    required this.controller,
    required this.obscureText,
    required this.onToggleObscure,
    this.focusNode,
    this.textInputAction,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final String hintText;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool obscureText;
  final VoidCallback onToggleObscure;
  final TextInputAction? textInputAction;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1A2820),
            ),
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => focusNode?.requestFocus(),
          child: Container(
            height: 46,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: hasError
                  ? const Color(0xFFD92626)
                  : const Color(0xFFE1EAE4),
              width: hasError ? 1.3 : 1.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F0E3B20),
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.only(left: 16, right: 8),
          child: Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                color: Color(0xFF0F4A27),
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  obscureText: obscureText,
                  autocorrect: false,
                  enableSuggestions: false,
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
              IconButton(
                onPressed: onToggleObscure,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                icon: Icon(
                  obscureText
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: const Color(0xFF3E4B43),
                  size: 20,
                ),
              ),
            ],
          ),
        ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              errorText!,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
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

class _RequirementRow extends StatelessWidget {
  const _RequirementRow({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 18,
          height: 18,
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
                  size: 12,
                )
              : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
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

class _CreatePasswordBackButton extends StatefulWidget {
  const _CreatePasswordBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_CreatePasswordBackButton> createState() =>
      _CreatePasswordBackButtonState();
}

class _CreatePasswordBackButtonState extends State<_CreatePasswordBackButton>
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
      message: 'Back to Login',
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

class _ResetPasswordButton extends StatefulWidget {
  const _ResetPasswordButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_ResetPasswordButton> createState() => _ResetPasswordButtonState();
}

class _ResetPasswordButtonState extends State<_ResetPasswordButton>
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
                painter: _ResetPasswordButtonPainter(pressProgress: t),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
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
                    borderRadius: BorderRadius.circular(999),
                    splashFactory: InkRipple.splashFactory,
                    splashColor: CecilGoColors.buttonBorderGold.withValues(
                      alpha: 0.28,
                    ),
                    highlightColor: CecilGoColors.buttonHighlight.withValues(
                      alpha: 0.35,
                    ),
                    child: Center(
                      child: Text(
                        'Reset Password',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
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

class _ResetPasswordButtonPainter extends CustomPainter {
  const _ResetPasswordButtonPainter({required this.pressProgress});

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
  bool shouldRepaint(covariant _ResetPasswordButtonPainter oldDelegate) {
    return oldDelegate.pressProgress != pressProgress;
  }
}
