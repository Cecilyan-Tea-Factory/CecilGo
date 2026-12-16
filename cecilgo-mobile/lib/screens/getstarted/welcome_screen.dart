import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../painters/route_background_painter_welcomescreen.dart';
import '../../theme/cecilgo_colors.dart';
import '../../widgets/cecilgo_logo_mark_welcomescreen.dart';
import '../../widgets/cecilgo_wordmark_welcomescreen.dart';
import '../../widgets/get_started_button_welcomescreen.dart';
import '../login/login_screen.dart';
import '../onboarding/feature_onboarding_screen.dart';

/// Onboarding welcome screen for CecilGo, responsive across Android and iOS
/// phone dimensions and safe areas.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    this.onGetStarted,
    this.onLoginTap,
  });

  final VoidCallback? onGetStarted;
  final VoidCallback? onLoginTap;

  void _navigateToLogin(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 480),
        reverseTransitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, _, _) => const LoginScreen(),
        transitionsBuilder: (_, animation, _, child) {
          final slideCurve = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutQuart,
            reverseCurve: Curves.easeInOutCubic,
          );
          final fadeCurve = CurvedAnimation(
            parent: animation,
            curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
            reverseCurve: const Interval(0.15, 1.0, curve: Curves.easeIn),
          );

          return FadeTransition(
            opacity: fadeCurve,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.16, 0),
                end: Offset.zero,
              ).animate(slideCurve),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.97, end: 1.0).animate(slideCurve),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  void _navigateToOnboarding(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 480),
        reverseTransitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, _, _) => const FeatureOnboardingScreen(),
        transitionsBuilder: (_, animation, _, child) {
          final slideCurve = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutQuart,
            reverseCurve: Curves.easeInOutCubic,
          );
          final fadeCurve = CurvedAnimation(
            parent: animation,
            curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
            reverseCurve: const Interval(0.15, 1.0, curve: Curves.easeIn),
          );

          return FadeTransition(
            opacity: fadeCurve,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.16, 0),
                end: Offset.zero,
              ).animate(slideCurve),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.97, end: 1.0).animate(slideCurve),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    // Scale logo and bottom foliage proportionally for compact to large phones.
    final logoWidth = (size.width * 0.36).clamp(116.0, 156.0);
    final foliageHeight = (size.height * 0.19).clamp(115.0, 165.0);
    final ctaBottomClearance =
        (foliageHeight - 10.0).clamp(105.0, 160.0) + (bottomInset * 0.35);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              CecilGoColors.mintBackgroundTop,
              CecilGoColors.mintBackgroundBottom,
            ],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Delicate sweeping Bezier logistics routes & route nodes
            const Positioned.fill(
              child: CustomPaint(
                painter: RouteBackgroundPainter(),
              ),
            ),

            // Responsive foreground content respecting top/side safe areas
            SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final useScroll = constraints.maxHeight < 520;
                  final content = SizedBox(
                    width: double.infinity,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (useScroll)
                              const SizedBox(height: 24)
                            else
                              const Spacer(flex: 2),
                            CecilGoLogoMark(width: logoWidth),
                            const SizedBox(height: 6),
                            const CecilGoWordmark(),
                            const SizedBox(height: 12),
                            Text(
                              'Industrial Tea Leaf Collection &\nFleet Logistics',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: CecilGoColors.subtitleGreen,
                                height: 1.3,
                              ),
                            ),
                            if (useScroll)
                              const SizedBox(height: 28)
                            else
                              const Spacer(flex: 3),
                            GetStartedButton(
                              onPressed: onGetStarted ??
                                  () => _navigateToOnboarding(context),
                            ),
                            const SizedBox(height: 14),
                            _LoginPrompt(
                              onTap: onLoginTap ??
                                  () => _navigateToLogin(context),
                            ),
                            SizedBox(height: ctaBottomClearance),
                          ],
                        ),
                      ),
                    ),
                  );

                  if (useScroll) {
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

            // Bottom foreground tea foliage extending behind home indicator / nav bar
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Image.asset(
                  'assets/images/tea_leaves_bottom.png',
                  width: double.infinity,
                  height: foliageHeight,
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
                  errorBuilder: (context, error, stackTrace) {
                    return SizedBox(height: foliageHeight);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginPrompt extends StatefulWidget {
  const _LoginPrompt({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_LoginPrompt> createState() => _LoginPromptState();
}

class _LoginPromptState extends State<_LoginPrompt> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: GoogleFonts.plusJakartaSans(
          color: CecilGoColors.charcoalText,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        children: [
          const TextSpan(text: 'Already registered? '),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  widget.onTap();
                },
                onHighlightChanged: (pressed) {
                  setState(() => _isPressed = pressed);
                },
                mouseCursor: SystemMouseCursors.click,
                borderRadius: BorderRadius.circular(6),
                splashColor:
                    CecilGoColors.crimsonLogin.withValues(alpha: 0.16),
                highlightColor:
                    CecilGoColors.crimsonLogin.withValues(alpha: 0.08),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 100),
                  opacity: _isPressed ? 0.65 : 1.0,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Text(
                      'Log In to CecilGo',
                      style: GoogleFonts.plusJakartaSans(
                        color: CecilGoColors.crimsonLogin,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
