import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/report_model.dart';
import 'token_storage.dart';

/// M6/M7: Service for fetching route history and fuel analytics reports.
class ReportService {
  ReportService({http.Client? client, TokenStorage? tokenStorage})
      : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage ?? TokenStorage();

  final http.Client _client;
  final TokenStorage _tokenStorage;

  Future<List<TripReportModel>> fetchRouteHistory({String? vehicle}) async {
    final token = await _tokenStorage.getAccessToken();
    final uri = Uri.parse('${ApiConfig.baseUrl}/reports/history').replace(
      queryParameters: {
        if (vehicle != null && vehicle.isNotEmpty) 'vehicle': vehicle,
      },
    );

    final response = await _client
        .get(
          uri,
          headers: {
            'Content-Type': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          },
        )
        .timeout(ApiConfig.requestTimeout);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final list = (decoded['data'] as List<dynamic>? ?? []);
    return list
        .map((e) => TripReportModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
