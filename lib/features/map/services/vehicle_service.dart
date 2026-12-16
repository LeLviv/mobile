import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/core/profile/profile_controller.dart';
import 'package:mobile/features/map/models/gtfs_static_status_dto.dart';
import 'package:mobile/features/map/models/route_dto.dart';
import 'package:mobile/features/map/models/route_geometry_dto.dart';
import 'package:mobile/features/map/models/vehicle_feed.dart';

class VehicleService {
  VehicleService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _requestTimeout = Duration(seconds: 10);

  Map<String, String> _buildHeaders() {
    final token = ProfileController.instance.token;
    return <String, String>{
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<VehicleFeed> fetchVehicles() async {
    return _fetchVehicleFeedFromUri(ApiEndpoints.vehicles);
  }

  Future<VehicleFeed> fetchVehiclesBetweenStops({
    required String fromStopId,
    required String toStopId,
    bool requireStopOrder = true,
  }) async {
    return _fetchVehicleFeedFromUri(
      ApiEndpoints.vehiclesBetweenStops(
        fromStopId: fromStopId,
        toStopId: toStopId,
        requireStopOrder: requireStopOrder,
      ),
    );
  }

  Future<VehicleFeed> _fetchVehicleFeedFromUri(Uri uri) async {
    final response = await _client
        .get(uri, headers: _buildHeaders())
        .timeout(_requestTimeout);

    if (response.statusCode != 200) {
      throw VehicleFetchException(
        'Vehicles request failed: ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is List) {
      return VehicleFeed(
        vehicles: [
          for (final item in decoded)
            if (item is Map<String, dynamic>) VehiclePosition.fromJson(item),
        ],
      );
    }
    if (decoded is Map<String, dynamic>) {
      return VehicleFeed.fromJson(decoded);
    }

    throw const VehicleFetchException('Invalid vehicle feed response');
  }

  Future<List<RouteDto>> fetchRoutes() async {
    final response = await _client
        .get(ApiEndpoints.gtfsRoutes, headers: _buildHeaders())
        .timeout(_requestTimeout);

    if (response.statusCode != 200) {
      throw VehicleFetchException(
        'Routes request failed: ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) {
      throw const VehicleFetchException('Invalid routes response');
    }

    return [
      for (final item in decoded)
        if (item is Map<String, dynamic>) RouteDto.fromJson(item),
    ];
  }

  Future<RouteGeometryDto> fetchRouteGeometry(String routeId) async {
    final response = await _client
        .get(ApiEndpoints.gtfsRouteGeometry(routeId), headers: _buildHeaders())
        .timeout(_requestTimeout);

    if (response.statusCode != 200) {
      throw VehicleFetchException(
        'Route geometry request failed ($routeId): ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const VehicleFetchException('Invalid route geometry response');
    }

    return RouteGeometryDto.fromJson(decoded);
  }

  Future<List<StopDto>> fetchStops({
    String? query,
    bool deduplicate = true,
  }) async {
    final response = await _client
        .get(
          ApiEndpoints.gtfsStops(query: query, deduplicate: deduplicate),
          headers: _buildHeaders(),
        )
        .timeout(_requestTimeout);

    if (response.statusCode != 200) {
      throw VehicleFetchException(
        'Stops request failed: ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) {
      throw const VehicleFetchException('Invalid stops response');
    }

    return [
      for (final item in decoded)
        if (item is Map<String, dynamic>) StopDto.fromJson(item),
    ];
  }

  Future<GtfsStaticStatusDto> fetchStaticStatus() async {
    final response = await _client
        .get(ApiEndpoints.gtfsStaticStatus, headers: _buildHeaders())
        .timeout(_requestTimeout);

    if (response.statusCode != 200) {
      throw VehicleFetchException(
        'Static status request failed: ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const VehicleFetchException('Invalid static status response');
    }

    return GtfsStaticStatusDto.fromJson(decoded);
  }
}

class VehicleFetchException implements Exception {
  const VehicleFetchException(this.message);

  final String message;

  @override
  String toString() => message;
}
