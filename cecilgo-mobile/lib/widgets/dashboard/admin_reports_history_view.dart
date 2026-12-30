import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../cecilgo_logo_mark_welcomescreen.dart';

enum _ReportRange {
  today('Today', '98.4%'),
  last7Days('Last 7 Days', '96.8%'),
  thisMonth('This Month', '95.2%'),
  custom('Custom', '97.1%');

  const _ReportRange(this.label, this.performanceMetric);
  final String label;
  final String performanceMetric;
}

class _TimelineEvent {
  const _TimelineEvent({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.badgeColor,
    required this.haloColor,
    required this.cardColor,
    required this.titleColor,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color badgeColor;
  final Color haloColor;
  final Color cardColor;
  final Color titleColor;
}

class _DailyLoadBar {
  const _DailyLoadBar({
    required this.day,
    required this.fraction,
    required this.tripsCount,
    this.isEcoSurge = false,
    this.isTodayHighlight = false,
  });

  final String day;
  final double fraction;
  final int tripsCount;
  final bool isEcoSurge;
  final bool isTodayHighlight;
}

/// Admin Reports and History screen matching the CecilGo vertical timeline
/// and weekly activity performance chart design.
class AdminReportsHistoryView extends StatefulWidget {
  const AdminReportsHistoryView({super.key});

  @override
  State<AdminReportsHistoryView> createState() =>
      _AdminReportsHistoryViewState();
}

class _AdminReportsHistoryViewState extends State<AdminReportsHistoryView> {
  _ReportRange _selectedRange = _ReportRange.today;

  static const List<_TimelineEvent> _todayEvents = [
    _TimelineEvent(
      title: 'Trip VC-105 Completed',
      subtitle: 'Kelaniya Bay 4 • 22m ago',
      icon: Icons.check_circle_outline_rounded,
      badgeColor: Color(0xFF147439),
      haloColor: Color(0xFFD8F0DF),
      cardColor: Color(0xFFF0F8F2),
      titleColor: Color(0xFF0E4722),
    ),
    _TimelineEvent(
      title: 'Vehicle VC-401 Offline',
      subtitle: 'Kadugannawa pass • 72m ago',
      icon: Icons.wifi_off_rounded,
      badgeColor: Color(0xFF8C5308),
      haloColor: Color(0xFFF7E5CC),
      cardColor: Color(0xFFFBF4EA),
      titleColor: Color(0xFF704200),
    ),
    _TimelineEvent(
      title: 'Trip VC-303 Started',
      subtitle: 'Departed Cecilyan Factory • 2h ago',
      icon: Icons.local_shipping_rounded,
      badgeColor: Color(0xFF0A4A25),
      haloColor: Color(0xFFD8EFE0),
      cardColor: Color(0xFFF0F8F2),
      titleColor: Color(0xFF0E4722),
    ),
  ];

  static const List<_DailyLoadBar> _weeklyBars = [
    _DailyLoadBar(day: 'Mon', fraction: 0.62, tripsCount: 18),
    _DailyLoadBar(day: 'Tue', fraction: 0.78, tripsCount: 24),
    _DailyLoadBar(
      day: 'Wed',
      fraction: 0.88,
      tripsCount: 29,
      isEcoSurge: true,
    ),
    _DailyLoadBar(day: 'Thu', fraction: 0.96, tripsCount: 31),
    _DailyLoadBar(day: 'Fri', fraction: 0.82, tripsCount: 26),
    _DailyLoadBar(day: 'Sat', fraction: 0.56, tripsCount: 16),
    _DailyLoadBar(
      day: 'Sun',
      fraction: 0.92,
      tripsCount: 28,
      isTodayHighlight: true,
    ),
  ];

  void _handleExportCsv() {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Exporting "${_selectedRange.label}" fleet report as CSV...',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFF0A4A25),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _handleDayTap(_DailyLoadBar bar) {
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${bar.day}: ${bar.tripsCount} trips completed'
            '${bar.isEcoSurge ? ' (Eco Surge)' : ''}',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: bar.isEcoSurge
              ? const Color(0xFF7D4C04)
              : const Color(0xFF0A4A25),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 108),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Header: CecilGo Pin + "Reports and History"
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Row(
              children: [
                const CecilGoLogoMark(width: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Reports and History',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0E4722),
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Date Filter Pills Row (Today | Last 7 Days | This Month | Custom)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final range in _ReportRange.values) ...[
                  _DateRangePill(
                    label: range.label,
                    selected: _selectedRange == range,
                    showCheckIcon: range == _ReportRange.today,
                    showCalendarIcon: range == _ReportRange.custom,
                    onTap: () => setState(() => _selectedRange = range),
                  ),
                  if (range != _ReportRange.values.last)
                    const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 3. Export CSV Pill Button (Right-aligned)
          Align(
            alignment: Alignment.centerRight,
            child: Material(
              color: const Color(0xFFE7F3EB),
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: _handleExportCsv,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.file_download_outlined,
                        size: 15,
                        color: Color(0xFF0E4722),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Export CSV',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0E4722),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // 4. Connected Vertical Timeline Card
          Container(
            padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFFE5EFE8)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x120E3B20),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Continuous vertical timeline connector line behind badges
                Positioned(
                  left: 19,
                  top: 26,
                  bottom: 26,
                  child: Container(
                    width: 2,
                    color: const Color(0xFFD5E6DA),
                  ),
                ),
                Column(
                  children: [
                    for (var i = 0; i < _todayEvents.length; i++) ...[
                      _TimelineEventRow(event: _todayEvents[i]),
                      if (i != _todayEvents.length - 1)
                        const SizedBox(height: 14),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 5. Performance Metric & Weekly Activity Load Chart Card
          Container(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFFE5EFE8)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x120E3B20),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Row: Metric Value + Analytics Icon Circle
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PERFORMANCE METRIC',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF56685E),
                              letterSpacing: 0.45,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _selectedRange.performanceMetric,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0A4A25),
                              letterSpacing: -0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEBF5EE),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.auto_graph_rounded,
                        color: Color(0xFF0E4722),
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Inner Weekly Activity Load Container
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6FAF7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE6EFE9)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Legend Row
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'WEEKLY ACTIVITY\nLOAD',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF425449),
                                height: 1.25,
                              ),
                            ),
                          ),
                          const _LegendDot(
                            color: Color(0xFF0A4A25),
                            label: 'Peak\nDispatch',
                          ),
                          const SizedBox(width: 12),
                          const _LegendDot(
                            color: Color(0xFFF2AD43),
                            label: 'Eco\nSurge',
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // 7-Day Capsule Bar Chart
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final bar in _weeklyBars)
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _handleDayTap(bar),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      height: 11,
                                      child: bar.isEcoSurge
                                          ? Center(
                                              child: Container(
                                                width: 6,
                                                height: 6,
                                                decoration: const BoxDecoration(
                                                  color: Color(0xFF8C5308),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            )
                                          : null,
                                    ),
                                    const SizedBox(height: 3),
                                    Container(
                                      width: 24,
                                      height: 92,
                                      decoration: BoxDecoration(
                                        color: bar.isEcoSurge
                                            ? const Color(0xFFF6EAD7)
                                            : bar.isTodayHighlight
                                                ? const Color(0xFFD6EEDB)
                                                : const Color(0xFFCED8D2),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      alignment: Alignment.bottomCenter,
                                      child: FractionallySizedBox(
                                        heightFactor: bar.fraction,
                                        widthFactor: 1.0,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: bar.isEcoSurge
                                                ? const Color(0xFF7D4800)
                                                : bar.isTodayHighlight
                                                    ? const Color(0xFF156E2F)
                                                    : const Color(0xFF0A4A25),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      bar.day,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10.5,
                                        fontWeight: (bar.isEcoSurge ||
                                                bar.isTodayHighlight ||
                                                bar.day == 'Thu')
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: bar.isEcoSurge
                                            ? const Color(0xFF8C5308)
                                            : bar.isTodayHighlight
                                                ? const Color(0xFF156E2F)
                                                : bar.day == 'Thu'
                                                    ? const Color(0xFF0A4A25)
                                                    : const Color(0xFF4F5D55),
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
          ),
        ],
      ),
    );
  }
}

class _DateRangePill extends StatelessWidget {
  const _DateRangePill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.showCheckIcon = false,
    this.showCalendarIcon = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool showCheckIcon;
  final bool showCalendarIcon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF0A4A25) : const Color(0xFFEAF3EC),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showCheckIcon && selected) ...[
              const Icon(
                Icons.check_circle_rounded,
                size: 14,
                color: Colors.white,
              ),
              const SizedBox(width: 6),
            ] else if (showCalendarIcon) ...[
              Icon(
                Icons.calendar_today_outlined,
                size: 13,
                color: selected ? Colors.white : const Color(0xFF3E4F45),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : const Color(0xFF233229),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineEventRow extends StatelessWidget {
  const _TimelineEventRow({required this.event});

  final _TimelineEvent event;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Haloed circular status icon on the vertical timeline
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: event.haloColor,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: event.badgeColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              event.icon,
              size: 16,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Tinted event summary card
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: event.cardColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: event.titleColor,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  event.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.8,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF5D6A62),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 9.8,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF4F5D55),
            height: 1.15,
          ),
        ),
      ],
    );
  }
}
