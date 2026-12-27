import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../painters/route_background_painter_welcomescreen.dart';
import '../../../theme/cecilgo_colors.dart';
import '../../../theme/cecilgo_routes.dart';
import '../../../widgets/cecilgo_logo_mark_welcomescreen.dart';
import '../../../widgets/cecilgo_wordmark_welcomescreen.dart';
import '../../../widgets/get_started_button_welcomescreen.dart';
import '../login/login_screen.dart';
import '../onboarding/feature_onboarding_screen.dart';

/// Onboarding welcome screen for CecilGo, responsive across Android and iOS
/// phone dimensions and safe areas.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    this.onGetStarted,
    this.onLoginTap,
  });

  final VoidCallback? onGetStarted;
  final VoidCallback? onLoginTap;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  bool _precached = false;
  final Matrix4 _logoMatrix = Matrix4.identity();

  late final AnimationController _splashController;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoSpinY;
  late final Animation<double> _wordmarkOpacity;
  late final Animation<Offset> _wordmarkSlide;
  late final Animation<double> _subtitleOpacity;
  late final Animation<Offset> _subtitleSlide;
  late final Animation<double> _routeDrawProgress;
  late final Animation<double> _foliageOpacity;
  late final Animation<Offset> _foliageSlide;
  late final Animation<double> _leavesDriftProgress;
  late final Animation<double> _ctaOpacity;
  late final Animation<double> _ctaScaleX;
  late final Animation<double> _loginRevealProgress;

  @override
  void initState() {
    super.initState();
    _splashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..forward();

    // 1. Logo pin 3D coin flip (12 smooth, unhurried flips ending right as the splash finishes)
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.04, 0.16, curve: Curves.easeOut),
      ),
    );
    _logoScale = Tween<double>(begin: 0.76, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.04, 0.42, curve: Curves.easeOutCubic),
      ),
    );
    _logoSpinY = Tween<double>(begin: 0.0, end: math.pi * 24).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.04, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    // 2. "CecilGo" wordmark fades in softly under the pin
    _wordmarkOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.30, 0.46, curve: Curves.easeOut),
      ),
    );
    _wordmarkSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.30, 0.48, curve: Curves.easeOutCubic),
      ),
    );

    // 3. Subtitle fades in smoothly
    _subtitleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.40, 0.55, curve: Curves.easeOut),
      ),
    );
    _subtitleSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.40, 0.56, curve: Curves.easeOutCubic),
      ),
    );

    // 4. Bezier routes progressively draw in + bottom tea foliage rises + floating leaves drift
    _routeDrawProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.48, 0.78, curve: Curves.easeOutCubic),
      ),
    );
    _foliageOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.50, 0.72, curve: Curves.easeOut),
      ),
    );
    _foliageSlide = Tween<Offset>(
      begin: const Offset(0, 0.42),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.50, 0.78, curve: Curves.easeOutCubic),
      ),
    );
    _leavesDriftProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.56, 0.96, curve: Curves.easeOut),
      ),
    );

    // 5. "Get Started" pill expands smoothly + Login prompt sweeps left-to-right
    _ctaOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.75, 0.90, curve: Curves.easeOut),
      ),
    );
    _ctaScaleX = Tween<double>(begin: 0.62, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.75, 0.94, curve: Curves.easeOutCubic),
      ),
    );
    _loginRevealProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.83, 1.0, curve: Curves.easeOutCubic),
      ),
    );
  }

  @override
  void dispose() {
    _splashController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      RouteBackgroundPainter.prewarm(MediaQuery.sizeOf(context));
      precacheImage(
        const AssetImage('assets/images/cecilgo_logo.png'),
        context,
      );
      precacheImage(
        const AssetImage('assets/images/tea_leaves_bottom.png'),
        context,
      );
    }
  }

  void _navigateToLogin(BuildContext context) {
    Navigator.of(context).push(
      CecilGoRoutes.slideFade(const LoginScreen()),
    );
  }

  void _navigateToOnboarding(BuildContext context) {
    Navigator.of(context).push(
      CecilGoRoutes.slideFade(const FeatureOnboardingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    // Scale logo and bottom foliage proportionally for compact to large phones.
    // tea_leaves_bottom.png has a 360:146 aspect ratio; match its full width
    // height so no leaf tips are cropped on any viewport.
    final logoWidth = (size.width * 0.31).clamp(102.0, 134.0);
    final foliageHeight = size.width * (146.0 / 360.0);
    final ctaBottomClearance =
        (foliageHeight - 8.0).clamp(110.0, 175.0) + (bottomInset * 0.25);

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
            // Progressively drawn sweeping Bezier logistics routes & route nodes
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _routeDrawProgress,
                    builder: (context, _) {
                      final progress = _routeDrawProgress.value;
                      return CustomPaint(
                        isComplex: true,
                        willChange: progress > 0.001 && progress < 0.999,
                        painter: RouteBackgroundPainter(drawProgress: progress),
                      );
                    },
                  ),
                ),
              ),
            ),

            // Delicate floating tea leaves drifting gently as the foliage rises
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _leavesDriftProgress,
                    builder: (context, _) {
                      final t = _leavesDriftProgress.value;
                      if (t <= 0.001 || t >= 0.999) {
                        return const SizedBox.shrink();
                      }
                      return CustomPaint(
                        willChange: true,
                        painter: _FloatingTeaLeavesPainter(progress: t),
                      );
                    },
                  ),
                ),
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

                            // Logo pin 3D coin flip (reuses Matrix4 & skips transform once done)
                            FadeTransition(
                              opacity: _logoOpacity,
                              child: AnimatedBuilder(
                                animation: Listenable.merge([
                                  _logoSpinY,
                                  _logoScale,
                                ]),
                                child: RepaintBoundary(
                                  child: CecilGoLogoMark(width: logoWidth),
                                ),
                                builder: (context, child) {
                                  final angleY = _logoSpinY.value;
                                  final scale = _logoScale.value;
                                  if (_logoSpinY.isCompleted &&
                                      _logoScale.isCompleted) {
                                    return child!;
                                  }
                                  _logoMatrix
                                    ..setIdentity()
                                    ..setEntry(3, 2, 0.0014)
                                    ..rotateY(angleY)
                                    ..scaleByDouble(scale, scale, 1.0, 1.0);
                                  return Transform(
                                    alignment: Alignment.center,
                                    transform: _logoMatrix,
                                    child: child,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Soft wordmark reveal
                            FadeTransition(
                              opacity: _wordmarkOpacity,
                              child: SlideTransition(
                                position: _wordmarkSlide,
                                child: const RepaintBoundary(
                                  child: CecilGoWordmark(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Soft subtitle reveal
                            FadeTransition(
                              opacity: _subtitleOpacity,
                              child: SlideTransition(
                                position: _subtitleSlide,
                                child: Text(
                                  'Industrial Tea Leaf Collection &\nFleet Logistics',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    color: CecilGoColors.subtitleGreen,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ),
                            if (useScroll)
                              const SizedBox(height: 28)
                            else
                              const Spacer(flex: 3),

                            // Smooth pill expansion for "Get Started"
                            AnimatedBuilder(
                              animation: _ctaOpacity,
                              child: AnimatedBuilder(
                                animation: _ctaScaleX,
                                child: RepaintBoundary(
                                  child: GetStartedButton(
                                    onPressed: widget.onGetStarted ??
                                        () => _navigateToOnboarding(context),
                                  ),
                                ),
                                builder: (context, child) {
                                  final sx = _ctaScaleX.value;
                                  if (sx >= 0.999) return child!;
                                  return Transform.scale(
                                    scaleX: sx,
                                    scaleY: 0.92 + (0.08 * sx),
                                    child: child,
                                  );
                                },
                              ),
                              builder: (context, child) {
                                final op = _ctaOpacity.value;
                                return IgnorePointer(
                                  ignoring: op < 0.2,
                                  child: Opacity(opacity: op, child: child),
                                );
                              },
                            ),
                            const SizedBox(height: 14),

                            // Left-to-right GPU clip sweep (zero relayout per frame)
                            AnimatedBuilder(
                              animation: _loginRevealProgress,
                              child: RepaintBoundary(
                                child: _LoginPrompt(
                                  onTap: widget.onLoginTap ??
                                      () => _navigateToLogin(context),
                                ),
                              ),
                              builder: (context, child) {
                                final p = _loginRevealProgress.value;
                                if (p >= 0.999) return child!;
                                return IgnorePointer(
                                  ignoring: p < 0.2,
                                  child: Opacity(
                                    opacity: p.clamp(0.0, 1.0),
                                    child: ClipRect(
                                      clipper: _HorizontalRevealClipper(p),
                                      child: child,
                                    ),
                                  ),
                                );
                              },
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

            // Bottom foreground tea foliage rising smoothly
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: FadeTransition(
                  opacity: _foliageOpacity,
                  child: SlideTransition(
                    position: _foliageSlide,
                    child: RepaintBoundary(
                      child: Image.asset(
                        'assets/images/tea_leaves_bottom.png',
                        width: double.infinity,
                        gaplessPlayback: true,
                        filterQuality: FilterQuality.high,
                        fit: BoxFit.fitWidth,
                        alignment: Alignment.bottomCenter,
                        errorBuilder: (context, error, stackTrace) {
                          return SizedBox(height: foliageHeight);
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// GPU-composited horizontal reveal clipper that avoids layout passes per frame.
class _HorizontalRevealClipper extends CustomClipper<Rect> {
  const _HorizontalRevealClipper(this.progress);

  final double progress;

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(
      0,
      0,
      size.width * progress.clamp(0.0, 1.0),
      size.height,
    );
  }

  @override
  bool shouldReclip(covariant _HorizontalRevealClipper oldClipper) {
    return oldClipper.progress != progress;
  }
}

/// Paints 20 staggered green tea leaves rising and fluttering gently from the
/// bottom foliage across the canvas using a prebuilt unit [Path] for zero
/// per-frame path allocations.
class _FloatingTeaLeavesPainter extends CustomPainter {
  const _FloatingTeaLeavesPainter({required this.progress});

  final double progress;

  static final Path _unitLeafPath = Path()
    ..moveTo(-1.0, 0.0)
    ..quadraticBezierTo(0.0, -0.62, 1.0, 0.0)
    ..quadraticBezierTo(0.0, 0.62, -1.0, 0.0)
    ..close();

  static final Paint _leafPaint = Paint()..style = PaintingStyle.fill;
  static final Paint _veinPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.11
    ..strokeCap = StrokeCap.round;

  static const List<Color> _palette = [
    CecilGoColors.leafGreen,
    Color(0xFF68B84E),
    Color(0xFF3E8C32),
  ];

  static const List<
      ({
        double x,
        double y,
        double dx,
        double dy,
        double size,
        double angle,
        double delay,
        int tone,
      })> _leaves = [
    (x: 0.08, y: 0.88, dx: 0.05, dy: -0.34, size: 11.5, angle: -0.45, delay: 0.00, tone: 0),
    (x: 0.15, y: 0.82, dx: 0.03, dy: -0.28, size: 8.5, angle: 0.35, delay: 0.06, tone: 1),
    (x: 0.22, y: 0.74, dx: 0.06, dy: -0.24, size: 12.0, angle: -0.55, delay: 0.02, tone: 0),
    (x: 0.29, y: 0.89, dx: -0.03, dy: -0.36, size: 9.5, angle: 0.65, delay: 0.10, tone: 2),
    (x: 0.36, y: 0.70, dx: 0.04, dy: -0.22, size: 8.0, angle: 0.25, delay: 0.05, tone: 1),
    (x: 0.43, y: 0.86, dx: 0.03, dy: -0.32, size: 10.5, angle: -0.30, delay: 0.14, tone: 0),
    (x: 0.49, y: 0.78, dx: -0.02, dy: -0.26, size: 7.5, angle: 0.70, delay: 0.08, tone: 2),
    (x: 0.56, y: 0.90, dx: 0.05, dy: -0.35, size: 11.0, angle: -0.20, delay: 0.12, tone: 1),
    (x: 0.62, y: 0.73, dx: 0.05, dy: -0.24, size: 9.5, angle: 0.20, delay: 0.03, tone: 0),
    (x: 0.69, y: 0.85, dx: -0.04, dy: -0.31, size: 12.5, angle: -0.60, delay: 0.16, tone: 2),
    (x: 0.76, y: 0.72, dx: -0.03, dy: -0.25, size: 10.5, angle: -0.35, delay: 0.04, tone: 0),
    (x: 0.83, y: 0.88, dx: -0.05, dy: -0.33, size: 9.0, angle: 0.45, delay: 0.11, tone: 1),
    (x: 0.91, y: 0.81, dx: -0.04, dy: -0.29, size: 11.5, angle: -0.50, delay: 0.07, tone: 2),
    (x: 0.12, y: 0.67, dx: 0.04, dy: -0.20, size: 7.0, angle: 0.50, delay: 0.18, tone: 1),
    (x: 0.26, y: 0.63, dx: 0.03, dy: -0.18, size: 8.5, angle: -0.40, delay: 0.20, tone: 0),
    (x: 0.40, y: 0.66, dx: -0.02, dy: -0.21, size: 7.5, angle: 0.30, delay: 0.22, tone: 2),
    (x: 0.54, y: 0.64, dx: 0.03, dy: -0.19, size: 9.0, angle: -0.25, delay: 0.19, tone: 1),
    (x: 0.67, y: 0.65, dx: 0.04, dy: -0.20, size: 7.0, angle: 0.55, delay: 0.24, tone: 0),
    (x: 0.80, y: 0.63, dx: -0.03, dy: -0.18, size: 8.5, angle: -0.45, delay: 0.21, tone: 1),
    (x: 0.90, y: 0.68, dx: -0.05, dy: -0.22, size: 8.0, angle: 0.35, delay: 0.25, tone: 0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    for (var i = 0; i < _leaves.length; i++) {
      final leaf = _leaves[i];
      final local = ((progress - leaf.delay) / (1.0 - leaf.delay)).clamp(0.0, 1.0);
      if (local <= 0.005 || local >= 0.995) continue;

      // Smooth fade-in then graceful fade-out
      final opacity = local < 0.20
          ? (local / 0.20)
          : local > 0.68
              ? ((1.0 - local) / 0.32).clamp(0.0, 1.0)
              : 1.0;
      if (opacity <= 0.01) continue;

      final sway = math.sin((local * math.pi * 2.5) + i) * 8.0;
      final cx = (w * (leaf.x + (leaf.dx * local))) + sway;
      final cy = h * (leaf.y + (leaf.dy * local));
      final rot = leaf.angle + (math.sin((local * math.pi * 1.5) + i) * 0.48);

      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(rot);
      canvas.scale(leaf.size);

      _leafPaint.color = _palette[leaf.tone].withAlpha((0.82 * opacity * 255).round());
      canvas.drawPath(_unitLeafPath, _leafPaint);

      _veinPaint.color = Color.fromARGB((0.28 * opacity * 255).round(), 255, 255, 255);
      canvas.drawLine(const Offset(-0.72, 0.0), const Offset(0.72, 0.0), _veinPaint);

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _FloatingTeaLeavesPainter oldDelegate) {
    return oldDelegate.progress != progress;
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
    return Material(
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
        borderRadius: BorderRadius.circular(10),
        splashColor: CecilGoColors.crimsonLogin.withValues(alpha: 0.16),
        highlightColor: CecilGoColors.crimsonLogin.withValues(alpha: 0.08),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 100),
          opacity: _isPressed ? 0.65 : 1.0,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Already registered? ',
                  style: GoogleFonts.plusJakartaSans(
                    color: CecilGoColors.charcoalText,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Log In to CecilGo',
                  style: GoogleFonts.plusJakartaSans(
                    color: CecilGoColors.crimsonLogin,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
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
