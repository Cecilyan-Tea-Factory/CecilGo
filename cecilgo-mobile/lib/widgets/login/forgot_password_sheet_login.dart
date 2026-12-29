import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/auth_models.dart';
import '../../theme/cecilgo_colors.dart';
import '../../theme/cecilgo_routes.dart';
import 'animated_status_badge_login.dart';
import 'verification_sheet_login.dart';

enum _ForgotFlowStep { enterPhone, verifyOtp, verifying, verified, invalidOtp }

/// Displays the frosted-backdrop Forgot Password & OTP Verification flow
/// inside a single smooth bottom sheet so transitioning from "Send OTP" to
/// "Verification" (and back via the pencil edit button) is instantaneous and
/// never drops or flickers the backdrop.
///
/// Pass [onSendOtpAsync] and [onVerifyOtpAsync] to connect directly to the live
/// backend OTP endpoints. When omitted, falls back to [otpValidator] or
/// [demoValidOtp] (`'1234'`).
Future<void> showForgotPasswordPopup(
  BuildContext context, {
  String initialPhone = '',
  String demoValidOtp = '1234',
  bool Function(String code)? otpValidator,
  ValueChanged<String>? onSendOtp,
  Future<OtpSendResponse> Function(String phone)? onSendOtpAsync,
  void Function(String phone, String code)? onVerifyOtp,
  Future<OtpVerifyResponse> Function(String phone, String code)?
      onVerifyOtpAsync,
  void Function(OtpVerifyResponse response)? onOtpVerified,
  ValueChanged<String>? onResendOtp,
  VoidCallback? onContactSupport,
}) {
  return CecilGoRoutes.showBlurredSheet<void>(
    context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss Forgot Password',
    builder: (dialogContext) {
      return _ForgotPasswordPopup(
        initialPhone: initialPhone,
        demoValidOtp: demoValidOtp,
        otpValidator: otpValidator,
        onSendOtp: onSendOtp,
        onSendOtpAsync: onSendOtpAsync,
        onVerifyOtp: onVerifyOtp,
        onVerifyOtpAsync: onVerifyOtpAsync,
        onOtpVerified: onOtpVerified,
        onResendOtp: onResendOtp,
        onContactSupport: onContactSupport,
      );
    },
  );
}

class _ForgotPasswordPopup extends StatefulWidget {
  const _ForgotPasswordPopup({
    required this.initialPhone,
    required this.demoValidOtp,
    this.otpValidator,
    this.onSendOtp,
    this.onSendOtpAsync,
    this.onVerifyOtp,
    this.onVerifyOtpAsync,
    this.onOtpVerified,
    this.onResendOtp,
    this.onContactSupport,
  });

  final String initialPhone;
  final String demoValidOtp;
  final bool Function(String code)? otpValidator;
  final ValueChanged<String>? onSendOtp;
  final Future<OtpSendResponse> Function(String phone)? onSendOtpAsync;
  final void Function(String phone, String code)? onVerifyOtp;
  final Future<OtpVerifyResponse> Function(String phone, String code)?
      onVerifyOtpAsync;
  final void Function(OtpVerifyResponse response)? onOtpVerified;
  final ValueChanged<String>? onResendOtp;
  final VoidCallback? onContactSupport;

  @override
  State<_ForgotPasswordPopup> createState() => _ForgotPasswordPopupState();
}

class _ForgotPasswordPopupState extends State<_ForgotPasswordPopup> {
  late final TextEditingController _phoneController;
  late final FocusNode _phoneFocusNode;
  _ForgotFlowStep _step = _ForgotFlowStep.enterPhone;
  bool _isForwardTransition = true;
  bool _suppressKeyboardInset = false;
  String _submittedPhone = '';
  String? _errorText;
  String? _devOtp;
  String? _resendErrorText;
  String? _otpErrorMessage;
  bool _isSendingOtp = false;
  Timer? _verifiedRedirectTimer;
  double _dragOffset = 0.0;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    var digits = widget.initialPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 11 && digits.startsWith('94')) {
      digits = digits.substring(2);
    }
    final prefill = digits.length >= 9 && digits.length <= 10 ? digits : '';
    _phoneController = TextEditingController(text: prefill);
    _phoneFocusNode = FocusNode()..addListener(_handleAnyFieldFocus);
    FocusManager.instance.addListener(_handleAnyFieldFocus);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_handleAnyFieldFocus);
    _verifiedRedirectTimer?.cancel();
    _phoneFocusNode.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _handleAnyFieldFocus() {
    if (!mounted || !_suppressKeyboardInset) return;
    final focus = FocusManager.instance.primaryFocus;
    if (focus != null && focus.hasPrimaryFocus) {
      final ctx = focus.context;
      if (ctx != null && ctx.widget is EditableText) {
        setState(() => _suppressKeyboardInset = false);
      }
    }
  }

  String? _validatePhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return 'Please enter your registered mobile number.';
    }
    if (digits.length == 11 && digits.startsWith('94')) {
      digits = digits.substring(2);
    }
    if (digits.length < 9 || digits.length > 10) {
      return 'Enter a valid 9 or 10 digit mobile number.';
    }
    return null;
  }

  void _dismissKeyboard() {
    _phoneFocusNode.unfocus();
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
  }

  Future<void> _handleSendOtp() async {
    if (_isSendingOtp) return;
    final err = _validatePhone(_phoneController.text);
    if (err != null) {
      setState(() => _errorText = err);
      return;
    }

    _dismissKeyboard();

    var digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 11 && digits.startsWith('94')) {
      digits = digits.substring(2);
    }
    if (digits.length == 10 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }

    final formatted = '+94 $digits';
    String? receivedDevOtp;

    if (widget.onSendOtpAsync != null) {
      setState(() {
        _isSendingOtp = true;
        _errorText = null;
        _resendErrorText = null;
      });
      try {
        final sendRes = await widget.onSendOtpAsync!(formatted);
        receivedDevOtp = sendRes.devOtp;
        if (!mounted) return;
      } on ApiException catch (e) {
        if (!mounted) return;
        setState(() {
          _isSendingOtp = false;
          _errorText = e.message;
        });
        return;
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _isSendingOtp = false;
          _errorText = 'Could not send OTP. Please try again.';
        });
        return;
      }
    } else {
      widget.onSendOtp?.call(formatted);
    }

    if (!mounted) return;
    setState(() {
      _isSendingOtp = false;
      _errorText = null;
      _resendErrorText = null;
      _devOtp = receivedDevOtp;
      _submittedPhone = formatted;
      _suppressKeyboardInset = true;
      _isForwardTransition = true;
      _step = _ForgotFlowStep.verifyOtp;
    });
  }

  Future<void> _handleResendOtp() async {
    if (widget.onSendOtpAsync != null) {
      setState(() => _resendErrorText = null);
      try {
        final sendRes = await widget.onSendOtpAsync!(_submittedPhone);
        if (!mounted) return;
        setState(() {
          _devOtp = sendRes.devOtp;
          _resendErrorText = null;
        });
      } on ApiException catch (e) {
        if (!mounted) return;
        setState(() => _resendErrorText = e.message);
      } catch (_) {
        if (!mounted) return;
        setState(
          () => _resendErrorText = 'Could not resend OTP. Please try again.',
        );
      }
      return;
    }
    widget.onResendOtp?.call(_submittedPhone);
  }

  Future<void> _handleOtpSubmitted(String code) async {
    _dismissKeyboard();
    _verifiedRedirectTimer?.cancel();

    setState(() {
      _suppressKeyboardInset = true;
      _otpErrorMessage = null;
      _step = _ForgotFlowStep.verifying;
    });

    if (widget.onVerifyOtpAsync != null) {
      OtpVerifyResponse? verifyResponse;
      String? failureMessage;

      await Future.wait<void>([
        Future<void>.delayed(const Duration(milliseconds: 1050)),
        () async {
          try {
            verifyResponse = await widget.onVerifyOtpAsync!(
              _submittedPhone,
              code,
            );
          } on ApiException catch (e) {
            failureMessage = e.message;
          } catch (_) {
            failureMessage = 'Verification failed. Please try again.';
          }
        }(),
      ]);

      if (!mounted) return;

      if (verifyResponse == null || !verifyResponse!.verified) {
        HapticFeedback.heavyImpact();
        setState(() {
          _otpErrorMessage = failureMessage;
          _step = _ForgotFlowStep.invalidOtp;
        });
        _verifiedRedirectTimer = Timer(const Duration(milliseconds: 1850), () {
          if (!mounted) return;
          setState(() => _step = _ForgotFlowStep.verifyOtp);
        });
        return;
      }

      HapticFeedback.mediumImpact();
      setState(() => _step = _ForgotFlowStep.verified);
      final confirmed = verifyResponse!;
      _verifiedRedirectTimer = Timer(const Duration(milliseconds: 1850), () {
        if (!mounted) return;
        Navigator.of(context).pop();
        if (widget.onOtpVerified != null) {
          widget.onOtpVerified!(confirmed);
        } else {
          widget.onVerifyOtp?.call(_submittedPhone, code);
        }
      });
      return;
    }

    final isCorrect = widget.otpValidator != null
        ? widget.otpValidator!(code)
        : code == widget.demoValidOtp;

    _verifiedRedirectTimer = Timer(const Duration(milliseconds: 1050), () {
      if (!mounted) return;

      if (!isCorrect) {
        HapticFeedback.heavyImpact();
        setState(() => _step = _ForgotFlowStep.invalidOtp);
        _verifiedRedirectTimer = Timer(const Duration(milliseconds: 1850), () {
          if (!mounted) return;
          setState(() => _step = _ForgotFlowStep.verifyOtp);
        });
        return;
      }

      HapticFeedback.mediumImpact();
      setState(() => _step = _ForgotFlowStep.verified);
      _verifiedRedirectTimer = Timer(const Duration(milliseconds: 1850), () {
        if (!mounted) return;
        Navigator.of(context).pop();
        widget.onVerifyOtp?.call(_submittedPhone, code);
      });
    });
  }

  void _handleVerticalDragUpdate(DragUpdateDetails details) {
    final next = (_dragOffset + details.delta.dy).clamp(0.0, 260.0);
    setState(() {
      _isDragging = true;
      _dragOffset = next;
    });
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0.0;
    if (_dragOffset > 90 || velocity > 480) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _isDragging = false;
      _dragOffset = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isStatusStep = _step == _ForgotFlowStep.verifying ||
        _step == _ForgotFlowStep.verified ||
        _step == _ForgotFlowStep.invalidOtp;
    final bottomInset = (isStatusStep || _suppressKeyboardInset)
        ? 0.0
        : MediaQuery.viewInsetsOf(context).bottom;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    return Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 70),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.only(bottom: bottomInset),
          child: AnimatedContainer(
            duration: _isDragging
                ? Duration.zero
                : const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(0, _dragOffset, 0),
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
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
                  // Centered horizontal drag handle (grabber bar)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onVerticalDragUpdate: _handleVerticalDragUpdate,
                    onVerticalDragEnd: _handleVerticalDragEnd,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Center(
                        child: Container(
                          width: 42,
                          height: 4.5,
                          decoration: BoxDecoration(
                            color: const Color(0xFF9DB5A6),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),
                  ),

                  AnimatedSize(
                    duration: const Duration(milliseconds: 210),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 210),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: (currentChild, previousChildren) {
                        return Stack(
                          alignment: Alignment.topCenter,
                          children: <Widget>[
                            ...previousChildren,
                            ?currentChild,
                          ],
                        );
                      },
                      transitionBuilder: (child, animation) {
                        final isIncoming = child.key == ValueKey<String>(
                          switch (_step) {
                            _ForgotFlowStep.enterPhone => 'enter_phone_step',
                            _ForgotFlowStep.verifyOtp => 'verify_step',
                            _ForgotFlowStep.verifying ||
                            _ForgotFlowStep.verified ||
                            _ForgotFlowStep.invalidOtp =>
                              'otp_status_step',
                          },
                        );
                        final slideOffset = _isForwardTransition
                            ? (isIncoming
                                ? const Offset(0.06, 0)
                                : const Offset(-0.06, 0))
                            : (isIncoming
                                ? const Offset(-0.06, 0)
                                : const Offset(0.06, 0));

                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: slideOffset,
                              end: Offset.zero,
                            ).animate(animation),
                            child: RepaintBoundary(child: child),
                          ),
                        );
                      },
                      child: switch (_step) {
                        _ForgotFlowStep.enterPhone => _buildEnterPhoneStep(),
                        _ForgotFlowStep.verifyOtp => VerificationStepContent(
                          key: const ValueKey<String>('verify_step'),
                          phoneNumber: _submittedPhone,
                          devOtp: _devOtp,
                          externalErrorText: _resendErrorText,
                          onEditPhone: () {
                            setState(() {
                              _isForwardTransition = false;
                              _resendErrorText = null;
                              _step = _ForgotFlowStep.enterPhone;
                            });
                          },
                          onResendOtp: _handleResendOtp,
                          onVerifyOtp: _handleOtpSubmitted,
                          onContactSupport: () {
                            widget.onContactSupport?.call();
                          },
                        ),
                        _ForgotFlowStep.verifying ||
                        _ForgotFlowStep.verified ||
                        _ForgotFlowStep.invalidOtp => _OtpStatusStep(
                          key: const ValueKey<String>('otp_status_step'),
                          mode: switch (_step) {
                            _ForgotFlowStep.verifying =>
                              StatusBadgeMode.loading,
                            _ForgotFlowStep.verified => StatusBadgeMode.success,
                            _ => StatusBadgeMode.error,
                          },
                          errorMessage: _otpErrorMessage,
                          onTryAgain: () {
                            _verifiedRedirectTimer?.cancel();
                            setState(() {
                              _isForwardTransition = false;
                              _step = _ForgotFlowStep.verifyOtp;
                            });
                          },
                        ),
                      },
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

  Widget _buildEnterPhoneStep() {
    return Column(
      key: const ValueKey<String>('enter_phone_step'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Title
        Text(
          'Forgot password',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0E1612),
            letterSpacing: -0.35,
          ),
        ),
        const SizedBox(height: 10),

        // Subtitle
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            'Enter your registered mobile number to receive a 4-digit verification code.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF4A5550),
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(height: 22),

        // White rounded card with numbered badge & phone pill input
        Container(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF7FBF8),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE5EFE8)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D0E3B20),
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      color: Color(0xFFAEF0BC),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '1',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F4A27),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Registered Mobile Number',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF14211A),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Rounded pill phone input with Sri Lankan flag & +94
              Container(
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFECEFEE),
                  borderRadius: BorderRadius.circular(999),
                  border: _errorText != null
                      ? Border.all(color: const Color(0xFFD92626), width: 1.2)
                      : null,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.phone_android_rounded,
                      color: Color(0xFF0F4A27),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    const _SriLankaFlag(),
                    const SizedBox(width: 6),
                    Text(
                      '+94',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF14211A),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        focusNode: _phoneFocusNode,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        onTap: () {
                          if (_suppressKeyboardInset) {
                            setState(() => _suppressKeyboardInset = false);
                          }
                        },
                        onChanged: (_) {
                          if (_errorText != null) {
                            setState(() => _errorText = null);
                          }
                        },
                        onSubmitted: (_) => _handleSendOtp(),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF14211A),
                        ),
                        decoration: InputDecoration(
                          hintText: '77 123 4567',
                          hintStyle: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF7D8882),
                          ),
                          border: InputBorder.none,
                          isCollapsed: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    _errorText!,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFFD92626),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),

        // "Send OTP ->" button
        _SendOtpButton(
          onPressed: _handleSendOtp,
          isLoading: _isSendingOtp,
        ),
      ],
    );
  }
}

/// Unified OTP status view that keeps [AnimatedStatusBadge] mounted so the
/// spinning loading indicator morphs directly into either the stroke-drawn
/// green checkmark ("Verified!") or shaking red cross ("Wrong OTP!").
class _OtpStatusStep extends StatelessWidget {
  const _OtpStatusStep({
    super.key,
    required this.mode,
    required this.onTryAgain,
    this.errorMessage,
  });

  final StatusBadgeMode mode;
  final VoidCallback onTryAgain;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedStatusBadge(mode: mode, size: 104),
          const SizedBox(height: 22),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 340),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.14),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: switch (mode) {
              StatusBadgeMode.loading => Column(
                key: const ValueKey<String>('status_loading_text'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Verifying Code...',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F3D22),
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Checking your 4-digit verification code...',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF4A5550),
                      height: 1.48,
                    ),
                  ),
                ],
              ),
              StatusBadgeMode.success => Column(
                key: const ValueKey<String>('status_success_text'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Verified!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F3D22),
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your mobile number has been verified.\nRedirecting to Create New Password...',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF4A5550),
                      height: 1.48,
                    ),
                  ),
                ],
              ),
              StatusBadgeMode.error => Column(
                key: const ValueKey<String>('status_error_text'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Wrong OTP!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFFB91C1C),
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    errorMessage ??
                        'The 4-digit verification code is incorrect.\nPlease check and try again.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF4A5550),
                      height: 1.48,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextButton(
                    onPressed: onTryAgain,
                    child: Text(
                      'Try Again',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F3D22),
                      ),
                    ),
                  ),
                ],
              ),
            },
          ),
        ],
      ),
    );
  }
}

/// Crisp vector Sri Lankan flag (22x15) rendered via CustomPaint so it never
/// falls back to dotted [L][K] boxes on Windows or older Android fonts.
class _SriLankaFlag extends StatelessWidget {
  const _SriLankaFlag();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: const CustomPaint(
        size: Size(22, 15),
        painter: _SriLankaFlagPainter(),
      ),
    );
  }
}

class _SriLankaFlagPainter extends CustomPainter {
  const _SriLankaFlagPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFBE29),
    );

    const pad = 1.4;
    final innerW = w - (pad * 2);
    final innerH = h - (pad * 2);

    final stripeW = innerW * 0.14;
    canvas.drawRect(
      Rect.fromLTWH(pad, pad, stripeW, innerH),
      Paint()..color = const Color(0xFF00534E),
    );
    canvas.drawRect(
      Rect.fromLTWH(pad + stripeW, pad, stripeW, innerH),
      Paint()..color = const Color(0xFFEB7400),
    );

    final maroonX = pad + (stripeW * 2) + 1.0;
    final maroonW = (w - pad) - maroonX;
    canvas.drawRect(
      Rect.fromLTWH(maroonX, pad, maroonW, innerH),
      Paint()..color = const Color(0xFF8D153A),
    );

    final gold = Paint()..color = const Color(0xFFFFBE29);
    final cx = maroonX + (maroonW * 0.52);
    final cy = pad + (innerH * 0.52);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy),
        width: maroonW * 0.42,
        height: innerH * 0.36,
      ),
      gold,
    );
    canvas.drawCircle(
      Offset(cx - maroonW * 0.14, cy - innerH * 0.22),
      1.3,
      gold,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SendOtpButton extends StatefulWidget {
  const _SendOtpButton({
    required this.onPressed,
    this.isLoading = false,
  });

  final VoidCallback onPressed;
  final bool isLoading;

  @override
  State<_SendOtpButton> createState() => _SendOtpButtonState();
}

class _SendOtpButtonState extends State<_SendOtpButton>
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
                painter: _SendOtpButtonPainter(pressProgress: t),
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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: widget.isLoading
                            ? [
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Sending OTP...',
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
                                  'Send OTP',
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
                                  color: Color(0xFFE89A1E),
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
        );
      },
    );
  }
}

class _SendOtpButtonPainter extends CustomPainter {
  const _SendOtpButtonPainter({required this.pressProgress});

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
  bool shouldRepaint(covariant _SendOtpButtonPainter oldDelegate) {
    return oldDelegate.pressProgress != pressProgress;
  }
}
