import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/network/api_endpoints.dart';
import '../../../core/payment/money_date_formatter.dart';
import '../models/vehicle.dart';
import 'vehicles_repository.dart';

class ApiVehiclesRepository implements VehiclesRepository {
  static const _timeout = Duration(seconds: 15);
  static const _networkErrorMessage = "Помилка з'єднання. Спробуйте ще раз";
  static const _unauthorizedMessage =
      'Сесія завершилася. Увійдіть у додаток повторно';
  static const _notFoundMessage = 'Запис не знайдено';
  static const _badRequestPostMessage =
      'Некоректний номер авто або досягнуто ліміт (макс. 10 авто)';
  static const _conflictPostMessage = 'Авто з таким номером вже додано';

  final http.Client _client;
  final bool _ownsClient;
  final Future<String?> Function()? tokenProvider;

  ApiVehiclesRepository({
    http.Client? client,
    this.tokenProvider,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null;

  Future<Map<String, String>> _headers() async {
    final token = await tokenProvider?.call();
    return {
      'Content-Type': 'application/json; charset=utf-8',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  VehiclesException _mapHttpError(http.Response res, {required bool isPost}) {
    final raw = extractBackendErrorFromBytes(res.bodyBytes);
    debugPrint('Vehicles API error (${res.statusCode}): $raw');

    final String message;
    switch (res.statusCode) {
      case 400:
        message = isPost ? _badRequestPostMessage : _networkErrorMessage;
      case 401:
        message = _unauthorizedMessage;
      case 404:
        message = _notFoundMessage;
      case 409:
        message = isPost ? _conflictPostMessage : _networkErrorMessage;
      default:
        message = _networkErrorMessage;
    }

    return VehiclesException(
      message,
      statusCode: res.statusCode,
      rawMessage: raw,
    );
  }

  @override
  Future<List<Vehicle>> getVehicles() async {
    try {
      final res = await _client
          .get(ApiEndpoints.userVehicles, headers: await _headers())
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, isPost: false);
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! List) {
        throw const FormatException('Vehicles API: expected a JSON list');
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Vehicle.fromJson)
          .toList();
    } on VehiclesException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiVehiclesRepository.getVehicles timeout: $e');
      throw const VehiclesException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiVehiclesRepository.getVehicles socket error: $e');
      throw const VehiclesException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiVehiclesRepository.getVehicles client error: $e');
      throw const VehiclesException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiVehiclesRepository.getVehicles error: $e');
      throw const VehiclesException(_networkErrorMessage);
    }
  }

  @override
  Future<Vehicle> addVehicle({
    required String licensePlate,
    String? label,
  }) async {
    final trimmedPlate = licensePlate.trim();
    final trimmedLabel = label?.trim();
    final body = jsonEncode({
      'licensePlate': trimmedPlate,
      'label': (trimmedLabel != null && trimmedLabel.isNotEmpty)
          ? trimmedLabel
          : null,
    });

    try {
      final res = await _client
          .post(
            ApiEndpoints.userVehicles,
            headers: await _headers(),
            body: body,
          )
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, isPost: true);
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Vehicles API: expected a JSON object');
      }

      return Vehicle.fromJson(decoded);
    } on VehiclesException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiVehiclesRepository.addVehicle timeout: $e');
      throw const VehiclesException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiVehiclesRepository.addVehicle socket error: $e');
      throw const VehiclesException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiVehiclesRepository.addVehicle client error: $e');
      throw const VehiclesException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiVehiclesRepository.addVehicle error: $e');
      throw const VehiclesException(_networkErrorMessage);
    }
  }

  @override
  Future<void> deleteVehicle(String vehicleId) async {
    try {
      final res = await _client
          .delete(
            ApiEndpoints.userVehicleById(vehicleId),
            headers: await _headers(),
          )
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, isPost: false);
      }
    } on VehiclesException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiVehiclesRepository.deleteVehicle timeout: $e');
      throw const VehiclesException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiVehiclesRepository.deleteVehicle socket error: $e');
      throw const VehiclesException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiVehiclesRepository.deleteVehicle client error: $e');
      throw const VehiclesException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiVehiclesRepository.deleteVehicle error: $e');
      throw const VehiclesException(_networkErrorMessage);
    }
  }

  @override
  void dispose() {
    if (_ownsClient) _client.close();
  }
}
