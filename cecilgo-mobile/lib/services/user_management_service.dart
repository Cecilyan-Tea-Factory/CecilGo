import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'token_storage.dart';

/// M3: Service for Admin user & driver management endpoints.
class UserManagementService {
  UserManagementService({http.Client? client, TokenStorage? tokenStorage})
      : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage ?? TokenStorage();

  final http.Client _client;
  final TokenStorage _tokenStorage;

  Future<Map<String, String>> _authHeaders() async {
    final token = await _tokenStorage.getAccessToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> fetchAllManagedUsers() async {
    final response = await _client
        .get(
          Uri.parse('${ApiConfig.baseUrl}/users'),
          headers: await _authHeaders(),
        )
        .timeout(ApiConfig.requestTimeout);

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> createDriver({
    required String fullName,
    required String mobileNumber,
    String status = 'Active',
  }) async {
    final response = await _client
        .post(
          Uri.parse('${ApiConfig.baseUrl}/users/drivers'),
          headers: await _authHeaders(),
          body: jsonEncode({
            'fullName': fullName,
            'mobileNumber': mobileNumber,
            'status': status,
          }),
        )
        .timeout(ApiConfig.requestTimeout);

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
