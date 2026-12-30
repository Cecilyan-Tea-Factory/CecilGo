/// M3: Model representing managed users (Estate Manager, Admin) and Drivers.
class ManagedUserModel {
  const ManagedUserModel({
    required this.id,
    required this.fullName,
    required this.role,
    required this.mobileNumber,
    this.email = '',
    this.uniqueUserId = '',
    this.status = 'Active',
  });

  final String id;
  final String fullName;
  final String role;
  final String mobileNumber;
  final String email;
  final String uniqueUserId;
  final String status;

  factory ManagedUserModel.fromJson(Map<String, dynamic> json) {
    return ManagedUserModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      role: (json['role'] ?? 'driver').toString(),
      mobileNumber: (json['mobileNumber'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      uniqueUserId: (json['uniqueUserId'] ?? '').toString(),
      status: (json['status'] ?? 'Active').toString(),
    );
  }
}
