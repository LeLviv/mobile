import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/network/api_endpoints.dart';
import '../../../core/payment/money_date_formatter.dart';
import '../models/parking_lot.dart';
import '../models/parking_payment_result.dart';
import '../models/parking_session.dart';
import 'parking_repository.dart';

enum _ParkingEndpoint {
  lots,
  activeSessions,
  history,
  sessionById,
  startSession,
  extendSession,
}

class ApiParkingRepository implements ParkingRepository {
  static const _timeout = Duration(seconds: 15);
  static const _networkErrorMessage = "Помилка з'єднання. Спробуйте ще раз";
  static const _unauthorizedMessage =
      'Сесія завершилася. Увійдіть у додаток повторно';
  static const _notFoundMessage = 'Запис не знайдено';
  static const _badRequestDurationMessage =
      'Тривалість має бути від 15 хв до 24 год';
  static const _conflictStartMessage =
      'Для цього авто вже є активне паркування';
  static const _conflictExtendMessage =
      'Можна продовжити лише активне паркування';

  final http.Client _client;
  final bool _ownsClient;
  final Future<String?> Function()? tokenProvider;

  ApiParkingRepository({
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

  ParkingException _mapHttpError(
    http.Response res, {
    required _ParkingEndpoint endpoint,
  }) {
    final raw = extractBackendErrorFromBytes(res.bodyBytes);
    debugPrint('Parking API error (${res.statusCode}): $raw');

    final String message;
    switch (res.statusCode) {
      case 400:
        message =
            endpoint == _ParkingEndpoint.startSession ||
                endpoint == _ParkingEndpoint.extendSession
            ? _badRequestDurationMessage
            : _networkErrorMessage;
      case 401:
        message = _unauthorizedMessage;
      case 404:
        message = _notFoundMessage;
      case 409:
        if (endpoint == _ParkingEndpoint.startSession) {
          message = _conflictStartMessage;
        } else if (endpoint == _ParkingEndpoint.extendSession) {
          message = _conflictExtendMessage;
        } else {
          message = _networkErrorMessage;
        }
      default:
        message = _networkErrorMessage;
    }

    return ParkingException(
      message,
      statusCode: res.statusCode,
      rawMessage: raw,
    );
  }

  @override
  Future<List<ParkingLot>> getLots({String? search}) async {
    try {
      final res = await _client
          .get(
            ApiEndpoints.parkingLots(search: search),
            headers: await _headers(),
          )
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, endpoint: _ParkingEndpoint.lots);
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! List) {
        throw const FormatException('Parking API: expected a JSON list');
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ParkingLot.fromJson)
          .toList();
    } on ParkingException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiParkingRepository.getLots timeout: $e');
      throw const ParkingException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiParkingRepository.getLots socket error: $e');
      throw const ParkingException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiParkingRepository.getLots client error: $e');
      throw const ParkingException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiParkingRepository.getLots error: $e');
      throw const ParkingException(_networkErrorMessage);
    }
  }

  @override
  Future<List<ParkingSession>> getActiveSessions({String? vehicleId}) async {
    try {
      final res = await _client
          .get(
            ApiEndpoints.parkingActiveSessions(vehicleId: vehicleId),
            headers: await _headers(),
          )
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, endpoint: _ParkingEndpoint.activeSessions);
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! List) {
        throw const FormatException('Parking API: expected a JSON list');
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ParkingSession.fromJson)
          .toList();
    } on ParkingException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiParkingRepository.getActiveSessions timeout: $e');
      throw const ParkingException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiParkingRepository.getActiveSessions socket error: $e');
      throw const ParkingException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiParkingRepository.getActiveSessions client error: $e');
      throw const ParkingException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiParkingRepository.getActiveSessions error: $e');
      throw const ParkingException(_networkErrorMessage);
    }
  }

  @override
  Future<List<ParkingSession>> getHistory() async {
    try {
      final res = await _client
          .get(
            ApiEndpoints.parkingSessionHistory,
            headers: await _headers(),
          )
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, endpoint: _ParkingEndpoint.history);
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! List) {
        throw const FormatException('Parking API: expected a JSON list');
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ParkingSession.fromJson)
          .toList();
    } on ParkingException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiParkingRepository.getHistory timeout: $e');
      throw const ParkingException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiParkingRepository.getHistory socket error: $e');
      throw const ParkingException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiParkingRepository.getHistory client error: $e');
      throw const ParkingException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiParkingRepository.getHistory error: $e');
      throw const ParkingException(_networkErrorMessage);
    }
  }

  @override
  Future<ParkingSession> getSessionById(String sessionId) async {
    try {
      final res = await _client
          .get(
            ApiEndpoints.parkingSessionById(sessionId),
            headers: await _headers(),
          )
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, endpoint: _ParkingEndpoint.sessionById);
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Parking API: expected a JSON object');
      }

      return ParkingSession.fromJson(decoded);
    } on ParkingException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiParkingRepository.getSessionById timeout: $e');
      throw const ParkingException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiParkingRepository.getSessionById socket error: $e');
      throw const ParkingException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiParkingRepository.getSessionById client error: $e');
      throw const ParkingException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiParkingRepository.getSessionById error: $e');
      throw const ParkingException(_networkErrorMessage);
    }
  }

  @override
  Future<ParkingPaymentResult> startSession({
    required String vehicleId,
    required int parkingLotId,
    required int durationMinutes,
  }) async {
    final body = jsonEncode({
      'vehicleId': vehicleId.trim(),
      'parkingLotId': parkingLotId,
      'durationMinutes': durationMinutes,
    });

    try {
      final res = await _client
          .post(
            ApiEndpoints.parkingSessions,
            headers: await _headers(),
            body: body,
          )
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, endpoint: _ParkingEndpoint.startSession);
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Parking API: expected a JSON object');
      }

      return ParkingPaymentResult.fromJson(decoded);
    } on ParkingException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiParkingRepository.startSession timeout: $e');
      throw const ParkingException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiParkingRepository.startSession socket error: $e');
      throw const ParkingException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiParkingRepository.startSession client error: $e');
      throw const ParkingException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiParkingRepository.startSession error: $e');
      throw const ParkingException(_networkErrorMessage);
    }
  }

  @override
  Future<ParkingPaymentResult> extendSession({
    required String sessionId,
    required int additionalMinutes,
  }) async {
    final body = jsonEncode({
      'additionalMinutes': additionalMinutes,
    });

    try {
      final res = await _client
          .post(
            ApiEndpoints.parkingSessionExtend(sessionId),
            headers: await _headers(),
            body: body,
          )
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, endpoint: _ParkingEndpoint.extendSession);
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Parking API: expected a JSON object');
      }

      return ParkingPaymentResult.fromJson(decoded);
    } on ParkingException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiParkingRepository.extendSession timeout: $e');
      throw const ParkingException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiParkingRepository.extendSession socket error: $e');
      throw const ParkingException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiParkingRepository.extendSession client error: $e');
      throw const ParkingException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiParkingRepository.extendSession error: $e');
      throw const ParkingException(_networkErrorMessage);
    }
  }

  @override
  void dispose() {
    if (_ownsClient) _client.close();
  }
}
