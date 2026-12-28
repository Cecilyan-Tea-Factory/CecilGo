import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/cecilgo_colors.dart';
import '../../theme/cecilgo_routes.dart';
import 'animated_status_badge_login.dart';

/// Displays the processing-to-"Password Reset Successfully" bottom popup over
/// a quick, smooth dark-tinted frosted blur backdrop.
///
/// When [onExecuteReset] is provided, it executes while the loading ring is
/// visible and resolves to `true` once the user taps "Return to Login", or
/// returns the caught [Object] error if the API request fails.
Future<Object?> showPasswordResetSuccessPopup(
  BuildContext context, {
  Future<void> Function()? onExecuteReset,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
  return CecilGoRoutes.showBlurredSheet<Object>(
    context,
    barrierDismissible: false,
    barrierLabel: 'Password Reset Successfully',
    builder: (dialogContext) =>
        _PasswordResetSuccessPopup(onExecuteReset: onExecuteReset),
  );
}

class _PasswordResetSuccessPopup extends StatefulWidget {
  const _PasswordResetSuccessPopup({this.onExecuteReset});

  final Future<void> Function()? onExecuteReset;

  @override
  State<_PasswordResetSuccessPopup> createState() =>
      _PasswordResetSuccessPopupState();
}

class _PasswordResetSuccessPopupState
    extends State<_PasswordResetSuccessPopup> {
  bool _isProcessing = true;
  Timer? _processingTimer;

  @override
  void initState() {
    super.initState();
    if (widget.onExecuteReset != null) {
      _runResetTask();
    } else {
      _processingTimer = Timer(const Duration(milliseconds: 1050), () {
        if (!mounted) return;
        HapticFeedback.mediumImpact();
        setState(() => _isProcessing = false);
      });
    }
  }

  Future<void> _runResetTask() async {
    Object? caughtError;
    await Future.wait<void>([
      Future<void>.delayed(const Duration(milliseconds: 1050)),
      () async {
        try {
          await widget.onExecuteReset!();
        } catch (err) {
          caughtError = err;
        }
      }(),
    ]);

    if (!mounted) return;
    if (caughtError != null) {
      Navigator.of(context).pop(caughtError);
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _isProcessing = false);
  }

  @override
  void dispose() {
    _processingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    return Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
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
            padding: EdgeInsets.fromLTRB(24, 30, 24, 28 + bottomSafe),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Morphing Processing Ring -> Verified Checkmark Badge
                Center(
                  child: AnimatedStatusBadge(
                    mode: _isProcessing
                        ? StatusBadgeMode.loading
                        : StatusBadgeMode.success,
                    size: 112,
                    successHaloColor: const Color(0xFFF6F3E7),
                    successCircleColor: const Color(0xFF094C25),
                  ),
                ),
                const SizedBox(height: 24),

                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 360),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.10),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: _isProcessing
                      ? Column(
                          key: const ValueKey<String>('pw_reset_loading'),
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Updating Password...',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF111814),
                                height: 1.24,
                                letterSpacing: -0.35,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Text(
                                'Securing your account with your new credentials...',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF4D5C54),
                                  height: 1.45,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                        )
                      : Column(
                          key: const ValueKey<String>('pw_reset_success'),
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Password Reset\nSuccessfully',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF111814),
                                height: 1.22,
                                letterSpacing: -0.35,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Text(
                                'Your account is now secure. You can log in with your new credentials.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF4D5C54),
                                  height: 1.45,
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),

                            // Return to Login CTA Button
                            _ReturnToLoginButton(
                              onPressed: () => Navigator.of(context).pop(true),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReturnToLoginButton extends StatefulWidget {
  const _ReturnToLoginButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_ReturnToLoginButton> createState() => _ReturnToLoginButtonState();
}

class _ReturnToLoginButtonState extends State<_ReturnToLoginButton>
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
                painter: _ReturnToLoginButtonPainter(pressProgress: t),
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
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Return to Login',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              SizedBox(width: 10 + (4 * t)),
                              const Icon(
                                Icons.login_rounded,
                                color: Color(0xFFE89A1E),
                                size: 20,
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

class _ReturnToLoginButtonPainter extends CustomPainter {
  const _ReturnToLoginButtonPainter({required this.pressProgress});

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
  bool shouldRepaint(covariant _ReturnToLoginButtonPainter oldDelegate) {
    return oldDelegate.pressProgress != pressProgress;
  }
}
