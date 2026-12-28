import 'package:flutter/material.dart';

/// Live operational state of a tea collection vehicle.
enum FleetVehicleStatus {
  moving(
    label: 'Moving',
    badgeBg: Color(0xFFD8F7DF),
    badgeText: Color(0xFF0A5C2B),
    dotColor: Color(0xFF19A94B),
  ),
  idling(
    label: 'Idling',
    badgeBg: Color(0xFFFEF3D6),
    badgeText: Color(0xFF8F5B00),
    dotColor: Color(0xFFE5A119),
  ),
  parked(
    label: 'Parked',
    badgeBg: Color(0xFFE7ECE9),
    badgeText: Color(0xFF42524A),
    dotColor: Color(0xFF7B8C83),
  ),
  maintenance(
    label: 'Maintenance',
    badgeBg: Color(0xFFFDE8E8),
    badgeText: Color(0xFFB42318),
    dotColor: Color(0xFFD92626),
  );

  const FleetVehicleStatus({
    required this.label,
    required this.badgeBg,
    required this.badgeText,
    required this.dotColor,
  });

  final String label;
  final Color badgeBg;
  final Color badgeText;
  final Color dotColor;
}

/// Preview vehicle record displayed on the dashboard until M2/M5 APIs connect.
class FleetVehicleSummary {
  const FleetVehicleSummary({
    required this.registrationNumber,
    required this.model,
    required this.driverName,
    required this.driverPhone,
    required this.routeName,
    required this.status,
    required this.speedKmh,
    required this.lastUpdated,
    required this.fuelPercent,
    required this.mapX,
    required this.mapY,
    this.idleMinutes = 0,
  });

  final String registrationNumber;
  final String model;
  final String driverName;
  final String driverPhone;
  final String routeName;
  final FleetVehicleStatus status;
  final int speedKmh;
  final String lastUpdated;
  final int fuelPercent;

  /// Normalized coordinates (0..1) on the preview estate route canvas.
  final double mapX;
  final double mapY;
  final int idleMinutes;
}

enum FleetAlertSeverity {
  critical(
    label: 'Critical',
    bg: Color(0xFFFDE8E8),
    fg: Color(0xFFB42318),
    icon: Icons.warning_amber_rounded,
  ),
  warning(
    label: 'Warning',
    bg: Color(0xFFFEF3D6),
    fg: Color(0xFF8F5B00),
    icon: Icons.timer_outlined,
  ),
  info(
    label: 'Update',
    bg: Color(0xFFDFF4E5),
    fg: Color(0xFF0E5A2C),
    icon: Icons.check_circle_outline_rounded,
  );

  const FleetAlertSeverity({
    required this.label,
    required this.bg,
    required this.fg,
    required this.icon,
  });

  final String label;
  final Color bg;
  final Color fg;
  final IconData icon;
}

/// Operational alert entry displayed in the Alerts tab (M7 preview).
class FleetAlertItem {
  const FleetAlertItem({
    required this.id,
    required this.title,
    required this.description,
    required this.vehicleReg,
    required this.timestamp,
    required this.severity,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String description;
  final String vehicleReg;
  final String timestamp;
  final FleetAlertSeverity severity;
  final bool isRead;

  FleetAlertItem copyWith({bool? isRead}) {
    return FleetAlertItem(
      id: id,
      title: title,
      description: description,
      vehicleReg: vehicleReg,
      timestamp: timestamp,
      severity: severity,
      isRead: isRead ?? this.isRead,
    );
  }
}

/// Sample Cecilyan Tea Factory fleet dataset for the post-login dashboard.
abstract final class CecilGoSampleFleet {
  static const List<FleetVehicleSummary> vehicles = [
    FleetVehicleSummary(
      registrationNumber: 'SG LB-4821',
      model: 'Isuzu ELF Leaf Carrier',
      driverName: 'Nimal Bandara',
      driverPhone: '+94 77 412 8890',
      routeName: 'Kalawana Division -> Factory',
      status: FleetVehicleStatus.moving,
      speedKmh: 38,
      lastUpdated: 'Just now',
      fuelPercent: 78,
      mapX: 0.28,
      mapY: 0.36,
    ),
    FleetVehicleSummary(
      registrationNumber: 'WP NC-7715',
      model: 'Tata LPT 909 Truck',
      driverName: 'Saman Kumara',
      driverPhone: '+94 71 884 2201',
      routeName: 'Rakwana Upper -> Weighbridge',
      status: FleetVehicleStatus.idling,
      speedKmh: 0,
      lastUpdated: '18s ago',
      fuelPercent: 54,
      mapX: 0.68,
      mapY: 0.44,
      idleMinutes: 19,
    ),
    FleetVehicleSummary(
      registrationNumber: 'SG KA-3092',
      model: 'Mitsubishi Canter',
      driverName: 'Kasun Perera',
      driverPhone: '+94 76 551 0934',
      routeName: 'Nivithigala -> Cecilyan Yard',
      status: FleetVehicleStatus.moving,
      speedKmh: 44,
      lastUpdated: '12s ago',
      fuelPercent: 86,
      mapX: 0.52,
      mapY: 0.72,
    ),
    FleetVehicleSummary(
      registrationNumber: 'WP DA-1940',
      model: 'Mahindra Bolero Pickup',
      driverName: 'Ruwan Silva',
      driverPhone: '+94 77 302 6618',
      routeName: 'Factory Dispatch Bay 2',
      status: FleetVehicleStatus.parked,
      speedKmh: 0,
      lastUpdated: '4m ago',
      fuelPercent: 92,
      mapX: 0.78,
      mapY: 0.24,
    ),
    FleetVehicleSummary(
      registrationNumber: 'SG LF-6104',
      model: 'Isuzu NPR Leaf Lorry',
      driverName: 'Unassigned',
      driverPhone: 'Workshop Bay',
      routeName: 'Scheduled Brake Service',
      status: FleetVehicleStatus.maintenance,
      speedKmh: 0,
      lastUpdated: '2h ago',
      fuelPercent: 40,
      mapX: 0.20,
      mapY: 0.76,
    ),
  ];

  static const List<FleetAlertItem> alerts = [
    FleetAlertItem(
      id: 'a1',
      title: 'Excessive Idling Detected',
      description:
          'Ignition ON with 0 km/h for 19 min near Rakwana Upper collection point (threshold: 15 min).',
      vehicleReg: 'WP NC-7715',
      timestamp: '2 mins ago',
      severity: FleetAlertSeverity.warning,
    ),
    FleetAlertItem(
      id: 'a2',
      title: 'Minor Route Deviation',
      description:
          'Vehicle departed 420m from approved Kalawana estate corridor before rejoining main road.',
      vehicleReg: 'SG LB-4821',
      timestamp: '24 mins ago',
      severity: FleetAlertSeverity.critical,
    ),
    FleetAlertItem(
      id: 'a3',
      title: 'Morning Shift Dispatch Active',
      description:
          '3 collection vehicles are transmitting GPS telemetry on 15-second intervals.',
      vehicleReg: 'All Active Fleet',
      timestamp: '1 hour ago',
      severity: FleetAlertSeverity.info,
      isRead: true,
    ),
  ];
}
