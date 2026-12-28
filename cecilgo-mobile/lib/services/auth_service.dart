import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/auth_models.dart';
import 'token_storage.dart';

/// Client for CecilGo's `/api/auth` REST endpoints.
class AuthService {
  AuthService({
    http.Client? client,
    TokenStorage? tokenStorage,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage ?? TokenStorage(),
        _baseUrlOverride = baseUrl;

  static final AuthService instance = AuthService();

  final http.Client _client;
  final TokenStorage _tokenStorage;
  final String? _baseUrlOverride;

  String get _baseUrl => _baseUrlOverride ?? ApiConfig.baseUrl;

  TokenStorage get tokenStorage => _tokenStorage;

  /// `POST /api/auth/register`
  Future<AuthResponse> register({
    required String role,
    required String fullName,
    required String mobile,
    required String userId,
    required String password,
  }) async {
    final data = await _postJson('/auth/register', {
      'role': role,
      'fullName': fullName,
      'mobile': mobile,
      'userId': userId,
      'password': password,
    });

    final session = AuthResponse.fromJson(data);
    await _tokenStorage.saveSession(session);
    return session;
  }

  /// `POST /api/auth/login`
  Future<AuthResponse> login({
    required String role,
    required String identifier,
    required String password,
    bool rememberDevice = false,
  }) async {
    final data = await _postJson('/auth/login', {
      'role': role,
      'identifier': identifier,
      'password': password,
      'rememberDevice': rememberDevice,
    });

    final session = AuthResponse.fromJson(data);
    await _tokenStorage.saveSession(session);
    return session;
  }

  /// `POST /api/auth/forgot-password/send-otp`
  Future<OtpSendResponse> sendForgotPasswordOtp({
    required String mobile,
  }) async {
    final data = await _postJson('/auth/forgot-password/send-otp', {
      'mobile': mobile,
    });
    return OtpSendResponse.fromJson(data);
  }

  /// `POST /api/auth/forgot-password/verify-otp`
  Future<OtpVerifyResponse> verifyForgotPasswordOtp({
    required String mobile,
    required String code,
  }) async {
    final data = await _postJson('/auth/forgot-password/verify-otp', {
      'mobile': mobile,
      'code': code,
    });
    return OtpVerifyResponse.fromJson(data);
  }

  /// `POST /api/auth/forgot-password/reset-password`
  Future<String> resetPassword({
    required String mobile,
    required String resetToken,
    required String newPassword,
  }) async {
    final data = await _postJson('/auth/forgot-password/reset-password', {
      'mobile': mobile,
      'resetToken': resetToken,
      'newPassword': newPassword,
    });
    return (data['message'] ?? 'Password reset successfully.').toString();
  }

  /// `GET /api/auth/me`
  Future<CecilGoUser> getProfile() async {
    final token = await _tokenStorage.getAccessToken();
    if (token == null || token.isEmpty) {
      throw const ApiException(
        statusCode: 401,
        code: 'UNAUTHORIZED',
        message: 'Not logged in.',
      );
    }

    final data = await _getJson('/auth/me', bearerToken: token);
    final userMap = data['user'] as Map<String, dynamic>? ?? const {};
    return CecilGoUser.fromJson(userMap);
  }

  /// `POST /api/auth/refresh`
  Future<AuthResponse> refreshSession() async {
    final refreshToken = await _tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const ApiException(
        statusCode: 401,
        code: 'MISSING_REFRESH_TOKEN',
        message: 'No active session found.',
      );
    }

    final data = await _postJson('/auth/refresh', {
      'refreshToken': refreshToken,
    });

    final session = AuthResponse.fromJson(data);
    await _tokenStorage.saveSession(session);
    return session;
  }

  /// `POST /api/auth/logout`
  Future<void> logout({bool allDevices = false}) async {
    final accessToken = await _tokenStorage.getAccessToken();
    final refreshToken = await _tokenStorage.getRefreshToken();
    try {
      if (accessToken != null && accessToken.isNotEmpty) {
        await _postJson(
          '/auth/logout',
          {
            'refreshToken': refreshToken,
            'allDevices': allDevices,
          },
          bearerToken: accessToken,
        );
      }
    } finally {
      await _tokenStorage.clearSession();
    }
  }

  Future<Map<String, dynamic>> _getJson(
    String path, {
    String? bearerToken,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final headers = <String, String>{
      'Accept': 'application/json',
      if (bearerToken != null) 'Authorization': 'Bearer $bearerToken',
    };

    try {
      final response = await _client
          .get(uri, headers: headers)
          .timeout(ApiConfig.requestTimeout);
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException(
        code: 'TIMEOUT',
        message: 'Server took too long to respond. Please check your connection.',
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        code: 'NETWORK_ERROR',
        message: 'Unable to reach CecilGo server at $_baseUrl.',
      );
    }
  }

  Future<Map<String, dynamic>> _postJson(
    String path,
    Map<String, dynamic> body, {
    String? bearerToken,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (bearerToken != null) 'Authorization': 'Bearer $bearerToken',
    };

    try {
      final response = await _client
          .post(uri, headers: headers, body: jsonEncode(body))
          .timeout(ApiConfig.requestTimeout);
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException(
        code: 'TIMEOUT',
        message: 'Server took too long to respond. Please check your connection.',
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        code: 'NETWORK_ERROR',
        message: 'Unable to reach CecilGo server at $_baseUrl.',
      );
    }
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    Map<String, dynamic> decoded = const {};
    if (response.body.isNotEmpty) {
      try {
        final parsed = jsonDecode(response.body);
        if (parsed is Map<String, dynamic>) {
          decoded = parsed;
        }
      } catch (_) {
        // Non-JSON response falls through to error check below.
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    throw ApiException(
      statusCode: response.statusCode,
      code: (decoded['code'] ?? 'HTTP_${response.statusCode}').toString(),
      message: (decoded['message'] ??
              'Request failed (HTTP ${response.statusCode}).')
          .toString(),
      details: decoded['details'],
    );
  }
}
