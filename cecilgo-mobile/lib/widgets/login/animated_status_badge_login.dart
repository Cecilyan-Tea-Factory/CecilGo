import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

/// Visual state for [AnimatedStatusBadge].
enum StatusBadgeMode { loading, success, error }

/// Smooth animated circular badge supporting a continuous morph:
/// - [StatusBadgeMode.loading]: softly pulsing halo + breathing rotating progress ring
/// - [StatusBadgeMode.success]: seamless fill morph into emerald circle with stroke-drawn checkmark
/// - [StatusBadgeMode.error]: seamless fill morph into crimson circle with subtle damped shake & stroke-drawn X
class AnimatedStatusBadge extends StatefulWidget {
  const AnimatedStatusBadge({
    super.key,
    required this.mode,
    this.size = 104,
    this.successHaloColor = const Color(0xFFD6F5DF),
    this.successCircleColor = const Color(0xFF157A3D),
  });

  final StatusBadgeMode mode;
  final double size;
  final Color successHaloColor;
  final Color successCircleColor;

  @override
  State<AnimatedStatusBadge> createState() => _AnimatedStatusBadgeState();
}

class _AnimatedStatusBadgeState extends State<AnimatedStatusBadge>
    with TickerProviderStateMixin {
  late final AnimationController _enterController;
  late final AnimationController _spinController;
  late final AnimationController _resultController;

  @override
  void initState() {
    super.initState();
    _enterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..forward();

    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    );

    _resultController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );

    if (widget.mode == StatusBadgeMode.loading) {
      _spinController.repeat();
    } else {
      _resultController.forward();
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedStatusBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mode != widget.mode) {
      if (widget.mode == StatusBadgeMode.loading) {
        _resultController.reset();
        _spinController.repeat();
      } else {
        // Keep spinner turning gently while it fades out during the first 30%
        // of the morph, then stop it cleanly once hidden.
        _resultController
          ..reset()
          ..forward().whenComplete(() {
            if (mounted && widget.mode != StatusBadgeMode.loading) {
              _spinController.stop();
            }
          });
      }
    }
  }

  @override
  void dispose() {
    _enterController.dispose();
    _spinController.dispose();
    _resultController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final outerSize = widget.size;
    final innerSize = outerSize * 0.71;
    final isLoading = widget.mode == StatusBadgeMode.loading;
    final isSuccess = widget.mode == StatusBadgeMode.success;
    final targetHaloColor = isLoading || isSuccess
        ? widget.successHaloColor
        : const Color(0xFFFCE2E6);
    final targetCircleColor = isLoading || isSuccess
        ? widget.successCircleColor
        : const Color(0xFFD92626);

    return AnimatedBuilder(
      animation: Listenable.merge([
        _enterController,
        _spinController,
        _resultController,
      ]),
      builder: (context, _) {
        final enterT = Curves.easeOutCubic.transform(_enterController.value);
        final enterScale = 0.78 + (0.22 * enterT);

        final t = isLoading ? 0.0 : _resultController.value;

        // Smoothly interpolate halo color from loading mint to target color
        final colorLerpT = Curves.easeOutCubic.transform(
          (t / 0.38).clamp(0.0, 1.0),
        );
        final haloColor = Color.lerp(
          widget.successHaloColor,
          targetHaloColor,
          colorLerpT,
        )!;

        // Subtle breathing pulse while loading; soft ripple pop on morph
        final loadingPulse =
            1.0 + (math.sin(_spinController.value * math.pi * 2) * 0.025);
        final morphHaloPulse = 1.0 + (math.sin(colorLerpT * math.pi) * 0.065);
        final haloScale = isLoading ? loadingPulse : morphHaloPulse;

        // Spinner smoothly fades out as the colored circle expands in
        final spinnerOpacity = isLoading
            ? 1.0
            : (1.0 - Curves.easeOut.transform((t / 0.28).clamp(0.0, 1.0)));

        // Colored result circle blooms smoothly from the center
        final fillT = Curves.easeOutBack.transform(
          ((t - 0.06) / 0.44).clamp(0.0, 1.0),
        );
        final fillOpacity = Curves.easeOut.transform(
          ((t - 0.04) / 0.20).clamp(0.0, 1.0),
        );

        // Smooth pen-stroke draw for checkmark or cross
        final strokeProgress = Curves.easeInOutCubic.transform(
          ((t - 0.34) / 0.54).clamp(0.0, 1.0),
        );

        // Subtle damped horizontal shake for error state
        double shakeX = 0.0;
        if (!isLoading && !isSuccess && t > 0.48 && t < 0.92) {
          final local = (t - 0.48) / 0.44;
          shakeX = math.sin(local * math.pi * 4) * (1.0 - local) * 5.5;
        }

        return Opacity(
          opacity: enterT,
          child: Transform.translate(
            offset: Offset(shakeX, 0),
            child: Transform.scale(
              scale: enterScale,
              child: SizedBox(
                width: outerSize,
                height: outerSize,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer halo ring
                    Transform.scale(
                      scale: haloScale,
                      child: Container(
                        width: outerSize,
                        height: outerSize,
                        decoration: BoxDecoration(
                          color: haloColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),

                    // Loading white disc + breathing progress arc
                    if (spinnerOpacity > 0.01)
                      Opacity(
                        opacity: spinnerOpacity,
                        child: Container(
                          width: innerSize,
                          height: innerSize,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x1A0F4A27),
                                blurRadius: 14,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(14),
                          child: CustomPaint(
                            painter: _LoadingRingPainter(
                              progress: _spinController.value,
                              color: widget.successCircleColor,
                            ),
                          ),
                        ),
                      ),

                    // Result filled circle + stroke-drawn check/cross
                    if (!isLoading && fillOpacity > 0.01)
                      Opacity(
                        opacity: fillOpacity,
                        child: Transform.scale(
                          scale: 0.25 + (0.75 * fillT),
                          child: Container(
                            width: innerSize,
                            height: innerSize,
                            decoration: BoxDecoration(
                              color: targetCircleColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: targetCircleColor.withValues(
                                    alpha: 0.25,
                                  ),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: CustomPaint(
                              painter: isSuccess
                                  ? _AnimatedCheckPainter(
                                      progress: strokeProgress,
                                    )
                                  : _AnimatedCrossPainter(
                                      progress: strokeProgress,
                                    ),
                            ),
                          ),
                        ),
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

class _LoadingRingPainter extends CustomPainter {
  const _LoadingRingPainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 2;

    // Subtle circular track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0,
    );

    // Smooth breathing sweep arc for an organic, fluid feel
    final wave = 0.5 - (0.5 * math.cos(progress * math.pi * 2));
    final sweepAngle = (math.pi * 0.45) + (math.pi * 0.95 * wave);
    final startAngle =
        (progress * math.pi * 2) - (math.pi / 2) + (math.sin(progress * math.pi * 2) * 0.35);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _LoadingRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

class _AnimatedCheckPainter extends CustomPainter {
  const _AnimatedCheckPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.28, h * 0.52)
      ..lineTo(w * 0.44, h * 0.67)
      ..lineTo(w * 0.73, h * 0.35);

    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.095
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final PathMetric metric in path.computeMetrics()) {
      final extract = metric.extractPath(0, metric.length * progress);
      canvas.drawPath(extract, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AnimatedCheckPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _AnimatedCrossPainter extends CustomPainter {
  const _AnimatedCrossPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.095
      ..strokeCap = StrokeCap.round;

    // First diagonal stroke (0.0 -> 0.5)
    final p1 = (progress / 0.5).clamp(0.0, 1.0);
    if (p1 > 0) {
      final path1 = Path()
        ..moveTo(w * 0.32, h * 0.32)
        ..lineTo(w * 0.68, h * 0.68);
      for (final metric in path1.computeMetrics()) {
        canvas.drawPath(metric.extractPath(0, metric.length * p1), paint);
      }
    }

    // Second diagonal stroke (0.45 -> 1.0)
    final p2 = ((progress - 0.45) / 0.55).clamp(0.0, 1.0);
    if (p2 > 0) {
      final path2 = Path()
        ..moveTo(w * 0.68, h * 0.32)
        ..lineTo(w * 0.32, h * 0.68);
      for (final metric in path2.computeMetrics()) {
        canvas.drawPath(metric.extractPath(0, metric.length * p2), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AnimatedCrossPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
