import 'dart:ui';

import 'package:flutter/material.dart';

/// Shared page route transitions and frosted-blur bottom sheet helper for
/// smooth, jank-free navigation across Android and iOS.
abstract final class CecilGoRoutes {
  static Route<T> slideFade<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, secondaryAnimation, child) {
        final slideCurve = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final fadeCurve = CurvedAnimation(
          parent: animation,
          curve: const Interval(0.0, 0.78, curve: Curves.easeOut),
          reverseCurve: const Interval(0.18, 1.0, curve: Curves.easeIn),
        );
        final exitParallax = CurvedAnimation(
          parent: secondaryAnimation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );

        return SlideTransition(
          position: Tween<Offset>(
            begin: Offset.zero,
            end: const Offset(-0.06, 0),
          ).animate(exitParallax),
          child: FadeTransition(
            opacity: fadeCurve,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.10, 0),
                end: Offset.zero,
              ).animate(slideCurve),
              child: RepaintBoundary(child: child),
            ),
          ),
        );
      },
    );
  }

  /// Presents a bottom sheet over a quick, smooth dark-tinted frosted blur backdrop.
  static Future<T?> showBlurredSheet<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    String barrierLabel = 'Dismiss',
    bool barrierDismissible = true,
    bool useRootNavigator = true,
  }) {
    return showGeneralDialog<T>(
      context: context,
      useRootNavigator: useRootNavigator,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: const Color(0x6B07180E),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (dialogContext, _, _) => builder(dialogContext),
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );

        return Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: curved,
                  builder: (context, _) {
                    final sigma = 5.5 * curved.value;
                    if (sigma < 0.08) return const SizedBox.expand();
                    return BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                      child: const SizedBox.expand(),
                    );
                  },
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(curved),
                child: RepaintBoundary(child: child),
              ),
            ),
          ],
        );
      },
    );
  }
}
