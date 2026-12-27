import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/cecilgo_routes.dart';
import '../../../widgets/onboarding/background_painter_onboarding.dart';
import '../../../widgets/onboarding/instant_notify_card_onboarding.dart';
import '../../../widgets/onboarding/live_location_card_onboarding.dart';
import '../../../widgets/onboarding/page_indicator_onboarding.dart';
import '../../../widgets/onboarding/route_playback_card_onboarding.dart';
import '../../../widgets/onboarding/wordmark_onboarding.dart';
import '../role/welcome_role_screen.dart';

/// 3-screen horizontal onboarding feature flow for CecilGo (01 -> 02 -> 03).
class FeatureOnboardingScreen extends StatefulWidget {
  const FeatureOnboardingScreen({
    super.key,
    this.onChooseDestiny,
  });

  /// Callback invoked when the user completes onboarding or taps Skip.
  final VoidCallback? onChooseDestiny;

  @override
  State<FeatureOnboardingScreen> createState() =>
      _FeatureOnboardingScreenState();
}

class _FeatureOnboardingScreenState extends State<FeatureOnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _animateToPage(int index) {
    HapticFeedback.selectionClick();
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  void _handleSelectRole(BuildContext context) {
    HapticFeedback.lightImpact();
    if (widget.onChooseDestiny != null) {
      widget.onChooseDestiny!();
      return;
    }
    Navigator.of(context).push(
      CecilGoRoutes.slideFade(const WelcomeRoleScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final uniformCardHeight = (screenHeight * 0.43).clamp(210.0, 340.0);

    final pages = [
      // Feature Screen 01 — Live Location Tracking
      _OnboardingPageLayout(
        cardHeight: uniformCardHeight,
        card: TickerMode(
          enabled: _currentPage == 0,
          child: const LiveLocationCard(),
        ),
        title: 'Live Location Tracking',
        body:
            'Monitor your active tea collection fleet in real time with accurate GPS updates, live driver status, and dynamic route ETAs.',
      ),
      // Feature Screen 02 — Route Playback History
      _OnboardingPageLayout(
        cardHeight: uniformCardHeight,
        card: const RoutePlaybackCard(),
        title: 'Route Playback History',
        body:
            'Review historical driver trips and collection logs step-by-step. Analyze idle times, route deviations, and optimize dispatch efficiency.',
      ),
      // Feature Screen 03 — Real-Time Alerts
      _OnboardingPageLayout(
        cardHeight: uniformCardHeight,
        card: const InstantNotifyCard(),
        title: 'Real-Time Alerts',
        body:
            'Stay ahead of every collection milestone with instant push notifications, geofence alerts, and live weighbridge updates.',
      ),
    ];

    final isLastPage = _currentPage == pages.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFFEEF8F0),
      body: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: OnboardingBackgroundPainter(),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Fixed Top Bar: Back + Wordmark + Subtle Skip (hidden on Screen 3)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
                      child: Row(
                        children: [
                          _BackToWelcomeButton(
                            onPressed: () => Navigator.of(context)
                                .popUntil((route) => route.isFirst),
                          ),
                          const SizedBox(width: 12),
                          const OnboardingWordmark(),
                          const Spacer(),
                          IgnorePointer(
                            ignoring: isLastPage,
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 200),
                              opacity: isLastPage ? 0.0 : 1.0,
                              child: TextButton(
                                onPressed: () => _handleSelectRole(context),
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFF0F3D22),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  minimumSize: const Size(48, 36),
                                ),
                                child: Text(
                                  'Skip',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF3E5A49),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Horizontal PageView
                    Expanded(
                      child: ScrollConfiguration(
                        behavior: const _OnboardingScrollBehavior(),
                        child: PageView.builder(
                          controller: _pageController,
                          scrollDirection: Axis.horizontal,
                          allowImplicitScrolling: true,
                          itemCount: pages.length,
                          physics: const _SnappyPageScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          onPageChanged: (index) {
                            HapticFeedback.selectionClick();
                            setState(() => _currentPage = index);
                          },
                          itemBuilder: (context, index) {
                            return RepaintBoundary(
                              child: AnimatedBuilder(
                                animation: _pageController,
                                child: pages[index],
                                builder: (context, child) {
                                  double page = _currentPage.toDouble();
                                  if (_pageController.hasClients &&
                                      _pageController.position.haveDimensions) {
                                    page = _pageController.page ?? page;
                                  }
                                  final delta =
                                      (page - index).abs().clamp(0.0, 1.0);
                                  final scale = 1.0 - (delta * 0.045);

                                  return Transform.scale(
                                    scale: scale,
                                    child: child,
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    // Pinned Pagination Dots (never shift vertically while swiping)
                    Center(
                      child: OnboardingPageIndicator(
                        currentIndex: _currentPage,
                        onDotTap: _animateToPage,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Fixed-Height Bottom CTA Slot across all 3 screens
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
                      child: SizedBox(
                        height: 48,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 240),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: isLastPage
                              ? _OnboardingPrimaryCtaButton(
                                  key: const ValueKey<String>('select_role_cta'),
                                  label: 'Select Your Role',
                                  filled: true,
                                  onPressed: () => _handleSelectRole(context),
                                )
                              : _OnboardingPrimaryCtaButton(
                                  key: const ValueKey<String>('next_cta'),
                                  label: 'Next',
                                  filled: false,
                                  onPressed: () =>
                                      _animateToPage(_currentPage + 1),
                                ),
                        ),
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

class _OnboardingScrollBehavior extends MaterialScrollBehavior {
  const _OnboardingScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class _SnappyPageScrollPhysics extends PageScrollPhysics {
  const _SnappyPageScrollPhysics({super.parent});

  @override
  _SnappyPageScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return _SnappyPageScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  SpringDescription get spring => SpringDescription.withDampingRatio(
        mass: 0.75,
        stiffness: 190.0,
        ratio: 1.05,
      );
}

class _BackToWelcomeButton extends StatefulWidget {
  const _BackToWelcomeButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_BackToWelcomeButton> createState() => _BackToWelcomeButtonState();
}

class _BackToWelcomeButtonState extends State<_BackToWelcomeButton>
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
            color: Colors.white.withValues(alpha: 0.90),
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

class _OnboardingPageLayout extends StatelessWidget {
  const _OnboardingPageLayout({
    required this.cardHeight,
    required this.card,
    required this.title,
    required this.body,
  });

  final double cardHeight;
  final Widget card;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        final clampedCardHeight = cardHeight.clamp(185.0, h * 0.55);
        final isCompact = h < 470;

        final pageContent = Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: isCompact ? 6 : 12),
              SizedBox(
                width: double.infinity,
                height: clampedCardHeight,
                child: card,
              ),
              if (isCompact)
                const SizedBox(height: 14)
              else
                const Spacer(flex: 2),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: isCompact ? 20 : 22,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF111814),
                  letterSpacing: -0.35,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  body,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: isCompact ? 13 : 13.5,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF4A5550),
                    height: 1.45,
                  ),
                ),
              ),
              if (isCompact)
                const SizedBox(height: 10)
              else
                const Spacer(flex: 2),
            ],
          ),
        );

        if (isCompact) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: pageContent,
          );
        }

        return SizedBox(
          width: constraints.maxWidth,
          height: h,
          child: pageContent,
        );
      },
    );
  }
}

class _OnboardingPrimaryCtaButton extends StatefulWidget {
  const _OnboardingPrimaryCtaButton({
    super.key,
    required this.label,
    required this.filled,
    required this.onPressed,
  });

  final String label;
  final bool filled;
  final VoidCallback onPressed;

  @override
  State<_OnboardingPrimaryCtaButton> createState() =>
      _OnboardingPrimaryCtaButtonState();
}

class _OnboardingPrimaryCtaButtonState
    extends State<_OnboardingPrimaryCtaButton>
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
      builder: (context, child) {
        final t = _pressProgress.value;
        final bgColor = widget.filled
            ? Color.lerp(
                const Color(0xFF05331B),
                const Color(0xFF0C4D2B),
                t,
              )!
            : Color.lerp(
                Colors.white,
                const Color(0xFFE7F5EC),
                t,
              )!;
        final fgColor =
            widget.filled ? Colors.white : const Color(0xFF0F3D22);

        return Transform.scale(
          scale: _scale.value,
          child: Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: widget.filled
                  ? null
                  : Border.all(
                      color: const Color(0xFFBBD8C5),
                      width: 1.2,
                    ),
              boxShadow: [
                BoxShadow(
                  color: widget.filled
                      ? const Color(0xFF05331B).withValues(
                          alpha: 0.22 + (0.12 * t),
                        )
                      : const Color(0x100E3B20),
                  blurRadius: widget.filled ? 16 - (7 * t) : 10,
                  offset: Offset(0, widget.filled ? 6 - (3 * t) : 3),
                ),
              ],
            ),
            child: Material(
              color: bgColor,
              borderRadius: BorderRadius.circular(24),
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
                borderRadius: BorderRadius.circular(24),
                splashFactory: InkRipple.splashFactory,
                splashColor: fgColor.withValues(alpha: 0.16),
                highlightColor: fgColor.withValues(alpha: 0.08),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            widget.label,
                            style: GoogleFonts.plusJakartaSans(
                              color: fgColor,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                            ),
                          ),
                          SizedBox(width: 8 + (4 * t)),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: fgColor,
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
