import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/cecilgo_colors.dart';
import '../../theme/cecilgo_routes.dart';

/// Displays the 4-digit SMS Verification bottom popup standalone if needed.
Future<String?> showVerificationPopup(
  BuildContext context, {
  required String phoneNumber,
  VoidCallback? onEditPhone,
  ValueChanged<String>? onVerifyOtp,
  VoidCallback? onResendOtp,
  VoidCallback? onContactSupport,
}) {
  return CecilGoRoutes.showBlurredSheet<String>(
    context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss Verification',
    builder: (dialogContext) {
      final bottomInset = MediaQuery.viewInsetsOf(dialogContext).bottom;
      final bottomSafe = MediaQuery.paddingOf(dialogContext).bottom;
      return Material(
        color: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Container(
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
                padding: EdgeInsets.fromLTRB(22, 12, 22, 22 + bottomSafe),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4.5,
                        decoration: BoxDecoration(
                          color: const Color(0xFFC8D2CC),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    VerificationStepContent(
                      phoneNumber: phoneNumber,
                      onEditPhone: () {
                        Navigator.of(dialogContext).pop('edit');
                        onEditPhone?.call();
                      },
                      onVerifyOtp: (code) {
                        Navigator.of(dialogContext).pop('verified:$code');
                        onVerifyOtp?.call(code);
                      },
                      onResendOtp: onResendOtp,
                      onContactSupport: () {
                        onContactSupport?.call();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Reusable Step 2 ("Verification") content embedded inside the Forgot Password
/// bottom sheet flow (or standalone via [showVerificationPopup]).
class VerificationStepContent extends StatefulWidget {
  const VerificationStepContent({
    super.key,
    required this.phoneNumber,
    required this.onEditPhone,
    required this.onVerifyOtp,
    this.onResendOtp,
    this.onContactSupport,
    this.devOtp,
    this.externalErrorText,
  });

  final String phoneNumber;
  final VoidCallback onEditPhone;
  final ValueChanged<String> onVerifyOtp;
  final VoidCallback? onResendOtp;
  final VoidCallback? onContactSupport;

  /// Optional 4-digit OTP returned by the backend in local dev mode
  /// (`SMS_PROVIDER=console`) so it renders visibly inside the sheet.
  final String? devOtp;

  /// Optional inline status/error message (e.g., resend cooldown error).
  final String? externalErrorText;

  @override
  State<VerificationStepContent> createState() =>
      _VerificationStepContentState();
}

class _VerificationStepContentState extends State<VerificationStepContent> {
  static const int _otpLength = 4;
  static const int _resendLimitSeconds = 30;

  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  final ValueNotifier<int> _secondsRemaining = ValueNotifier<int>(
    _resendLimitSeconds,
  );
  Timer? _timer;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(_otpLength, (_) => TextEditingController());
    _focusNodes = List.generate(
      _otpLength,
      (index) => FocusNode(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace &&
              _controllers[index].text.isEmpty &&
              index > 0) {
            _controllers[index - 1].clear();
            _focusNodes[index - 1].requestFocus();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
      ),
    );
    _startResendTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _secondsRemaining.dispose();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startResendTimer() {
    _timer?.cancel();
    _secondsRemaining.value = _resendLimitSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining.value <= 1) {
        timer.cancel();
        _secondsRemaining.value = 0;
      } else {
        _secondsRemaining.value--;
      }
    });
  }

  String _formatTimer(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  String _maskPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 9) {
      final local = digits.startsWith('94') ? digits.substring(2) : digits;
      final trimmed = local.startsWith('0') ? local.substring(1) : local;
      if (trimmed.length >= 9) {
        final prefix = trimmed.substring(0, 2);
        final suffix = trimmed.substring(trimmed.length - 3);
        return '+94 $prefix *** *$suffix';
      }
    }
    return raw;
  }

  void _handleOtpChanged(int index, String value) {
    if (_errorText != null) {
      setState(() => _errorText = null);
    }

    final digits = value.replaceAll(RegExp(r'\D'), '');
    // Full OTP paste (e.g. 4 digits pasted into a box)
    if (digits.length >= _otpLength) {
      for (var i = 0; i < _otpLength; i++) {
        _controllers[i].text = digits[i];
      }
      _focusNodes[_otpLength - 1].requestFocus();
      return;
    }

    // Typing a new digit into a box that already had 1 digit: keep newest digit
    final singleDigit = digits.isEmpty ? '' : digits[digits.length - 1];
    if (_controllers[index].text != singleDigit) {
      _controllers[index].text = singleDigit;
      _controllers[index].selection = TextSelection.collapsed(
        offset: singleDigit.length,
      );
    }

    if (singleDigit.isNotEmpty && index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }
  }

  void _handleResend() {
    if (_secondsRemaining.value > 0) return;
    HapticFeedback.lightImpact();
    for (final c in _controllers) {
      c.clear();
    }
    _focusNodes.first.requestFocus();
    setState(() => _errorText = null);
    _startResendTimer();
    widget.onResendOtp?.call();
  }

  void _handleVerify() {
    final code = _controllers.map((c) => c.text.trim()).join();
    if (code.length < _otpLength) {
      final firstEmpty = _controllers.indexWhere((c) => c.text.trim().isEmpty);
      if (firstEmpty != -1) {
        _focusNodes[firstEmpty].requestFocus();
      }
      setState(() => _errorText = 'Please enter the 4-digit verification code.');
      return;
    }
    for (final node in _focusNodes) {
      node.unfocus();
    }
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
    widget.onVerifyOtp(code);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Title
        Text(
          'Verification',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0E1612),
            letterSpacing: -0.35,
          ),
        ),
        const SizedBox(height: 18),

        // Inner OTP Card
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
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
                      '2',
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
                      'Enter 4-Digit SMS Code',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F3D22),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Sent to + masked phone + pencil edit button
              Row(
                children: [
                  Flexible(
                    child: Text.rich(
                      TextSpan(
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF5A6860),
                        ),
                        children: [
                          const TextSpan(text: 'Sent to '),
                          TextSpan(
                            text: _maskPhone(widget.phoneNumber),
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF14211A),
                            ),
                          ),
                        ],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Tooltip(
                    message: 'Edit mobile number',
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        widget.onEditPhone();
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.edit_outlined,
                          size: 16,
                          color: Color(0xFF9E6B10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (widget.devOtp != null && widget.devOtp!.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5F6EA),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFB5E3C2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.sms_outlined,
                        size: 16,
                        color: Color(0xFF0F4A27),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Dev SMS Code: ${widget.devOtp}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0F4A27),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          _handleOtpChanged(0, widget.devOtp!);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF05331B),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Auto-fill',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              if (widget.externalErrorText != null &&
                  widget.externalErrorText!.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    widget.externalErrorText!,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFD92626),
                    ),
                  ),
                ),
              ],

              // 4 OTP digit boxes (isolated per-box rebuilds on focus/input)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(_otpLength, (index) {
                  return AnimatedBuilder(
                    animation: Listenable.merge([
                      _focusNodes[index],
                      _controllers[index],
                    ]),
                    builder: (context, _) {
                      final focused = _focusNodes[index].hasFocus;
                      final filled = _controllers[index].text.isNotEmpty;
                      return SizedBox(
                        width: 50,
                        height: 50,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          curve: Curves.easeOutCubic,
                          decoration: BoxDecoration(
                            color: focused
                                ? Colors.white
                                : const Color(0xFFF1F3F2),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _errorText != null
                                  ? const Color(0xFFD92626)
                                  : focused
                                      ? const Color(0xFF0F4A27)
                                      : const Color(0xFFE2E8E4),
                              width: focused ? 1.8 : 1.0,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: TextField(
                            controller: _controllers[index],
                            focusNode: _focusNodes[index],
                            keyboardType: TextInputType.number,
                            textInputAction: index < _otpLength - 1
                                ? TextInputAction.next
                                : TextInputAction.done,
                            textAlign: TextAlign.center,
                            maxLength: 4,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: (val) => _handleOtpChanged(index, val),
                            onSubmitted: (_) {
                              if (index == _otpLength - 1) {
                                _handleVerify();
                              } else {
                                _focusNodes[index + 1].requestFocus();
                              }
                            },
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0E1612),
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              border: InputBorder.none,
                              isCollapsed: true,
                              hintText: focused || filled ? '' : '•',
                              hintStyle: GoogleFonts.plusJakartaSans(
                                fontSize: 22,
                                color: const Color(0xFFB5BEB8),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),

              if (_errorText != null) ...[
                const SizedBox(height: 10),
                Text(
                  _errorText!,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFD92626),
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Resend timer & Resend Code button (only this row ticks each second)
              ValueListenableBuilder<int>(
                valueListenable: _secondsRemaining,
                builder: (context, secondsLeft, _) {
                  final canResend = secondsLeft == 0;
                  return SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.access_time_rounded,
                              size: 15,
                              color: Color(0xFF5A6860),
                            ),
                            const SizedBox(width: 6),
                            Text.rich(
                              TextSpan(
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF5A6860),
                                ),
                                children: [
                                  const TextSpan(text: 'Resend in '),
                                  TextSpan(
                                    text: _formatTimer(secondsLeft),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF14211A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: canResend ? _handleResend : null,
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            child: Text(
                              'Resend Code',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: canResend
                                    ? const Color(0xFFE5194B)
                                    : const Color(0xFFB5C0B9),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Verify & Reset Password button
        _VerifyResetButton(onPressed: _handleVerify),
        const SizedBox(height: 16),

        // Bottom support link
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Having trouble with SMS? ',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6B756F),
              ),
            ),
            InkWell(
              onTap: widget.onContactSupport,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 2,
                  vertical: 2,
                ),
                child: Text(
                  'Contact Factory Support',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFD48806),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _VerifyResetButton extends StatefulWidget {
  const _VerifyResetButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_VerifyResetButton> createState() => _VerifyResetButtonState();
}

class _VerifyResetButtonState extends State<_VerifyResetButton>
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
                painter: _VerifyButtonPainter(pressProgress: t),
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
                    splashColor:
                        CecilGoColors.buttonBorderGold.withValues(alpha: 0.28),
                    highlightColor:
                        CecilGoColors.buttonHighlight.withValues(alpha: 0.35),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.lock_reset_rounded,
                                color: Color(0xFFE89A1E),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Verify & Reset Password',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.2,
                                ),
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

class _VerifyButtonPainter extends CustomPainter {
  const _VerifyButtonPainter({required this.pressProgress});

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
  bool shouldRepaint(covariant _VerifyButtonPainter oldDelegate) {
    return oldDelegate.pressProgress != pressProgress;
  }
}
