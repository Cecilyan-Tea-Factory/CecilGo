import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Feature Screen 02 hero card: Route Playback History.
class RoutePlaybackCard extends StatefulWidget {
  const RoutePlaybackCard({super.key});

  @override
  State<RoutePlaybackCard> createState() => _RoutePlaybackCardState();
}

class _RoutePlaybackCardState extends State<RoutePlaybackCard> {
  bool _isPlaying = true;
  double _progress = 0.65;
  int _speedIndex = 1;
  static const List<String> _speeds = ['1.0x Speed', '1.5x Speed', '2.0x Speed'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140E3B20),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          // 1. Top Map Preview Panel
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F8F3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;

                    final startPt = Offset(w * 0.16, h * 0.68);
                    final truckPt = Offset(w * 0.47, h * 0.35);
                    final endPt = Offset(w * 0.84, h * 0.22);

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: _PlaybackMapPainter(
                                start: startPt,
                                current: truckPt,
                                end: endPt,
                              ),
                            ),
                          ),
                        ),

                        // Origin warehouse pin + 08:15 AM badge
                        Positioned(
                          left: startPt.dx - 15,
                          top: startPt.dy - 15,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              color: Color(0xFF0D4D28),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.warehouse_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                        Positioned(
                          left: startPt.dx - 29,
                          top: startPt.dy + 19,
                          child: const _TimePillBadge(label: '08:15 AM'),
                        ),

                        // Active orange truck marker + status dot + Transit 38mph pill
                        Positioned(
                          left: truckPt.dx - 23,
                          top: truckPt.dy - 23,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEEED6),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2.5,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x24D98A1A),
                                      blurRadius: 10,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFF39C12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.local_shipping_outlined,
                                      color: Color(0xFF1F1607),
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: -1,
                                top: -1,
                                child: Container(
                                  width: 11,
                                  height: 11,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF16A34A),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: truckPt.dx - 48,
                          top: truckPt.dy + 27,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A4924),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x220A4924),
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Text(
                              'Transit 38 km/h',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),

                        // Destination grey flag pin + 12:30 PM badge
                        Positioned(
                          left: endPt.dx - 14,
                          top: endPt.dy - 14,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: Color(0xFFDCE3DE),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.outlined_flag_rounded,
                              color: Color(0xFF515E56),
                              size: 16,
                            ),
                          ),
                        ),
                        Positioned(
                          left: endPt.dx - 29,
                          top: endPt.dy + 17,
                          child: const _TimePillBadge(label: '12:30 PM'),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // 2. Bottom Playback Controls Panel
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '08:15 AM',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0D4C27),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        '10:45 AM (Current)',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF111814),
                        ),
                      ),
                    ),
                    Text(
                      '12:30 PM',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6B756F),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Continuous filled progress track + circular scrubber thumb
                LayoutBuilder(
                  builder: (context, constraints) {
                    final barWidth = constraints.maxWidth;
                    final fillWidth = (barWidth * _progress).clamp(14.0, barWidth);
                    const thumbSize = 14.0;
                    final thumbLeft =
                        (fillWidth - (thumbSize / 2)).clamp(0.0, barWidth - thumbSize);
                    return SizedBox(
                      height: thumbSize,
                      width: barWidth,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Container(
                            height: 6,
                            width: barWidth,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE3EAE5),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          Container(
                            width: fillWidth,
                            height: 6,
                            decoration: BoxDecoration(
                              color: const Color(0xFF14532D),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          Positioned(
                            left: thumbLeft,
                            child: Container(
                              width: thumbSize,
                              height: thumbSize,
                              decoration: BoxDecoration(
                                color: const Color(0xFF14532D),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x280A4924),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),

                // Transport buttons & speed pill
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _progress = (_progress - 0.1).clamp(0.1, 1.0);
                        });
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      icon: const Icon(
                        Icons.replay_10_rounded,
                        color: Color(0xFF1A241E),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => setState(() => _isPlaying = !_isPlaying),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          color: Color(0xFF14532D),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _progress = (_progress + 0.1).clamp(0.1, 1.0);
                        });
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      icon: const Icon(
                        Icons.forward_10_rounded,
                        color: Color(0xFF1A241E),
                        size: 20,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _speedIndex = (_speedIndex + 1) % _speeds.length;
                        });
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7FAF8),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE1EAE4)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.speed_rounded,
                              size: 14,
                              color: Color(0xFF114B28),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              _speeds[_speedIndex],
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1E2B23),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimePillBadge extends StatelessWidget {
  const _TimePillBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140E3B20),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF3E4B43),
        ),
      ),
    );
  }
}

class _PlaybackMapPainter extends CustomPainter {
  const _PlaybackMapPainter({
    required this.start,
    required this.current,
    required this.end,
  });

  final Offset start;
  final Offset current;
  final Offset end;

  @override
  void paint(Canvas canvas, Size size) {
    // Faint secondary road arc
    final faintArc = Path()
      ..moveTo(0, size.height * 0.25)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.16,
        size.width,
        size.height * 0.28,
      );
    canvas.drawPath(
      faintArc,
      Paint()
        ..color = const Color(0xFFE3EDE6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Completed solid green route
    final completed = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(
        size.width * 0.34,
        size.height * 0.58,
        current.dx,
        current.dy,
      );
    canvas.drawPath(
      completed,
      Paint()
        ..color = const Color(0xFF155C32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );

    // Remaining dashed green route
    final remaining = Path()
      ..moveTo(current.dx, current.dy)
      ..quadraticBezierTo(
        size.width * 0.68,
        size.height * 0.34,
        end.dx,
        end.dy,
      );

    final dashPaint = Paint()
      ..color = const Color(0xFF155C32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    for (final PathMetric metric in remaining.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final double next = (distance + 6.0).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), dashPaint);
        distance += 11.0;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PlaybackMapPainter oldDelegate) => false;
}
