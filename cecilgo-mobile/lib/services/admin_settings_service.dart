import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/alert_model.dart';
import 'token_storage.dart';

/// M7/M8: Service for fleet alerts and admin system settings.
class AdminSettingsService {
  AdminSettingsService({http.Client? client, TokenStorage? tokenStorage})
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

  Future<List<FleetAlertModel>> fetchAlerts() async {
    final response = await _client
        .get(
          Uri.parse('${ApiConfig.baseUrl}/admin/alerts'),
          headers: await _authHeaders(),
        )
        .timeout(ApiConfig.requestTimeout);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final list = (decoded['data'] as List<dynamic>? ?? []);
    return list
        .map((e) => FleetAlertModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> fetchSettings() async {
    final response = await _client
        .get(
          Uri.parse('${ApiConfig.baseUrl}/admin/settings'),
          headers: await _authHeaders(),
        )
        .timeout(ApiConfig.requestTimeout);

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
