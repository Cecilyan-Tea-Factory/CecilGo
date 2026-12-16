import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../widgets/onboarding/instant_notify_card_onboarding.dart';
import '../../widgets/onboarding/live_location_card_onboarding.dart';
import '../../widgets/onboarding/page_indicator_onboarding.dart';
import '../../widgets/onboarding/route_playback_card_onboarding.dart';
import '../../widgets/onboarding/wordmark_onboarding.dart';
import '../role/welcome_role_screen.dart';

/// 3-screen horizontal onboarding feature flow for CecilGo (01 -> 02 -> 03).
class FeatureOnboardingScreen extends StatefulWidget {
  const FeatureOnboardingScreen({
    super.key,
    this.onChooseDestiny,
  });

  /// Callback invoked when the user taps "Choose your Destiny" on Screen 03.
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
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void _handleChooseDestiny(BuildContext context) {
    HapticFeedback.lightImpact();
    if (widget.onChooseDestiny != null) {
      widget.onChooseDestiny!();
      return;
    }
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 480),
        reverseTransitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, _, _) => const WelcomeRoleScreen(),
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
    final pages = [
      // Feature Screen 01 — Live Location Tracking
      _OnboardingPageLayout(
        pageIndex: 0,
        card: const LiveLocationCard(),
        title: 'Live Location Tracking',
        body:
            'Monitor your active fleet and parcels in real-time with centimeter-accurate GPS updates, live driver status, and dynamic route ETAs.',
        onDotTap: _animateToPage,
      ),
      // Feature Screen 02 — Route Playback History
      _OnboardingPageLayout(
        pageIndex: 1,
        card: const RoutePlaybackCard(),
        title: 'Route Playback History',
        body:
            'Review historical driver trips and route logs step-by-step. Analyze idle times, route deviations, and optimize dispatch efficiency.',
        onDotTap: _animateToPage,
      ),
      // Feature Screen 03 — Instant Notify Service
      _OnboardingPageLayout(
        pageIndex: 2,
        card: const InstantNotifyCard(),
        title: 'Instant Notify Service',
        body:
            'Stay ahead of every delivery milestone with instant push notifications, geofence alerts, and real-time status triggers sent directly to your device.',
        onDotTap: _animateToPage,
        bottomAction: _ChooseDestinyButton(
          onPressed: () => _handleChooseDestiny(context),
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFEEF8F0),
      body: SafeArea(
        child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 24, 6),
                      child: Row(
                        children: [
                          _BackToWelcomeButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                          const SizedBox(width: 12),
                          const OnboardingWordmark(),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ScrollConfiguration(
                        behavior: const _OnboardingScrollBehavior(),
                        child: PageView.builder(
                          controller: _pageController,
                          scrollDirection: Axis.horizontal,
                          itemCount: pages.length,
                          physics: const _SnappyPageScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          onPageChanged: (index) {
                            HapticFeedback.selectionClick();
                            setState(() => _currentPage = index);
                          },
                          itemBuilder: (context, index) {
                          return AnimatedBuilder(
                            animation: _pageController,
                            child: pages[index],
                            builder: (context, child) {
                              double page = _currentPage.toDouble();
                              if (_pageController.hasClients &&
                                  _pageController.position.haveDimensions) {
                                page = _pageController.page ?? page;
                              }
                              final delta = (page - index).abs().clamp(0.0, 1.0);
                              final scale = 1.0 - (delta * 0.06);
                              final opacity = 1.0 - (delta * 0.30);

                              return Opacity(
                                opacity: opacity,
                                child: Transform.scale(
                                  scale: scale,
                                  child: child,
                                ),
                              );
                            },
                          );
                        },
                        ),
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
              splashFactory: InkSparkle.splashFactory,
              splashColor: const Color(0xFF0F3D22).withValues(alpha: 0.16),
              highlightColor: const Color(0xFF0F3D22).withValues(alpha: 0.08),
              onTapDown: (_) => _controller.forward(),
              onTapUp: (_) => _controller.reverse(),
              onTapCancel: () => _controller.reverse(),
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
    required this.pageIndex,
    required this.card,
    required this.title,
    required this.body,
    this.onDotTap,
    this.bottomAction,
  });

  final int pageIndex;
  final Widget card;
  final String title;
  final String body;
  final ValueChanged<int>? onDotTap;
  final Widget? bottomAction;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        final hasCta = bottomAction != null;
        final cardHeight = hasCta
            ? (h * 0.42).clamp(220.0, 330.0)
            : (h * 0.47).clamp(240.0, 380.0);
        final isCompact = h < 540;

        final pageContent = Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: isCompact ? 8 : 16),
              SizedBox(
                width: double.infinity,
                height: cardHeight,
                child: card,
              ),
              if (isCompact)
                const SizedBox(height: 16)
              else
                const Spacer(flex: 2),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: isCompact ? 21 : 23,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF111814),
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  body,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: isCompact ? 13 : 13.8,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF4A5550),
                    height: 1.48,
                  ),
                ),
              ),
              if (isCompact)
                const SizedBox(height: 16)
              else
                const Spacer(flex: 2),
              OnboardingPageIndicator(
                currentIndex: pageIndex,
                onDotTap: onDotTap,
              ),
              if (hasCta) ...[
                SizedBox(height: isCompact ? 14 : 20),
                bottomAction!,
              ],
              SizedBox(height: isCompact ? 16 : 24),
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

class _ChooseDestinyButton extends StatefulWidget {
  const _ChooseDestinyButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_ChooseDestinyButton> createState() => _ChooseDestinyButtonState();
}

class _ChooseDestinyButtonState extends State<_ChooseDestinyButton>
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
        final bgColor = Color.lerp(
          const Color(0xFF05331B),
          const Color(0xFF0C4D2B),
          t,
        )!;

        return Transform.scale(
          scale: _scale.value,
          child: Container(
            width: double.infinity,
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF05331B).withValues(
                    alpha: 0.22 + (0.12 * t),
                  ),
                  blurRadius: 16 - (7 * t),
                  offset: Offset(0, 6 - (3 * t)),
                ),
              ],
            ),
            child: Material(
              color: bgColor,
              borderRadius: BorderRadius.circular(28),
              child: InkWell(
                onTapDown: (_) => _controller.forward(),
                onTapUp: (_) => _controller.reverse(),
                onTapCancel: () => _controller.reverse(),
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.onPressed();
                },
                borderRadius: BorderRadius.circular(28),
                splashFactory: InkSparkle.splashFactory,
                splashColor: Colors.white.withValues(alpha: 0.18),
                highlightColor: Colors.white.withValues(alpha: 0.08),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Choose your Destiny',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 16.5,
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
        );
      },
    );
  }
}
