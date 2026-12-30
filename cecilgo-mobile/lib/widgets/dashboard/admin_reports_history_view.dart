import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../cecilgo_logo_mark_welcomescreen.dart';
import 'admin_notification_bell_button.dart';

enum _ReportRange {
  today('Today', 1.0),
  last7Days('Last 7 Days', 6.4),
  thisMonth('This Month', 24.5),
  custom('Custom', 3.2);

  const _ReportRange(this.label, this.multiplier);
  final String label;
  final double multiplier;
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

class _FuelVehicleReport {
  const _FuelVehicleReport({
    required this.code,
    required this.shortType,
    required this.fullType,
    required this.statusLabel,
    required this.dotColor,
    required this.badgeBg,
    required this.badgeText,
    required this.baseDistanceKm,
    required this.baseFuelLitres,
    required this.targetPercent,
    required this.deltaPercent,
    required this.cruiseShare,
    required this.hillShare,
    required this.idleShare,
  });

  final String code;
  final String shortType;
  final String fullType;
  final String statusLabel;
  final Color dotColor;
  final Color badgeBg;
  final Color badgeText;
  final int baseDistanceKm;
  final double baseFuelLitres;
  final int targetPercent;
  final int deltaPercent;
  final double cruiseShare;
  final double hillShare;
  final double idleShare;
}

/// Admin Reports and History screen matching the CecilGo vertical timeline
/// and interactive Fuel Consumption analytics card design.
class AdminReportsHistoryView extends StatefulWidget {
  const AdminReportsHistoryView({super.key});

  @override
  State<AdminReportsHistoryView> createState() =>
      _AdminReportsHistoryViewState();
}

class _AdminReportsHistoryViewState extends State<AdminReportsHistoryView> {
  _ReportRange _selectedRange = _ReportRange.today;
  String _selectedVehicleCode = 'VC-105';
  bool _vehicleListExpanded = true;
  DateTime _customStartDate = DateTime.now().subtract(const Duration(days: 3));
  DateTime _customEndDate = DateTime.now();

  static const List<String> _monthAbbr = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  int get _customRangeDays {
    final start = DateTime(
      _customStartDate.year,
      _customStartDate.month,
      _customStartDate.day,
    );
    final end = DateTime(
      _customEndDate.year,
      _customEndDate.month,
      _customEndDate.day,
    );
    return (end.difference(start).inDays + 1).clamp(1, 365);
  }

  double get _effectiveMultiplier {
    if (_selectedRange != _ReportRange.custom) {
      return _selectedRange.multiplier;
    }
    final days = _customRangeDays;
    return days == 1 ? 1.0 : days * 0.92;
  }

  String _formatDate(DateTime date) =>
      '${_monthAbbr[date.month - 1]} ${date.day}, ${date.year}';

  String get _activeRangeLabel => _selectedRange == _ReportRange.custom
      ? '${_formatDate(_customStartDate)} – ${_formatDate(_customEndDate)}'
      : _selectedRange.label;

  Future<void> _pickCustomStartDate() async {
    HapticFeedback.selectionClick();
    final picked = await showDatePicker(
      context: context,
      initialDate: _customStartDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      helpText: 'Select Start Date',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0A4A25),
              onPrimary: Colors.white,
              surface: Color(0xFFEEF6F0),
              onSurface: Color(0xFF102418),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        _customStartDate = picked;
        if (_customEndDate.isBefore(picked)) {
          _customEndDate = picked;
        }
      });
    }
  }

  Future<void> _pickCustomEndDate() async {
    HapticFeedback.selectionClick();
    final picked = await showDatePicker(
      context: context,
      initialDate: _customEndDate.isBefore(_customStartDate)
          ? _customStartDate
          : _customEndDate,
      firstDate: _customStartDate,
      lastDate: DateTime(2035),
      helpText: 'Select End Date',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0A4A25),
              onPrimary: Colors.white,
              surface: Color(0xFFEEF6F0),
              onSurface: Color(0xFF102418),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _customEndDate = picked);
    }
  }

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

  static const List<_FuelVehicleReport> _vehicleReports = [
    _FuelVehicleReport(
      code: 'VC-105',
      shortType: 'Cargo',
      fullType: 'Cargo Truck',
      statusLabel: 'Active',
      dotColor: Color(0xFF15A45C),
      badgeBg: Color(0xFFDFF3E5),
      badgeText: Color(0xFF0E5E2F),
      baseDistanceKm: 348,
      baseFuelLitres: 72.50,
      targetPercent: 114,
      deltaPercent: 14,
      cruiseShare: 0.72,
      hillShare: 0.16,
      idleShare: 0.12,
    ),
    _FuelVehicleReport(
      code: 'VC-401',
      shortType: 'Bulk Van',
      fullType: 'Bulk Van',
      statusLabel: 'Offline',
      dotColor: Color(0xFFD18116),
      badgeBg: Color(0xFFFEF0D8),
      badgeText: Color(0xFF9C5E08),
      baseDistanceKm: 182,
      baseFuelLitres: 35.69,
      targetPercent: 121,
      deltaPercent: 21,
      cruiseShare: 0.68,
      hillShare: 0.22,
      idleShare: 0.10,
    ),
    _FuelVehicleReport(
      code: 'VC-303',
      shortType: 'Carrier',
      fullType: 'Leaf Carrier',
      statusLabel: 'En Route',
      dotColor: Color(0xFF115D33),
      badgeBg: Color(0xFFE3F4E8),
      badgeText: Color(0xFF0F552C),
      baseDistanceKm: 260,
      baseFuelLitres: 59.09,
      targetPercent: 105,
      deltaPercent: 5,
      cruiseShare: 0.64,
      hillShare: 0.24,
      idleShare: 0.12,
    ),
    _FuelVehicleReport(
      code: 'WP-2081',
      shortType: 'Cargo',
      fullType: 'Cargo Truck',
      statusLabel: 'Active',
      dotColor: Color(0xFF115D33),
      badgeBg: Color(0xFFE3F4E8),
      badgeText: Color(0xFF0F552C),
      baseDistanceKm: 310,
      baseFuelLitres: 67.39,
      targetPercent: 109,
      deltaPercent: 9,
      cruiseShare: 0.70,
      hillShare: 0.18,
      idleShare: 0.12,
    ),
  ];

  _FuelVehicleReport get _selectedVehicle {
    return _vehicleReports.firstWhere(
      (v) => v.code == _selectedVehicleCode,
      orElse: () => _vehicleReports.first,
    );
  }

  void _handleExportCsv() {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Exporting "$_activeRangeLabel" fleet report as CSV...',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFF0A4A25),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _handleShareFuelReport(_FuelVehicleReport vehicle) {
    HapticFeedback.selectionClick();
    final distance = (vehicle.baseDistanceKm * _effectiveMultiplier).round();
    final fuel = vehicle.baseFuelLitres * _effectiveMultiplier;
    final avg = (distance / fuel).toStringAsFixed(2);
    final summaryText =
        'CecilGo Fuel Report (${vehicle.code} - ${vehicle.fullType})\n'
        'Period: $_activeRangeLabel\n'
        'Distance: $distance km | Fuel: ${fuel.toStringAsFixed(2)} L | Avg: $avg km/L (${vehicle.targetPercent}% Target)';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFEEF6F0),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFB5C4BA),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Share Fuel Report',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0A4A25),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFDCEADF)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: vehicle.dotColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            '${vehicle.code} • ${vehicle.fullType}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF13261B),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _activeRangeLabel,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF5D6A62),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$distance km  ÷  ${fuel.toStringAsFixed(2)} L  =  $avg km/L',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0E4722),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'SHARE VIA',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: const Color(0xFF5D6A62),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    _SharePlatformTile(
                      label: 'WhatsApp',
                      icon: Icons.chat_rounded,
                      color: const Color(0xFF25D366),
                      onTap: () => _completeShare(
                        sheetContext,
                        'WhatsApp',
                        summaryText,
                      ),
                    ),
                    _SharePlatformTile(
                      label: 'Telegram',
                      icon: Icons.send_rounded,
                      color: const Color(0xFF229ED9),
                      onTap: () => _completeShare(
                        sheetContext,
                        'Telegram',
                        summaryText,
                      ),
                    ),
                    _SharePlatformTile(
                      label: 'Facebook',
                      icon: Icons.public_rounded,
                      color: const Color(0xFF1877F2),
                      onTap: () => _completeShare(
                        sheetContext,
                        'Facebook',
                        summaryText,
                      ),
                    ),
                    _SharePlatformTile(
                      label: 'LinkedIn',
                      icon: Icons.work_outline_rounded,
                      color: const Color(0xFF0A66C2),
                      onTap: () => _completeShare(
                        sheetContext,
                        'LinkedIn',
                        summaryText,
                      ),
                    ),
                    _SharePlatformTile(
                      label: 'Email',
                      icon: Icons.mail_outline_rounded,
                      color: const Color(0xFF0A4A25),
                      onTap: () => _completeShare(
                        sheetContext,
                        'Email',
                        summaryText,
                      ),
                    ),
                    _SharePlatformTile(
                      label: 'SMS',
                      icon: Icons.sms_outlined,
                      color: const Color(0xFFD98218),
                      onTap: () => _completeShare(
                        sheetContext,
                        'SMS',
                        summaryText,
                      ),
                    ),
                    _SharePlatformTile(
                      label: 'Copy Text',
                      icon: Icons.copy_rounded,
                      color: const Color(0xFF47544D),
                      onTap: () => _completeShare(
                        sheetContext,
                        'Clipboard',
                        summaryText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _completeShare(
    BuildContext sheetContext,
    String platform,
    String summaryText,
  ) async {
    HapticFeedback.mediumImpact();
    await Clipboard.setData(ClipboardData(text: summaryText));
    if (!sheetContext.mounted) return;
    Navigator.of(sheetContext).pop();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            platform == 'Clipboard'
                ? 'Fuel report summary copied to clipboard.'
                : 'Fuel report ready to share via $platform (summary copied).',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFF0A4A25),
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
                const SizedBox(width: 8),
                const AdminNotificationBellButton(),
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
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedRange = range);
                    },
                  ),
                  if (range != _ReportRange.values.last)
                    const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          if (_selectedRange == _ReportRange.custom) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFDCEADF)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0D0A3B1E),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.date_range_rounded,
                        size: 14,
                        color: Color(0xFF0A4A25),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'CUSTOM DATE RANGE',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.2,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: const Color(0xFF0A4A25),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE7F3EB),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$_customRangeDays ${_customRangeDays == 1 ? 'day' : 'days'}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.2,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0E4722),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _CustomDateButton(
                          label: 'START DATE',
                          value: _formatDate(_customStartDate),
                          onTap: _pickCustomStartDate,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _CustomDateButton(
                          label: 'END DATE',
                          value: _formatDate(_customEndDate),
                          onTap: _pickCustomEndDate,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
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

          // 5. Fuel Consumption, Vehicle Selector & Efficiency Donut Card
          _buildFuelConsumptionCard(),
        ],
      ),
    );
  }

  Widget _buildFuelConsumptionCard() {
    final selected = _selectedVehicle;
    final distanceKm = (selected.baseDistanceKm * _effectiveMultiplier)
        .round();
    final fuelLitres = selected.baseFuelLitres * _effectiveMultiplier;
    final avgMileage = distanceKm / fuelLitres;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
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
          // Top Header Row: FUEL CONSUMPTION + Selected Vehicle Pill + Export Icon
          Row(
            children: [
              Expanded(
                child: Text(
                  'FUEL CONSUMPTION',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF283A30),
                    letterSpacing: 0.35,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _vehicleListExpanded = !_vehicleListExpanded);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5.5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECF6EF),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0xFFCBE3D1)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: selected.dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${selected.code} • ${selected.shortType}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.2,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0E4722),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        _vehicleListExpanded
                            ? Icons.keyboard_arrow_down_rounded
                            : Icons.keyboard_arrow_up_rounded,
                        size: 16,
                        color: const Color(0xFF283A30),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: 'Share Fuel Report',
                child: InkWell(
                  onTap: () => _handleShareFuelReport(selected),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF7F1),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFD5E6DA)),
                    ),
                    child: const Icon(
                      Icons.open_in_new_rounded,
                      size: 15,
                      color: Color(0xFF283A30),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Inner Select Active Vehicle Container
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: _vehicleListExpanded
                ? Container(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6FBF7),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFD2E8D8)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 4, bottom: 8),
                          child: Text(
                            'SELECT ACTIVE VEHICLE',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.2,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF425B4B),
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        for (final v in _vehicleReports) ...[
                          _ActiveVehicleSelectRow(
                            vehicle: v,
                            isSelected: v.code == selected.code,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _selectedVehicleCode = v.code);
                            },
                          ),
                          if (v != _vehicleReports.last)
                            const SizedBox(height: 4),
                        ],
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          // Average Mileage Calculation Strip
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF6FBF7),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2EEE5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'AVERAGE MILEAGE CALCULATION',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 9.8,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF4F6458),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Distance ÷ Fuel Volume',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9.8,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF5D7065),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$distanceKm km  ÷  ${fuelLitres.toStringAsFixed(2)} L  =',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF4F5D55),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${avgMileage.toStringAsFixed(2)} km/L',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0E2919),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Consumption Breakdown & Efficiency Donut Card
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF6FBF7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2EEE5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        'CONSUMPTION BREAKDOWN &\nEFFICIENCY',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF425449),
                          height: 1.3,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDF2E3),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircleAvatar(
                            radius: 3.2,
                            backgroundColor: Color(0xFF0F6B35),
                          ),
                          const SizedBox(width: 6),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${selected.targetPercent}%',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0A4A25),
                                  height: 1.05,
                                ),
                              ),
                              Text(
                                'Target',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 9.8,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF145E32),
                                  height: 1.05,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    // Multi-segment Donut Chart
                    SizedBox(
                      width: 96,
                      height: 96,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(96, 96),
                            painter: _FuelDonutPainter(
                              cruiseShare: selected.cruiseShare,
                              hillShare: selected.hillShare,
                              idleShare: selected.idleShare,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                avgMileage.toStringAsFixed(1),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0E2919),
                                  height: 1.0,
                                ),
                              ),
                              Text(
                                'km/L',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF145E32),
                                  height: 1.2,
                                ),
                              ),
                              Text(
                                '+${selected.deltaPercent}%',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 9.2,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF7B8C83),
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),

                    // Breakdown Legend
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          _BreakdownLegendItem(
                            color: Color(0xFF115D33),
                            label: 'Cruise / Haul',
                          ),
                          SizedBox(height: 10),
                          _BreakdownLegendItem(
                            color: Color(0xFFD98218),
                            label: 'Hill Climb',
                          ),
                          SizedBox(height: 10),
                          _BreakdownLegendItem(
                            color: Color(0xFF7A4608),
                            label: 'Idle & Station',
                          ),
                        ],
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

class _ActiveVehicleSelectRow extends StatelessWidget {
  const _ActiveVehicleSelectRow({
    required this.vehicle,
    required this.isSelected,
    required this.onTap,
  });

  final _FuelVehicleReport vehicle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final avg = (vehicle.baseDistanceKm / vehicle.baseFuelLitres)
        .toStringAsFixed(1);

    return Material(
      color: isSelected ? Colors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      elevation: isSelected ? 2 : 0,
      shadowColor: const Color(0x140E3B20),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: vehicle.dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: vehicle.code,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.8,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF102418),
                            ),
                          ),
                          TextSpan(
                            text: '  • ${vehicle.fullType}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.2,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF6B7B72),
                            ),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${vehicle.baseDistanceKm} km  •  $avg km/L',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.8,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF7B8C83),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: vehicle.badgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  vehicle.statusLabel,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.2,
                    fontWeight: FontWeight.w700,
                    color: vehicle.badgeText,
                  ),
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: Color(0xFF115D33),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BreakdownLegendItem extends StatelessWidget {
  const _BreakdownLegendItem({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3.5),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.8,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF283A30),
            ),
          ),
        ),
      ],
    );
  }
}

class _FuelDonutPainter extends CustomPainter {
  const _FuelDonutPainter({
    required this.cruiseShare,
    required this.hillShare,
    required this.idleShare,
  });

  final double cruiseShare;
  final double hillShare;
  final double idleShare;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 10.5;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final total = cruiseShare + hillShare + idleShare;
    if (total <= 0) return;

    const startAngle = -math.pi / 2;
    final cruiseSweep = (cruiseShare / total) * math.pi * 2;
    final hillSweep = (hillShare / total) * math.pi * 2;
    final idleSweep = (idleShare / total) * math.pi * 2;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    paint.color = const Color(0xFF115D33);
    canvas.drawArc(rect, startAngle, cruiseSweep, false, paint);

    paint.color = const Color(0xFFD98218);
    canvas.drawArc(rect, startAngle + cruiseSweep, hillSweep, false, paint);

    paint.color = const Color(0xFF7A4608);
    canvas.drawArc(
      rect,
      startAngle + cruiseSweep + hillSweep,
      idleSweep,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _FuelDonutPainter oldDelegate) {
    return oldDelegate.cruiseShare != cruiseShare ||
        oldDelegate.hillShare != hillShare ||
        oldDelegate.idleShare != idleShare;
  }
}

class _CustomDateButton extends StatelessWidget {
  const _CustomDateButton({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 9.8,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF6B7B72),
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 5),
        Material(
          color: const Color(0xFFF6FAF7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFD6E7DC)),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: Color(0xFF0A4A25),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF13261B),
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: Color(0xFF5D6A62),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SharePlatformTile extends StatelessWidget {
  const _SharePlatformTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 68,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withValues(alpha: 0.35)),
                ),
                child: Icon(icon, size: 22, color: color),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1A2920),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
