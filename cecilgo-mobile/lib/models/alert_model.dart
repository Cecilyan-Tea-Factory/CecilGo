/// M7/M8: Model for fleet alerts (idle, route deviation, overspeed, GPS offline).
class FleetAlertModel {
  const FleetAlertModel({
    required this.id,
    required this.type,
    required this.vehicleRegistration,
    required this.message,
    required this.severity,
    required this.isRead,
    required this.createdAt,
  });

  final String id;
  final String type;
  final String vehicleRegistration;
  final String message;
  final String severity;
  final bool isRead;
  final DateTime createdAt;

  factory FleetAlertModel.fromJson(Map<String, dynamic> json) {
    return FleetAlertModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      type: (json['type'] ?? 'IDLE').toString(),
      vehicleRegistration: (json['vehicleRegistration'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      severity: (json['severity'] ?? 'medium').toString(),
      isRead: (json['isRead'] as bool?) ?? false,
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}
