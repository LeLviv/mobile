import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/core/profile/profile_controller.dart';
import 'package:mobile/features/map/models/vehicle_feed.dart';

class VehicleService {
  VehicleService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _requestTimeout = Duration(seconds: 10);

  Future<VehicleFeed> fetchVehicles() async {
    final token = ProfileController.instance.token;
    final headers = <String, String>{
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final response = await _client
        .get(ApiEndpoints.vehicles, headers: headers)
        .timeout(_requestTimeout);

    if (response.statusCode != 200) {
      throw VehicleFetchException(
        'Vehicles request failed: ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const VehicleFetchException('Invalid vehicle feed response');
    }

    return VehicleFeed.fromJson(decoded);
  }
}

class VehicleFetchException implements Exception {
  const VehicleFetchException(this.message);

  final String message;

  @override
  String toString() => message;
}
