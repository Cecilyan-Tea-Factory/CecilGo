import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'token_storage.dart';

/// M1: Service for fetching and updating user profile & preferences.
class ProfileService {
  ProfileService({http.Client? client, TokenStorage? tokenStorage})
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

  Future<Map<String, dynamic>> fetchProfile() async {
    final response = await _client
        .get(
          Uri.parse('${ApiConfig.baseUrl}/profile'),
          headers: await _authHeaders(),
        )
        .timeout(ApiConfig.requestTimeout);

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? mobileNumber,
    String? email,
  }) async {
    final response = await _client
        .patch(
          Uri.parse('${ApiConfig.baseUrl}/profile'),
          headers: await _authHeaders(),
          body: jsonEncode({
            if (fullName != null) 'fullName': fullName,
            if (mobileNumber != null) 'mobileNumber': mobileNumber,
            if (email != null) 'email': email,
          }),
        )
        .timeout(ApiConfig.requestTimeout);

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
