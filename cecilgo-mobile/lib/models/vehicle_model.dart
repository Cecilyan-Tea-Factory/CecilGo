/// M2: Data model for factory vehicles and fuel fill entries.
class VehicleModel {
  const VehicleModel({
    required this.id,
    required this.registrationNumber,
    required this.vehicleType,
    required this.status,
    required this.gpsTrackerNo,
    this.assignedDriverName = '',
    this.mileageKmPerLitre = 0,
  });

  final String id;
  final String registrationNumber;
  final String vehicleType;
  final String status;
  final String gpsTrackerNo;
  final String assignedDriverName;
  final double mileageKmPerLitre;

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      registrationNumber: (json['registrationNumber'] ?? '').toString(),
      vehicleType: (json['vehicleType'] ?? 'Cargo Truck').toString(),
      status: (json['status'] ?? 'Active').toString(),
      gpsTrackerNo: (json['gpsTrackerNo'] ?? '').toString(),
      assignedDriverName: (json['assignedDriverName'] ?? '').toString(),
      mileageKmPerLitre:
          (json['mileageKmPerLitre'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
