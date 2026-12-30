/// M6/M7: Model for trip history & fuel consumption reports.
class TripReportModel {
  const TripReportModel({
    required this.id,
    required this.vehicleRegistration,
    required this.driverName,
    required this.distanceKm,
    required this.idleMinutes,
    required this.fuelUsedLitres,
    required this.startTime,
    required this.endTime,
  });

  final String id;
  final String vehicleRegistration;
  final String driverName;
  final double distanceKm;
  final int idleMinutes;
  final double fuelUsedLitres;
  final DateTime startTime;
  final DateTime endTime;

  double get averageKmPerLitre =>
      fuelUsedLitres > 0 ? distanceKm / fuelUsedLitres : 0;

  factory TripReportModel.fromJson(Map<String, dynamic> json) {
    return TripReportModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      vehicleRegistration: (json['vehicleRegistration'] ?? '').toString(),
      driverName: (json['driverName'] ?? '').toString(),
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0.0,
      idleMinutes: (json['idleMinutes'] as num?)?.toInt() ?? 0,
      fuelUsedLitres: (json['fuelUsedLitres'] as num?)?.toDouble() ?? 0.0,
      startTime: DateTime.tryParse((json['startTime'] ?? '').toString()) ??
          DateTime.now(),
      endTime:
          DateTime.tryParse((json['endTime'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}
