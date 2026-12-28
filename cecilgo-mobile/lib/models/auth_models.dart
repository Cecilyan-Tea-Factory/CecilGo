/// Authenticated user profile returned by the CecilGo backend.
class CecilGoUser {
  const CecilGoUser({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.mobile,
    required this.role,
    required this.isActive,
    this.lastLoginAt,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String fullName;
  final String mobile;
  final String role;
  final bool isActive;
  final DateTime? lastLoginAt;
  final DateTime? createdAt;

  factory CecilGoUser.fromJson(Map<String, dynamic> json) {
    return CecilGoUser(
      id: (json['id'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      mobile: (json['mobile'] ?? '').toString(),
      role: (json['role'] ?? 'manager').toString(),
      isActive: json['isActive'] != false,
      lastLoginAt: json['lastLoginAt'] != null
          ? DateTime.tryParse(json['lastLoginAt'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'fullName': fullName,
        'mobile': mobile,
        'role': role,
        'isActive': isActive,
        'lastLoginAt': lastLoginAt?.toIso8601String(),
        'createdAt': createdAt?.toIso8601String(),
      };
}

/// Response returned by `POST /api/auth/register`, `POST /api/auth/login`,
/// and `POST /api/auth/refresh`.
class AuthResponse {
  const AuthResponse({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.message,
  });

  final CecilGoUser user;
  final String accessToken;
  final String refreshToken;
  final String expiresIn;
  final String message;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] as Map<String, dynamic>? ?? const {};
    return AuthResponse(
      user: CecilGoUser.fromJson(userMap),
      accessToken: (json['accessToken'] ?? '').toString(),
      refreshToken: (json['refreshToken'] ?? '').toString(),
      expiresIn: (json['expiresIn'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
    );
  }
}

/// Response returned by `POST /api/auth/forgot-password/send-otp`.
class OtpSendResponse {
  const OtpSendResponse({
    required this.message,
    required this.mobile,
    required this.resendCooldownSeconds,
    required this.expiresInSeconds,
    this.devOtp,
  });

  final String message;
  final String mobile;
  final int resendCooldownSeconds;
  final int expiresInSeconds;
  final String? devOtp;

  factory OtpSendResponse.fromJson(Map<String, dynamic> json) {
    return OtpSendResponse(
      message: (json['message'] ?? '').toString(),
      mobile: (json['mobile'] ?? '').toString(),
      resendCooldownSeconds: (json['resendCooldownSeconds'] as num?)?.toInt() ?? 30,
      expiresInSeconds: (json['expiresInSeconds'] as num?)?.toInt() ?? 300,
      devOtp: json['devOtp']?.toString(),
    );
  }
}

/// Response returned by `POST /api/auth/forgot-password/verify-otp`.
class OtpVerifyResponse {
  const OtpVerifyResponse({
    required this.verified,
    required this.mobile,
    required this.resetToken,
    required this.resetTokenExpiresInSeconds,
    required this.message,
  });

  final bool verified;
  final String mobile;
  final String resetToken;
  final int resetTokenExpiresInSeconds;
  final String message;

  factory OtpVerifyResponse.fromJson(Map<String, dynamic> json) {
    return OtpVerifyResponse(
      verified: json['verified'] == true,
      mobile: (json['mobile'] ?? '').toString(),
      resetToken: (json['resetToken'] ?? '').toString(),
      resetTokenExpiresInSeconds:
          (json['resetTokenExpiresInSeconds'] as num?)?.toInt() ?? 600,
      message: (json['message'] ?? '').toString(),
    );
  }
}

/// Structured exception thrown for backend HTTP errors or connectivity failures.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.code = 'UNKNOWN_ERROR',
    this.details,
  });

  final String message;
  final int? statusCode;
  final String code;
  final dynamic details;

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}
