import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/live_location_model.dart';
import 'token_storage.dart';

/// M5: Service for fetching live vehicle GPS positions.
class TrackingService {
  TrackingService({http.Client? client, TokenStorage? tokenStorage})
      : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage ?? TokenStorage();

  final http.Client _client;
  final TokenStorage _tokenStorage;

  Future<List<LiveLocationModel>> fetchLiveLocations() async {
    final token = await _tokenStorage.getAccessToken();
    final response = await _client
        .get(
          Uri.parse('${ApiConfig.baseUrl}/tracking/live'),
          headers: {
            'Content-Type': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          },
        )
        .timeout(ApiConfig.requestTimeout);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final list = (decoded['data'] as List<dynamic>? ?? []);
    return list
        .map((e) => LiveLocationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
