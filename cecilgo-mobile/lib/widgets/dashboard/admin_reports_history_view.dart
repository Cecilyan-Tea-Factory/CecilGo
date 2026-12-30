import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../utils/csv_exporter.dart';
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

enum _CsvExportState { idle, exporting, done }

class _TimelineEvent {
  const _TimelineEvent({
    required this.id,
    required this.vehicleCode,
    required this.driverName,
    required this.route,
    required this.location,
    required this.title,
    required this.relativeTime,
    required this.timestamp,
    required this.distanceKm,
    required this.efficiencyKmL,
    required this.statusLabel,
    required this.icon,
    required this.badgeColor,
    required this.haloColor,
    required this.cardColor,
    required this.titleColor,
  });

  final String id;
  final String vehicleCode;
  final String driverName;
  final String route;
  final String location;
  final String title;
  final String relativeTime;
  final DateTime timestamp;
  final int distanceKm;
  final double efficiencyKmL;
  final String statusLabel;
  final IconData icon;
  final Color badgeColor;
  final Color haloColor;
  final Color cardColor;
  final Color titleColor;

  String get subtitle => '$location • $relativeTime';
}

class _FuelVehicleReport {
  const _FuelVehicleReport({
    required this.code,
    required this.shortType,
    required this.fullType,
    required this.driverName,
    required this.statusLabel,
    required this.dotColor,
    required this.badgeBg,
    required this.badgeText,
    required this.baseDistanceKm,
    required this.baseFuelLitres,
    required this.targetMileageKmL,
    required this.targetPercent,
    required this.deltaPercent,
    required this.cruiseShare,
    required this.hillShare,
    required this.idleShare,
  });

  final String code;
  final String shortType;
  final String fullType;
  final String driverName;
  final String statusLabel;
  final Color dotColor;
  final Color badgeBg;
  final Color badgeText;
  final int baseDistanceKm;
  final double baseFuelLitres;
  final double targetMileageKmL;
  final int targetPercent;
  final int deltaPercent;
  final double cruiseShare;
  final double hillShare;
  final double idleShare;
}

/// Admin Reports and History screen featuring flat tonal surfaces, tabular
/// numerals, smooth micro-interactions, dynamic timeline filtering, CSV export,
/// and interactive Fuel Consumption analytics.
class AdminReportsHistoryView extends StatefulWidget {
  const AdminReportsHistoryView({super.key});

  @override
  State<AdminReportsHistoryView> createState() =>
      _AdminReportsHistoryViewState();
}

class _AdminReportsHistoryViewState extends State<AdminReportsHistoryView> {
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];
  static const Color _borderSubtle = Color(0xFFDCEADF);
  static const Color _surfaceTonal = Color(0xFFF5FAF6);

  static const String _overallFleetCode = 'OVERALL';

  _ReportRange _selectedRange = _ReportRange.today;
  String _selectedVehicleCode = 'VC-105';
  bool _vehicleListExpanded = true;
  int? _selectedCategoryIndex;
  _CsvExportState _csvState = _CsvExportState.idle;
  final ScrollController _vehicleListScrollController = ScrollController();
  late DateTime _customStartDate;
  late DateTime _customEndDate;
  late final List<_TimelineEvent> _allEvents;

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

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _customStartDate = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 3));
    _customEndDate = DateTime(now.year, now.month, now.day);
    _allEvents = _buildMockEvents(now);
  }

  @override
  void dispose() {
    _vehicleListScrollController.dispose();
    super.dispose();
  }

  static List<_TimelineEvent> _buildMockEvents(DateTime now) {
    final todayDay = DateTime(now.year, now.month, now.day);
    final todayBase = DateTime(now.year, now.month, now.day, now.hour, now.minute);
    DateTime sameDayOrNow(Duration offset) {
      final candidate = todayBase.subtract(offset);
      return candidate.isBefore(todayDay) ? todayDay : candidate;
    }

    return [
      _TimelineEvent(
        id: 'TRP-901',
        vehicleCode: 'VC-105',
        driverName: 'Saman Kumara',
        route: 'Cecilyan Factory -> Kelaniya Bay 4',
        location: 'Kelaniya Bay 4',
        title: 'Trip VC-105 Completed',
        relativeTime: '22m ago',
        timestamp: sameDayOrNow(const Duration(minutes: 22)),
        distanceKm: 64,
        efficiencyKmL: 4.80,
        statusLabel: 'Completed',
        icon: Icons.check_circle_outline_rounded,
        badgeColor: const Color(0xFF147439),
        haloColor: const Color(0xFFD8F0DF),
        cardColor: const Color(0xFFF0F8F2),
        titleColor: const Color(0xFF0E4722),
      ),
      _TimelineEvent(
        id: 'ALT-401',
        vehicleCode: 'VC-401',
        driverName: 'Ruwan Jayawardena',
        route: 'Nuwara Eliya Hwy -> Kadugannawa Pass',
        location: 'Kadugannawa pass',
        title: 'Vehicle VC-401 Offline',
        relativeTime: '72m ago',
        timestamp: sameDayOrNow(const Duration(minutes: 72)),
        distanceKm: 42,
        efficiencyKmL: 5.10,
        statusLabel: 'Signal Lost',
        icon: Icons.wifi_off_rounded,
        badgeColor: const Color(0xFF8C5308),
        haloColor: const Color(0xFFF7E5CC),
        cardColor: const Color(0xFFFBF4EA),
        titleColor: const Color(0xFF704200),
      ),
      _TimelineEvent(
        id: 'TRP-902',
        vehicleCode: 'VC-303',
        driverName: 'Kasun Perera',
        route: 'Cecilyan Factory -> Highland Valley',
        location: 'Departed Cecilyan Factory',
        title: 'Trip VC-303 Started',
        relativeTime: '2h ago',
        timestamp: sameDayOrNow(const Duration(hours: 2)),
        distanceKm: 28,
        efficiencyKmL: 4.40,
        statusLabel: 'In Transit',
        icon: Icons.local_shipping_rounded,
        badgeColor: const Color(0xFF0A4A25),
        haloColor: const Color(0xFFD8EFE0),
        cardColor: const Color(0xFFF0F8F2),
        titleColor: const Color(0xFF0E4722),
      ),
      _TimelineEvent(
        id: 'TRP-884',
        vehicleCode: 'WP-2081',
        driverName: 'Nimal Bandara',
        route: 'Gampola Collection -> Factory Weighbridge',
        location: 'Gampola Weighbridge',
        title: 'Trip WP-2081 Delivered',
        relativeTime: '2d ago',
        timestamp: todayBase.subtract(const Duration(days: 2, hours: 3)),
        distanceKm: 92,
        efficiencyKmL: 4.60,
        statusLabel: 'Completed',
        icon: Icons.check_circle_outline_rounded,
        badgeColor: const Color(0xFF147439),
        haloColor: const Color(0xFFD8F0DF),
        cardColor: const Color(0xFFF0F8F2),
        titleColor: const Color(0xFF0E4722),
      ),
      _TimelineEvent(
        id: 'FUE-872',
        vehicleCode: 'VC-105',
        driverName: 'Saman Kumara',
        route: 'Factory Dispatch Yard -> Fuel Bay',
        location: 'Factory Fuel Bay',
        title: 'Refuel VC-105 Logged',
        relativeTime: '4d ago',
        timestamp: todayBase.subtract(const Duration(days: 4, hours: 1)),
        distanceKm: 18,
        efficiencyKmL: 4.75,
        statusLabel: 'Verified',
        icon: Icons.local_gas_station_rounded,
        badgeColor: const Color(0xFF0A4A25),
        haloColor: const Color(0xFFD8EFE0),
        cardColor: const Color(0xFFF0F8F2),
        titleColor: const Color(0xFF0E4722),
      ),
      _TimelineEvent(
        id: 'TRP-841',
        vehicleCode: 'VC-401',
        driverName: 'Ruwan Jayawardena',
        route: 'Pedro Tea Trail -> Cecilyan Factory',
        location: 'Pedro Tea Trail',
        title: 'Trip VC-401 Completed',
        relativeTime: '11d ago',
        timestamp: todayBase.subtract(const Duration(days: 11, hours: 4)),
        distanceKm: 114,
        efficiencyKmL: 5.05,
        statusLabel: 'Completed',
        icon: Icons.check_circle_outline_rounded,
        badgeColor: const Color(0xFF147439),
        haloColor: const Color(0xFFD8F0DF),
        cardColor: const Color(0xFFF0F8F2),
        titleColor: const Color(0xFF0E4722),
      ),
    ];
  }

  static const List<_FuelVehicleReport> _vehicleReports = [
    _FuelVehicleReport(
      code: 'VC-105',
      shortType: 'Cargo',
      fullType: 'Cargo Truck',
      driverName: 'Saman Kumara',
      statusLabel: 'Active',
      dotColor: Color(0xFF15A45C),
      badgeBg: Color(0xFFDFF3E5),
      badgeText: Color(0xFF0E5E2F),
      baseDistanceKm: 348,
      baseFuelLitres: 72.50,
      targetMileageKmL: 4.50,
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
      driverName: 'Ruwan Jayawardena',
      statusLabel: 'Offline',
      dotColor: Color(0xFFD18116),
      badgeBg: Color(0xFFFEF0D8),
      badgeText: Color(0xFF9C5E08),
      baseDistanceKm: 182,
      baseFuelLitres: 35.69,
      targetMileageKmL: 4.80,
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
      driverName: 'Kasun Perera',
      statusLabel: 'En Route',
      dotColor: Color(0xFF115D33),
      badgeBg: Color(0xFFE3F4E8),
      badgeText: Color(0xFF0F552C),
      baseDistanceKm: 260,
      baseFuelLitres: 59.09,
      targetMileageKmL: 4.65,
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
      driverName: 'Nimal Bandara',
      statusLabel: 'Active',
      dotColor: Color(0xFF115D33),
      badgeBg: Color(0xFFE3F4E8),
      badgeText: Color(0xFF0F552C),
      baseDistanceKm: 310,
      baseFuelLitres: 67.39,
      targetMileageKmL: 4.40,
      targetPercent: 109,
      deltaPercent: 9,
      cruiseShare: 0.70,
      hillShare: 0.18,
      idleShare: 0.12,
    ),
  ];

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  int get _customRangeDays {
    final start = _dateOnly(_customStartDate);
    final end = _dateOnly(_customEndDate);
    return (end.difference(start).inDays + 1).clamp(1, 365);
  }

  double get _effectiveMultiplier {
    if (_selectedRange != _ReportRange.custom) {
      return _selectedRange.multiplier;
    }
    final days = _customRangeDays;
    return days == 1 ? 1.0 : days * 0.92;
  }

  ({DateTime start, DateTime end}) get _activeDateBounds {
    final now = _dateOnly(DateTime.now());
    return switch (_selectedRange) {
      _ReportRange.today => (start: now, end: now),
      _ReportRange.last7Days => (
          start: now.subtract(const Duration(days: 6)),
          end: now,
        ),
      _ReportRange.thisMonth => (
          start: DateTime(now.year, now.month, 1),
          end: now,
        ),
      _ReportRange.custom => (
          start: _dateOnly(_customStartDate),
          end: _dateOnly(_customEndDate),
        ),
    };
  }

  List<_TimelineEvent> get _filteredEvents {
    final bounds = _activeDateBounds;
    return _allEvents.where((event) {
      final day = _dateOnly(event.timestamp);
      return !day.isBefore(bounds.start) && !day.isAfter(bounds.end);
    }).toList();
  }

  String _formatDate(DateTime date) =>
      '${_monthAbbr[date.month - 1]} ${date.day}, ${date.year}';

  String _formatIsoDate(DateTime date) {
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    return '${date.year}-$mm-$dd';
  }

  String _formatTimestamp(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '${_formatDate(dt)} • $hh:$min';
  }

  String get _activeRangeLabel => _selectedRange == _ReportRange.custom
      ? '${_formatDate(_customStartDate)} – ${_formatDate(_customEndDate)}'
      : _selectedRange.label;

  bool get _isOverallSelected => _selectedVehicleCode == _overallFleetCode;

  _FuelVehicleReport get _selectedVehicle {
    return _vehicleReports.firstWhere(
      (v) => v.code == _selectedVehicleCode,
      orElse: () => _vehicleReports.first,
    );
  }

  /// Dynamic fleet-wide efficiency status badge for Overall mode.
  ({String label, Color bg, Color text, Color dot}) get _overallStatusBadge {
    return switch (_selectedRange) {
      _ReportRange.today => (
          label: 'Optimal',
          bg: const Color(0xFFDFF3E5),
          text: const Color(0xFF0E5E2F),
          dot: const Color(0xFF15A45C),
        ),
      _ReportRange.last7Days => (
          label: 'Optimal',
          bg: const Color(0xFFDFF3E5),
          text: const Color(0xFF0E5E2F),
          dot: const Color(0xFF15A45C),
        ),
      _ReportRange.thisMonth => (
          label: 'Moderate',
          bg: const Color(0xFFFEF0D8),
          text: const Color(0xFF9C5E08),
          dot: const Color(0xFFD18116),
        ),
      _ReportRange.custom => _customRangeDays > 10
          ? (
              label: 'High Usage',
              bg: const Color(0xFFFEE4E2),
              text: const Color(0xFFB42318),
              dot: const Color(0xFFD92D20),
            )
          : (
              label: 'Moderate',
              bg: const Color(0xFFFEF0D8),
              text: const Color(0xFF9C5E08),
              dot: const Color(0xFFD18116),
            ),
    };
  }

  Future<void> _pickCustomStartDate() async {
    HapticFeedback.selectionClick();
    final picked = await showDatePicker(
      context: context,
      initialDate: _customStartDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      helpText: 'Select Start Date',
      builder: _datePickerThemeBuilder,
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
      builder: _datePickerThemeBuilder,
    );
    if (picked != null && mounted) {
      setState(() => _customEndDate = picked);
    }
  }

  Widget _datePickerThemeBuilder(BuildContext context, Widget? child) {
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
  }

  String _escapeCsv(String raw) {
    if (raw.contains(',') || raw.contains('"') || raw.contains('\n')) {
      return '"${raw.replaceAll('"', '""')}"';
    }
    return raw;
  }

  String _buildCsvContent(List<_TimelineEvent> events) {
    final buffer = StringBuffer()
      ..writeln(
        'Date/Time,Vehicle,Event,Location,Distance km,Efficiency km/L,Status',
      );

    for (final event in events) {
      buffer.writeln([
        _escapeCsv(_formatTimestamp(event.timestamp)),
        _escapeCsv(event.vehicleCode),
        _escapeCsv(event.title),
        _escapeCsv(event.location),
        event.distanceKm.toString(),
        event.efficiencyKmL.toStringAsFixed(2),
        _escapeCsv(event.statusLabel),
      ].join(','));
    }

    final bounds = _activeDateBounds;
    final rangeTag = '${_formatIsoDate(bounds.start)} to ${_formatIsoDate(bounds.end)}';
    for (final vehicle in _vehicleReports) {
      final distance = (vehicle.baseDistanceKm * _effectiveMultiplier).round();
      final fuel = vehicle.baseFuelLitres * _effectiveMultiplier;
      final efficiency = distance / fuel;
      buffer.writeln([
        _escapeCsv(rangeTag),
        _escapeCsv(vehicle.code),
        _escapeCsv('Fuel Summary (${vehicle.fullType})'),
        _escapeCsv('Cecilyan Estate Sector'),
        distance.toString(),
        efficiency.toStringAsFixed(2),
        _escapeCsv(vehicle.statusLabel),
      ].join(','));
    }

    return buffer.toString();
  }

  Future<void> _handleExportCsv() async {
    if (_csvState != _CsvExportState.idle) return;
    HapticFeedback.lightImpact();

    setState(() => _csvState = _CsvExportState.exporting);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    final bounds = _activeDateBounds;
    final fileName =
        'cecilgo_report_${_formatIsoDate(bounds.start)}_to_${_formatIsoDate(bounds.end)}.csv';
    final csv = _buildCsvContent(_filteredEvents);
    await exportCsvReport(fileName: fileName, csvContent: csv);
    if (!mounted) return;

    setState(() => _csvState = _CsvExportState.done);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF8FF59E),
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Report exported as CSV ($fileName)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF0A4A25),
          behavior: SnackBarBehavior.floating,
        ),
      );

    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (mounted) {
      setState(() => _csvState = _CsvExportState.idle);
    }
  }

  void _showTripDetailsSheet(_TimelineEvent event) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFC8D5CD),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: event.haloColor,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        event.icon,
                        size: 20,
                        color: event.badgeColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.title,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0E2919),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            event.id,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF5D6A62),
                              fontFeatures: _tabular,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: event.haloColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        event.statusLabel,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: event.badgeColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _surfaceTonal,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _borderSubtle),
                  ),
                  child: Column(
                    children: [
                      _DetailRow(label: 'Vehicle ID', value: event.vehicleCode),
                      const SizedBox(height: 10),
                      _DetailRow(label: 'Driver', value: event.driverName),
                      const SizedBox(height: 10),
                      _DetailRow(label: 'Route', value: event.route),
                      const SizedBox(height: 10),
                      _DetailRow(
                        label: 'Timestamp',
                        value: _formatTimestamp(event.timestamp),
                        tabular: true,
                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        label: 'Distance & Efficiency',
                        value:
                            '${event.distanceKm} km  •  ${event.efficiencyKmL.toStringAsFixed(2)} km/L',
                        tabular: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFuelDetailSheet(_FuelVehicleReport vehicle) {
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
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFC8D5CD),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: vehicle.dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${vehicle.code} • ${vehicle.fullType}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0A4A25),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: vehicle.badgeBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        vehicle.statusLabel,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: vehicle.badgeText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Driver: ${vehicle.driverName}  •  $_activeRangeLabel',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF5D6A62),
                    fontFeatures: _tabular,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _surfaceTonal,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _borderSubtle),
                  ),
                  child: Column(
                    children: [
                      _DetailRow(
                        label: 'Distance Covered',
                        value: '$distance km',
                        tabular: true,
                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        label: 'Fuel Consumed',
                        value: '${fuel.toStringAsFixed(2)} L',
                        tabular: true,
                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        label: 'Average Mileage',
                        value: '$avg km/L (${vehicle.targetPercent}% Target)',
                        tabular: true,
                      ),
                      const SizedBox(height: 12),
                      _ShareBarRow(
                        label: 'Cruise / Haul',
                        share: vehicle.cruiseShare,
                        color: const Color(0xFF115D33),
                      ),
                      const SizedBox(height: 8),
                      _ShareBarRow(
                        label: 'Hill Climb',
                        share: vehicle.hillShare,
                        color: const Color(0xFFD98218),
                      ),
                      const SizedBox(height: 8),
                      _ShareBarRow(
                        label: 'Idle & Station',
                        share: vehicle.idleShare,
                        color: const Color(0xFF7A4608),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        _completeShare(sheetContext, 'Clipboard', summaryText),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0A4A25),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: Text(
                      'Copy Fuel Summary',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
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
    HapticFeedback.lightImpact();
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
                : 'Fuel report ready to share via $platform.',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFF0A4A25),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = 116.0 + MediaQuery.paddingOf(context).bottom;
    final events = _filteredEvents;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(14, 10, 14, bottomPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Header: CecilGo Pin + "Reports and History"
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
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

            // 2. Fluid Sliding Date Filter Tabs (Today | Last 7 Days | This Month | Custom)
            _FluidDateFilterBar(
              selectedRange: _selectedRange,
              onSelected: (range) {
                HapticFeedback.selectionClick();
                setState(() => _selectedRange = range);
              },
            ),

            // 3. Animated Custom Date Range Card
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOutCubic,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                switchInCurve: Curves.easeInOutCubic,
                switchOutCurve: Curves.easeInOutCubic,
                child: _selectedRange == _ReportRange.custom
                    ? Padding(
                        key: const ValueKey('custom-range-card'),
                        padding: const EdgeInsets.only(top: 10),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: _borderSubtle),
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
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE7F3EB),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '$_customRangeDays ${_customRangeDays == 1 ? 'day' : 'days'}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF0E4722),
                                        fontFeatures: _tabular,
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
                      )
                    : const SizedBox.shrink(key: ValueKey('no-custom-range')),
              ),
            ),
            const SizedBox(height: 6),

            // 4. Export CSV Pill Button (48dp touch height, inline spinner -> checkmark)
            Align(
              alignment: Alignment.centerRight,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: _handleExportCsv,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Center(
                      widthFactor: 1.0,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _csvState == _CsvExportState.done
                              ? const Color(0xFF0A4A25)
                              : const Color(0xFFE7F3EB),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: _csvState == _CsvExportState.done
                                ? const Color(0xFF0A4A25)
                                : const Color(0xFFCBE3D1),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              child: switch (_csvState) {
                                _CsvExportState.idle => const Icon(
                                    Icons.file_download_outlined,
                                    key: ValueKey('csv-idle'),
                                    size: 16,
                                    color: Color(0xFF0E4722),
                                  ),
                                _CsvExportState.exporting => const SizedBox(
                                    key: ValueKey('csv-loading'),
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Color(0xFF0E4722),
                                      ),
                                    ),
                                  ),
                                _CsvExportState.done => const Icon(
                                    Icons.check_rounded,
                                    key: ValueKey('csv-done'),
                                    size: 16,
                                    color: Colors.white,
                                  ),
                              },
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _csvState == _CsvExportState.done
                                  ? 'Exported'
                                  : 'Export CSV',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _csvState == _CsvExportState.done
                                    ? Colors.white
                                    : const Color(0xFF0E4722),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),

            // 5. Connected Vertical Timeline Card (flat surface + strict inter-node connector)
            Container(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: _borderSubtle),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final slide = Tween<Offset>(
                    begin: const Offset(0, 0.05),
                    end: Offset.zero,
                  ).animate(animation);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: slide, child: child),
                  );
                },
                child: events.isEmpty
                    ? Padding(
                        key: ValueKey('empty_${_selectedRange.name}'),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.event_busy_rounded,
                              size: 28,
                              color: Color(0xFF7B8C83),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No trips or alerts in $_activeRangeLabel',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF5D6A62),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        key: ValueKey(
                          'timeline_${_selectedRange.name}_${_customStartDate.millisecondsSinceEpoch}_${_customEndDate.millisecondsSinceEpoch}',
                        ),
                        children: [
                          for (var i = 0; i < events.length; i++)
                            _TimelineEventRow(
                              event: events[i],
                              isFirst: i == 0,
                              isLast: i == events.length - 1,
                              onTap: () => _showTripDetailsSheet(events[i]),
                            ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 14),

            // 6. Fuel Consumption, Vehicle Selector & Efficiency Donut Card
            _buildFuelConsumptionCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildFuelConsumptionCard() {
    final isOverall = _isOverallSelected;
    final selected = _selectedVehicle;

    final int distanceKm;
    final double fuelLitres;
    if (isOverall) {
      distanceKm = _vehicleReports.fold<int>(
        0,
        (sum, v) => sum + (v.baseDistanceKm * _effectiveMultiplier).round(),
      );
      fuelLitres = _vehicleReports.fold<double>(
        0,
        (sum, v) => sum + (v.baseFuelLitres * _effectiveMultiplier),
      );
    } else {
      distanceKm = (selected.baseDistanceKm * _effectiveMultiplier).round();
      fuelLitres = selected.baseFuelLitres * _effectiveMultiplier;
    }

    final avgMileage = fuelLitres > 0 ? distanceKm / fuelLitres : 0.0;
    final overallBadge = _overallStatusBadge;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Header Row: FUEL CONSUMPTION + Synced Vehicle/Overall Dropdown Pill + Detail Sheet Icon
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
              PopupMenuButton<String>(
                tooltip: 'Select Active Vehicle or Overall Fleet',
                onSelected: (code) {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedVehicleCode = code);
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: _borderSubtle),
                ),
                color: Colors.white,
                itemBuilder: (context) => [
                  PopupMenuItem<String>(
                    value: _overallFleetCode,
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: overallBadge.dot,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Overall • All Vehicles',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: isOverall
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: const Color(0xFF102418),
                            ),
                          ),
                        ),
                        if (isOverall)
                          const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: Color(0xFF0A4A25),
                          ),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(height: 6),
                  for (final v in _vehicleReports)
                    PopupMenuItem<String>(
                      value: v.code,
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: v.dotColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${v.code} • ${v.shortType}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: !isOverall && v.code == selected.code
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: const Color(0xFF102418),
                              ),
                            ),
                          ),
                          if (!isOverall && v.code == selected.code)
                            const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Color(0xFF0A4A25),
                            ),
                        ],
                      ),
                    ),
                ],
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Center(
                    widthFactor: 1.0,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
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
                              color: isOverall
                                  ? overallBadge.dot
                                  : selected.dotColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isOverall
                                ? 'Overall • Fleet'
                                : '${selected.code} • ${selected.shortType}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.2,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0E4722),
                            ),
                          ),
                          const SizedBox(width: 3),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 16,
                            color: Color(0xFF283A30),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // Expand/External Fuel Details Button (48x48dp touch area)
              Tooltip(
                message: 'Fuel Consumption Details',
                child: InkWell(
                  onTap: () => _showFuelDetailSheet(selected),
                  borderRadius: BorderRadius.circular(999),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF7F1),
                          shape: BoxShape.circle,
                          border: Border.all(color: _borderSubtle),
                        ),
                        child: const Icon(
                          Icons.open_in_new_rounded,
                          size: 15,
                          color: Color(0xFF283A30),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Collapsible & Scrollable Select Active Vehicle Section
          Container(
            padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: _surfaceTonal,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(
                        () => _vehicleListExpanded = !_vehicleListExpanded,
                      );
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 4),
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
                          ),
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: Center(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                transitionBuilder: (child, animation) =>
                                    ScaleTransition(
                                  scale: animation,
                                  child: FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                                ),
                                child: Icon(
                                  _vehicleListExpanded
                                      ? Icons.unfold_less_rounded
                                      : Icons.unfold_more_rounded,
                                  key: ValueKey(_vehicleListExpanded),
                                  size: 18,
                                  color: const Color(0xFF425B4B),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeInOutCubic,
                  alignment: Alignment.topCenter,
                  child: _vehicleListExpanded
                      ? ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 240),
                          child: ScrollbarTheme(
                            data: ScrollbarThemeData(
                              thumbColor: WidgetStatePropertyAll(
                                const Color(0xFF0A4A25)
                                    .withValues(alpha: 0.35),
                              ),
                              thickness: const WidgetStatePropertyAll(4),
                              radius: const Radius.circular(999),
                            ),
                            child: Scrollbar(
                              controller: _vehicleListScrollController,
                              thumbVisibility: true,
                              child: ListView.separated(
                                controller: _vehicleListScrollController,
                                shrinkWrap: true,
                                primary: false,
                                physics: const ClampingScrollPhysics(),
                                padding: const EdgeInsets.only(right: 6),
                                itemCount: _vehicleReports.length + 1,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 4),
                                itemBuilder: (context, index) {
                                  if (index == 0) {
                                    return _OverallFleetSelectRow(
                                      totalVehicles: _vehicleReports.length,
                                      statusLabel: overallBadge.label,
                                      badgeBg: overallBadge.bg,
                                      badgeText: overallBadge.text,
                                      dotColor: overallBadge.dot,
                                      isSelected: isOverall,
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        setState(
                                          () => _selectedVehicleCode =
                                              _overallFleetCode,
                                        );
                                      },
                                    );
                                  }
                                  final v = _vehicleReports[index - 1];
                                  return _ActiveVehicleSelectRow(
                                    vehicle: v,
                                    isSelected:
                                        !isOverall && v.code == selected.code,
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      setState(
                                        () => _selectedVehicleCode = v.code,
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                        )
                      : (isOverall
                          ? _OverallFleetSelectRow(
                              totalVehicles: _vehicleReports.length,
                              statusLabel: overallBadge.label,
                              badgeBg: overallBadge.bg,
                              badgeText: overallBadge.text,
                              dotColor: overallBadge.dot,
                              isSelected: true,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _vehicleListExpanded = true);
                              },
                            )
                          : _ActiveVehicleSelectRow(
                              vehicle: selected,
                              isSelected: true,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _vehicleListExpanded = true);
                              },
                            )),
                ),
              ],
            ),
          ),

          // Animated Average Mileage Calculation Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: _surfaceTonal,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _borderSubtle),
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: _effectiveMultiplier),
              duration: const Duration(milliseconds: 340),
              curve: Curves.easeOutCubic,
              builder: (context, animMult, _) {
                final animDist = isOverall
                    ? _vehicleReports.fold<int>(
                        0,
                        (sum, v) => sum + (v.baseDistanceKm * animMult).round(),
                      )
                    : (selected.baseDistanceKm * animMult).round();
                final animFuel = isOverall
                    ? _vehicleReports.fold<double>(
                        0,
                        (sum, v) => sum + (v.baseFuelLitres * animMult),
                      )
                    : selected.baseFuelLitres * animMult;
                final animAvg = animFuel > 0 ? animDist / animFuel : 0.0;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isOverall
                          ? 'FLEET AVERAGE EFFICIENCY'
                          : 'AVERAGE MILEAGE CALCULATION',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9.8,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF4F6458),
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$animDist km  ÷  ${animFuel.toStringAsFixed(2)} L  =',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF4F5D55),
                              fontFeatures: _tabular,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${animAvg.toStringAsFixed(2)} km/L',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0E2919),
                            fontFeatures: _tabular,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          // Consumption Breakdown & Efficiency Section (Overall vs Per-Vehicle)
          Container(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 14),
            decoration: BoxDecoration(
              color: _surfaceTonal,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _borderSubtle),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: isOverall
                  ? _buildOverallConsumptionContent(
                      distanceKm: distanceKm,
                      fuelLitres: fuelLitres,
                      avgMileage: avgMileage,
                      badge: overallBadge,
                    )
                  : _buildPerVehicleConsumptionContent(
                      selected: selected,
                      fuelLitres: fuelLitres,
                      avgMileage: avgMileage,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverallConsumptionContent({
    required int distanceKm,
    required double fuelLitres,
    required double avgMileage,
    required ({String label, Color bg, Color text, Color dot}) badge,
  }) {
    return Column(
      key: ValueKey('overall_${_selectedRange.name}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                'OVERALL FLEET BREAKDOWN',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF425449),
                  letterSpacing: 0.35,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: badge.bg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(radius: 3.2, backgroundColor: badge.dot),
                  const SizedBox(width: 6),
                  Text(
                    badge.label,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.8,
                      fontWeight: FontWeight.w800,
                      color: badge.text,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _FleetMetricTile(
                label: 'TOTAL FUEL',
                value: '${fuelLitres.toStringAsFixed(1)} L',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _FleetMetricTile(
                label: 'DISTANCE',
                value: '$distanceKm km',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _FleetMetricTile(
                label: 'AVG EFF.',
                value: '${avgMileage.toStringAsFixed(2)} km/L',
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (final v in _vehicleReports) ...[
          Builder(
            builder: (context) {
              final vFuel = v.baseFuelLitres * _effectiveMultiplier;
              final share = fuelLitres > 0 ? vFuel / fuelLitres : 0.0;
              return _AnimatedFuelShareBar(
                label: '${v.code} • ${v.shortType}',
                liters: vFuel,
                share: share,
                color: v.dotColor,
              );
            },
          ),
          if (v != _vehicleReports.last) const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildPerVehicleConsumptionContent({
    required _FuelVehicleReport selected,
    required double fuelLitres,
    required double avgMileage,
  }) {
    final categories = <({String label, double share, double liters, Color color})>[
      (
        label: 'Cruise / Haul',
        share: selected.cruiseShare,
        liters: fuelLitres * selected.cruiseShare,
        color: const Color(0xFF0E5A31),
      ),
      (
        label: 'Hill Climb',
        share: selected.hillShare,
        liters: fuelLitres * selected.hillShare,
        color: const Color(0xFFF09A1A),
      ),
      (
        label: 'Idle & Station',
        share: selected.idleShare,
        liters: fuelLitres * selected.idleShare,
        color: const Color(0xFF64748B),
      ),
    ]..sort((a, b) => b.liters.compareTo(a.liters));

    final activeIdx = (_selectedCategoryIndex != null &&
            _selectedCategoryIndex! >= 0 &&
            _selectedCategoryIndex! < categories.length)
        ? _selectedCategoryIndex
        : null;
    final activeCat = activeIdx != null ? categories[activeIdx] : null;
    final totalShare = categories.fold<double>(0, (s, c) => s + c.share);

    const double donutSize = 104.0;
    const double gapAngle = 0.16;

    void handleDonutTap(TapUpDetails details) {
      final center = const Offset(donutSize / 2, donutSize / 2);
      final delta = details.localPosition - center;
      final dist = delta.distance;

      if (dist < 26) {
        if (_selectedCategoryIndex != null) {
          HapticFeedback.selectionClick();
          setState(() => _selectedCategoryIndex = null);
        }
        return;
      }

      if (dist <= donutSize / 2 + 6 && totalShare > 0) {
        // Angle clockwise from 12 o'clock (-pi/2) in [0, 2*pi)
        var angle = math.atan2(delta.dy, delta.dx) + math.pi / 2;
        if (angle < 0) angle += math.pi * 2;

        var cursor = 0.0;
        for (var i = 0; i < categories.length; i++) {
          final sliceSweep = (categories[i].share / totalShare) * math.pi * 2;
          if (angle >= cursor && angle < cursor + sliceSweep) {
            HapticFeedback.selectionClick();
            setState(() {
              _selectedCategoryIndex =
                  _selectedCategoryIndex == i ? null : i;
            });
            return;
          }
          cursor += sliceSweep;
        }
      }
    }

    return Column(
      key: ValueKey('vehicle_${selected.code}_${_selectedRange.name}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'CONSUMPTION BREAKDOWN & EFFICIENCY',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10.4,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF425449),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: handleDonutTap,
              child: SizedBox(
                width: donutSize,
                height: donutSize,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: fuelLitres),
                  duration: const Duration(milliseconds: 340),
                  curve: Curves.easeOutCubic,
                  builder: (context, animFuel, _) {
                    final centerLiters = activeCat != null
                        ? animFuel * activeCat.share
                        : animFuel;
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size(donutSize, donutSize),
                          painter: _FuelDonutPainter(
                            shares: [for (final c in categories) c.share],
                            colors: [for (final c in categories) c.color],
                            selectedIndex: activeIdx,
                            gapAngle: gapAngle,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: Column(
                              key: ValueKey(activeIdx ?? -1),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '${centerLiters.toStringAsFixed(1)} L',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF0E2919),
                                      height: 1.05,
                                      fontFeatures: _tabular,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  activeCat != null
                                      ? '${(activeCat.share * 100).round()}%'
                                      : 'Total fuel',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: activeCat != null
                                        ? activeCat.color
                                        : const Color(0xFF6B7B72),
                                    height: 1.15,
                                    fontFeatures: _tabular,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < categories.length; i++) ...[
                    _FuelLegendRow(
                      label: categories[i].label,
                      liters: categories[i].liters,
                      percent: (categories[i].share * 100).round(),
                      color: categories[i].color,
                      isSelected: activeIdx == i,
                      isDimmed: activeIdx != null && activeIdx != i,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _selectedCategoryIndex =
                              _selectedCategoryIndex == i ? null : i;
                        });
                      },
                    ),
                    if (i != categories.length - 1) const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FluidDateFilterBar extends StatelessWidget {
  const _FluidDateFilterBar({
    required this.selectedRange,
    required this.onSelected,
  });

  final _ReportRange selectedRange;
  final ValueChanged<_ReportRange> onSelected;

  static const List<double> _tabWeights = [0.95, 1.26, 1.22, 1.05];

  @override
  Widget build(BuildContext context) {
    final ranges = _ReportRange.values;
    final activeIdx = ranges.indexOf(selectedRange);
    final totalWeight = _tabWeights.reduce((a, b) => a + b);

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF3EC),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFD2E5D7)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final trackWidth = constraints.maxWidth;
          final unit = trackWidth / totalWeight;
          var activeLeft = 0.0;
          for (var i = 0; i < activeIdx; i++) {
            activeLeft += unit * _tabWeights[i];
          }
          final activeWidth = unit * _tabWeights[activeIdx];

          return Stack(
            children: [
              // Smooth sliding active dark green pill indicator
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                left: activeLeft,
                top: 0,
                bottom: 0,
                width: activeWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A4A25),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < ranges.length; i++)
                    Expanded(
                      flex: (_tabWeights[i] * 100).round(),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onSelected(ranges[i]),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (ranges[i] == _ReportRange.custom) ...[
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      size: 12,
                                      color: i == activeIdx
                                          ? Colors.white
                                          : const Color(0xFF3E4F45),
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  AnimatedDefaultTextStyle(
                                    duration: const Duration(milliseconds: 220),
                                    curve: Curves.easeOutCubic,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.4,
                                      fontWeight: FontWeight.w700,
                                      color: i == activeIdx
                                          ? Colors.white
                                          : const Color(0xFF233229),
                                    ),
                                    child: Text(ranges[i].label),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OverallFleetSelectRow extends StatelessWidget {
  const _OverallFleetSelectRow({
    required this.totalVehicles,
    required this.statusLabel,
    required this.badgeBg,
    required this.badgeText,
    required this.dotColor,
    required this.isSelected,
    required this.onTap,
  });

  final int totalVehicles;
  final String statusLabel;
  final Color badgeBg;
  final Color badgeText;
  final Color dotColor;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF9AC9AA)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overall • All Vehicles ($totalVehicles)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.8,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF102418),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'Combined fleet fuel & mileage summary',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  statusLabel,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.2,
                    fontWeight: FontWeight.w700,
                    color: badgeText,
                  ),
                ),
              ),
              AnimatedOpacity(
                opacity: isSelected ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 180),
                child: AnimatedScale(
                  scale: isSelected ? 1.0 : 0.5,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutBack,
                  child: Padding(
                    padding: EdgeInsets.only(left: isSelected ? 6 : 0),
                    child: isSelected
                        ? const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: Color(0xFF115D33),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FleetMetricTile extends StatelessWidget {
  const _FleetMetricTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDCEADF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 9.2,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF5D7065),
              letterSpacing: 0.35,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0E2919),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedFuelShareBar extends StatelessWidget {
  const _AnimatedFuelShareBar({
    required this.label,
    required this.liters,
    required this.share,
    required this.color,
  });

  final String label;
  final double liters;
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final pct = (share * 100).round();
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: share.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (context, animShare, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.4,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF283A30),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${liters.toStringAsFixed(1)} L ($pct%)',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.8,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF102418),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: animShare,
                minHeight: 6,
                backgroundColor: const Color(0xFFE3EEE7),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TimelineEventRow extends StatelessWidget {
  const _TimelineEventRow({
    required this.event,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
  });

  final _TimelineEvent event;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Dynamic vertical connector line strictly between nodes
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: 2,
                    color: isFirst
                        ? Colors.transparent
                        : const Color(0xFFD5E6DA),
                  ),
                ),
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
                Expanded(
                  child: Container(
                    width: 2,
                    color: isLast
                        ? Colors.transparent
                        : const Color(0xFFD5E6DA),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Tappable flat tonal event card
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: Material(
                color: event.cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: event.haloColor.withValues(alpha: 0.9),
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                event.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14.2,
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
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: Color(0xFF7B8C83),
                        ),
                      ],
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
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF9AC9AA)
                  : Colors.transparent,
            ),
          ),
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
                        fontFeatures: const [FontFeature.tabularFigures()],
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
              AnimatedOpacity(
                opacity: isSelected ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 180),
                child: AnimatedScale(
                  scale: isSelected ? 1.0 : 0.5,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutBack,
                  child: Padding(
                    padding: EdgeInsets.only(left: isSelected ? 6 : 0),
                    child: isSelected
                        ? const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: Color(0xFF115D33),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FuelLegendRow extends StatelessWidget {
  const _FuelLegendRow({
    required this.label,
    required this.liters,
    required this.percent,
    required this.color,
    required this.isSelected,
    required this.isDimmed,
    required this.onTap,
  });

  final String label;
  final double liters;
  final int percent;
  final Color color;
  final bool isSelected;
  final bool isDimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: isDimmed ? 0.42 : 1.0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? color.withValues(alpha: 0.45)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: const Color(0xFF1A2B21),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '${liters.toStringAsFixed(1)} L',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.2,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF102418),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 30,
                  child: Text(
                    '$percent%',
                    textAlign: TextAlign.right,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF6B7B72),
                      fontFeatures: const [FontFeature.tabularFigures()],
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

class _FuelDonutPainter extends CustomPainter {
  const _FuelDonutPainter({
    required this.shares,
    required this.colors,
    this.selectedIndex,
    this.gapAngle = 0.16,
  });

  final List<double> shares;
  final List<Color> colors;
  final int? selectedIndex;
  final double gapAngle;

  @override
  void paint(Canvas canvas, Size size) {
    const baseStroke = 8.5;
    const selectedStroke = 11.5;
    final rect = Rect.fromLTWH(
      selectedStroke / 2,
      selectedStroke / 2,
      size.width - selectedStroke,
      size.height - selectedStroke,
    );

    final total = shares.fold<double>(0, (sum, s) => sum + s);
    if (total <= 0) return;

    var startAngle = -math.pi / 2;
    for (var i = 0; i < shares.length; i++) {
      final rawSweep = (shares[i] / total) * math.pi * 2;
      final sweep = math.max(0.05, rawSweep - gapAngle);
      final isSelected = selectedIndex == i;
      final isDimmed = selectedIndex != null && !isSelected;

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? selectedStroke : baseStroke
        ..strokeCap = StrokeCap.round
        ..color = isDimmed
            ? colors[i].withValues(alpha: 0.25)
            : colors[i];

      canvas.drawArc(
        rect,
        startAngle + (gapAngle / 2),
        sweep,
        false,
        paint,
      );
      startAngle += rawSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _FuelDonutPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.gapAngle != gapAngle ||
        oldDelegate.shares.length != shares.length ||
        !_listEquals(oldDelegate.shares, shares);
  }

  static bool _listEquals(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if ((a[i] - b[i]).abs() > 0.0001) return false;
    }
    return true;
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
        const SizedBox(height: 4),
        Material(
          color: const Color(0xFFF6FAF7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFD6E7DC)),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                          fontFeatures: const [FontFeature.tabularFigures()],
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
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.tabular = false,
  });

  final String label;
  final String value;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF5D6A62),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF102418),
              fontFeatures:
                  tabular ? const [FontFeature.tabularFigures()] : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _ShareBarRow extends StatelessWidget {
  const _ShareBarRow({
    required this.label,
    required this.share,
    required this.color,
  });

  final String label;
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final percent = (share * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF283A30),
                ),
              ),
            ),
            Text(
              '$percent%',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF102418),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: share.clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: const Color(0xFFE3EEE7),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
