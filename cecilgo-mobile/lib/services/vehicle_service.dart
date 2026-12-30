import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/vehicle_model.dart';
import 'token_storage.dart';

/// M2: Service for vehicle CRUD and fuel fill logging.
class VehicleService {
  VehicleService({http.Client? client, TokenStorage? tokenStorage})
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

  Future<List<VehicleModel>> fetchVehicles() async {
    final response = await _client
        .get(
          Uri.parse('${ApiConfig.baseUrl}/vehicles'),
          headers: await _authHeaders(),
        )
        .timeout(ApiConfig.requestTimeout);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final list = (decoded['data'] as List<dynamic>? ?? []);
    return list
        .map((e) => VehicleModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> logFuelFill({
    required String vehicleId,
    required double litresFilled,
    required double costLkr,
    double odometerKm = 0,
  }) async {
    final response = await _client
        .post(
          Uri.parse('${ApiConfig.baseUrl}/vehicles/$vehicleId/fuel-logs'),
          headers: await _authHeaders(),
          body: jsonEncode({
            'litresFilled': litresFilled,
            'costLkr': costLkr,
            'odometerKm': odometerKm,
          }),
        )
        .timeout(ApiConfig.requestTimeout);

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
