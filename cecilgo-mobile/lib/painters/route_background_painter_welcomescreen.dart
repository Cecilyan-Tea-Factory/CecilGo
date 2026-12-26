import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/cecilgo_colors.dart';

/// Cached vector paths and precomputed [PathMetric]s for a given viewport [Size]
/// so progressive route drawing does zero Path/Metric allocation per frame.
class _RouteGeometryCache {
  _RouteGeometryCache._(this.size);

  final Size size;

  late final List<({Path path, List<PathMetric> metrics, bool isMedium})>
      sageCurves;
  late final ({Path path, List<PathMetric> metrics}) limeCurve;
  late final ({Path path, List<PathMetric> metrics}) topGoldCurve;
  late final ({Path path, List<PathMetric> metrics}) lowerGoldArc;
  late final List<Path> lowerGoldDashes;
  late final List<Path> bottomLeftDashes;

  static _RouteGeometryCache? _last;

  static _RouteGeometryCache forSize(Size size) {
    final existing = _last;
    if (existing != null && existing.size == size) {
      return existing;
    }
    final created = _RouteGeometryCache._(size).._build();
    _last = created;
    return created;
  }

  static List<Path> _precomputeDashes(
    Path path, {
    required double dashWidth,
    required double dashSpace,
  }) {
    final result = <Path>[];
    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        result.add(metric.extractPath(distance, next));
        distance += dashWidth + dashSpace;
      }
    }
    return result;
  }

  void _build() {
    final w = size.width;
    final h = size.height;

    final leftArc1 = Path()
      ..moveTo(w * 0.25, -h * 0.02)
      ..cubicTo(w * 0.24, h * 0.22, w * 0.19, h * 0.44, -w * 0.02, h * 0.54);
    final leftArc2 = Path()
      ..moveTo(w * 0.265, -h * 0.02)
      ..cubicTo(w * 0.245, h * 0.23, w * 0.14, h * 0.41, -w * 0.02, h * 0.48);
    final topLeftFaint = Path()
      ..moveTo(-w * 0.02, h * 0.17)
      ..quadraticBezierTo(w * 0.11, h * 0.11, w * 0.15, -h * 0.01);
    final rightSweep = Path()
      ..moveTo(w * 0.89, -h * 0.01)
      ..cubicTo(w * 0.78, h * 0.18, w * 0.72, h * 0.32, w * 0.82, h * 0.42)
      ..cubicTo(w * 0.90, h * 0.51, w * 0.96, h * 0.63, w * 1.01, h * 0.73);
    final rightBranch = Path()
      ..moveTo(w * 0.82, h * 0.42)
      ..cubicTo(w * 0.87, h * 0.56, w * 0.93, h * 0.74, w * 0.97, h * 0.98);
    final midSweep1 = Path()
      ..moveTo(-w * 0.02, h * 0.415)
      ..cubicTo(w * 0.36, h * 0.49, w * 0.62, h * 0.68, w * 0.73, h * 0.94);
    final midSweep2 = Path()
      ..moveTo(-w * 0.02, h * 0.51)
      ..cubicTo(w * 0.32, h * 0.63, w * 0.68, h * 0.72, w * 0.98, h * 0.87);

    sageCurves = [
      (path: leftArc1, metrics: leftArc1.computeMetrics().toList(), isMedium: true),
      (path: leftArc2, metrics: leftArc2.computeMetrics().toList(), isMedium: false),
      (path: topLeftFaint, metrics: topLeftFaint.computeMetrics().toList(), isMedium: false),
      (path: rightSweep, metrics: rightSweep.computeMetrics().toList(), isMedium: true),
      (path: rightBranch, metrics: rightBranch.computeMetrics().toList(), isMedium: false),
      (path: midSweep1, metrics: midSweep1.computeMetrics().toList(), isMedium: true),
      (path: midSweep2, metrics: midSweep2.computeMetrics().toList(), isMedium: false),
    ];

    final limePath = Path()
      ..moveTo(w * 0.22, -h * 0.01)
      ..cubicTo(w * 0.46, h * 0.12, w * 0.71, h * 0.26, w * 1.02, h * 0.23);
    limeCurve = (path: limePath, metrics: limePath.computeMetrics().toList());

    final topGoldPath = Path()
      ..moveTo(w * 0.77, -h * 0.01)
      ..cubicTo(w * 0.56, h * 0.10, w * 0.30, h * 0.25, -w * 0.02, h * 0.235);
    topGoldCurve =
        (path: topGoldPath, metrics: topGoldPath.computeMetrics().toList());

    final lowerGoldPath = Path()
      ..moveTo(-w * 0.02, h * 0.72)
      ..cubicTo(w * 0.23, h * 0.66, w * 0.56, h * 0.70, w * 0.92, h * 0.90);
    lowerGoldArc =
        (path: lowerGoldPath, metrics: lowerGoldPath.computeMetrics().toList());

    final lowerGoldDashed = Path()
      ..moveTo(-w * 0.02, h * 0.728)
      ..cubicTo(w * 0.23, h * 0.67, w * 0.55, h * 0.71, w * 0.90, h * 0.91);
    lowerGoldDashes = _precomputeDashes(
      lowerGoldDashed,
      dashWidth: 5.0,
      dashSpace: 4.5,
    );

    final bottomLeftDashed = Path()
      ..moveTo(-w * 0.02, h * 0.89)
      ..quadraticBezierTo(w * 0.22, h * 0.86, w * 0.46, h * 0.90);
    bottomLeftDashes = _precomputeDashes(
      bottomLeftDashed,
      dashWidth: 4.5,
      dashSpace: 4.0,
    );
  }
}

/// Paints delicate, sweeping Bezier logistics routes, dashed accents,
/// and hollow route nodes across the welcome screen background.
///
/// Set [drawProgress] in `0.0..1.0` to progressively draw the routes and pop in
/// the route nodes during the startup animation.
class RouteBackgroundPainter extends CustomPainter {
  const RouteBackgroundPainter({this.drawProgress = 1.0});

  final double drawProgress;

  static final Paint _sageThin = Paint()
    ..color = CecilGoColors.sageRoute.withValues(alpha: 0.45)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.3
    ..strokeCap = StrokeCap.round;

  static final Paint _sageMedium = Paint()
    ..color = CecilGoColors.sageRoute.withValues(alpha: 0.45)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.9
    ..strokeCap = StrokeCap.round;

  static final Paint _goldPaint = Paint()
    ..color = CecilGoColors.goldRoute.withValues(alpha: 0.40)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.4
    ..strokeCap = StrokeCap.round;

  static final Paint _goldDashedPaint = Paint()
    ..color = CecilGoColors.goldRoute.withValues(alpha: 0.40)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.1
    ..strokeCap = StrokeCap.round;

  static final Paint _limePaint = Paint()
    ..color = CecilGoColors.limeRoute.withValues(alpha: 0.45)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5
    ..strokeCap = StrokeCap.round;

  static final Paint _nodeFillPaint = Paint()
    ..color = CecilGoColors.mintBackgroundTop
    ..style = PaintingStyle.fill;

  static final Paint _nodeRingPaint = Paint()
    ..style = PaintingStyle.stroke;

  /// Precomputes route paths and [PathMetric]s before the first animated frame.
  static void prewarm(Size size) {
    if (size.isEmpty) return;
    _RouteGeometryCache.forSize(size);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final p = drawProgress.clamp(0.0, 1.0);
    if (p <= 0.001) return;

    final cache = _RouteGeometryCache.forSize(size);
    final w = size.width;
    final h = size.height;

    for (final curve in cache.sageCurves) {
      _drawCachedPath(
        canvas,
        curve.path,
        curve.metrics,
        curve.isMedium ? _sageMedium : _sageThin,
        p,
      );
    }

    _drawCachedPath(
      canvas,
      cache.limeCurve.path,
      cache.limeCurve.metrics,
      _limePaint,
      p,
    );
    _drawCachedPath(
      canvas,
      cache.topGoldCurve.path,
      cache.topGoldCurve.metrics,
      _goldPaint,
      p,
    );
    _drawCachedPath(
      canvas,
      cache.lowerGoldArc.path,
      cache.lowerGoldArc.metrics,
      _goldPaint,
      p,
    );

    _drawCachedDashes(canvas, cache.lowerGoldDashes, _goldDashedPaint, p);
    _drawCachedDashes(canvas, cache.bottomLeftDashes, _sageThin, p);

    // Hollow circular route nodes / pins fade & scale in as routes complete
    final nodeScale = ((p - 0.45) / 0.55).clamp(0.0, 1.0);
    if (nodeScale > 0.01) {
      final sageAlpha = (0.65 * nodeScale * 255).round();
      final goldAlpha = (0.70 * nodeScale * 255).round();
      final sageStrongAlpha = (0.75 * nodeScale * 255).round();
      final sageDoubleAlpha = (0.85 * nodeScale * 255).round();

      _drawRouteNode(
        canvas,
        Offset(w * 0.185, h * 0.125),
        radius: 3.5 * nodeScale,
        strokeColor: CecilGoColors.sageRoute.withAlpha(sageAlpha),
      );
      _drawRouteNode(
        canvas,
        Offset(w * 0.105, h * 0.235),
        radius: 3.5 * nodeScale,
        strokeColor: CecilGoColors.goldRoute.withAlpha(goldAlpha),
      );
      _drawRouteNode(
        canvas,
        Offset(w * 0.865, h * 0.05),
        radius: 3.8 * nodeScale,
        strokeColor: CecilGoColors.sageRoute.withAlpha(sageStrongAlpha),
      );
      _drawRouteNode(
        canvas,
        Offset(w * 0.82, h * 0.42),
        radius: 5.8 * nodeScale,
        strokeColor: CecilGoColors.sageRoute.withAlpha(sageDoubleAlpha),
        doubleRing: true,
      );
      _drawRouteNode(
        canvas,
        Offset(w * 0.995, h * 0.545),
        radius: 3.5 * nodeScale,
        strokeColor: CecilGoColors.sageRoute.withAlpha(sageAlpha),
      );
    }
  }

  void _drawCachedPath(
    Canvas canvas,
    Path fullPath,
    List<PathMetric> metrics,
    Paint paint,
    double progress,
  ) {
    if (progress >= 0.999) {
      canvas.drawPath(fullPath, paint);
      return;
    }
    for (final metric in metrics) {
      canvas.drawPath(metric.extractPath(0.0, metric.length * progress), paint);
    }
  }

  void _drawCachedDashes(
    Canvas canvas,
    List<Path> dashes,
    Paint paint,
    double progress,
  ) {
    if (progress >= 0.999) {
      for (final dash in dashes) {
        canvas.drawPath(dash, paint);
      }
      return;
    }
    final count = (dashes.length * progress).ceil().clamp(0, dashes.length);
    for (var i = 0; i < count; i++) {
      canvas.drawPath(dashes[i], paint);
    }
  }

  void _drawRouteNode(
    Canvas canvas,
    Offset center, {
    required double radius,
    required Color strokeColor,
    bool doubleRing = false,
  }) {
    canvas.drawCircle(center, radius, _nodeFillPaint);

    _nodeRingPaint
      ..color = strokeColor
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius, _nodeRingPaint);

    if (doubleRing) {
      _nodeRingPaint.strokeWidth = 1.4;
      canvas.drawCircle(center, radius * 0.45, _nodeRingPaint);
    }
  }

  @override
  bool shouldRepaint(covariant RouteBackgroundPainter oldDelegate) {
    return oldDelegate.drawProgress != drawProgress;
  }
}
