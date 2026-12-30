/// M4/M5: Live GPS telemetry model for map markers and bottom sheet details.
class LiveLocationModel {
  const LiveLocationModel({
    required this.imei,
    required this.vehicleRegistration,
    required this.latitude,
    required this.longitude,
    required this.speedKmh,
    required this.ignitionOn,
    required this.recordedAt,
  });

  final String imei;
  final String vehicleRegistration;
  final double latitude;
  final double longitude;
  final double speedKmh;
  final bool ignitionOn;
  final DateTime recordedAt;

  factory LiveLocationModel.fromJson(Map<String, dynamic> json) {
    return LiveLocationModel(
      imei: (json['imei'] ?? '').toString(),
      vehicleRegistration: (json['vehicleRegistration'] ?? '').toString(),
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      speedKmh: (json['speedKmh'] as num?)?.toDouble() ?? 0.0,
      ignitionOn: (json['ignitionOn'] as bool?) ?? false,
      recordedAt: DateTime.tryParse((json['recordedAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}
