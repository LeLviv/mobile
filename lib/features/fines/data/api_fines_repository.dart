import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/network/api_endpoints.dart';
import '../../../core/payment/money_date_formatter.dart';
import '../models/fine.dart';
import '../models/fine_payment_result.dart';
import 'fines_repository.dart';

enum _FinesEndpoint { myFines, lookup, byId, pay }

class ApiFinesRepository implements FinesRepository {
  static const _timeout = Duration(seconds: 15);
  static const _networkErrorMessage = "Помилка з'єднання. Спробуйте ще раз";
  static const _unauthorizedMessage =
      'Сесія завершилася. Увійдіть у додаток повторно';
  static const _notFoundMessage = 'Запис не знайдено';
  static const _lookupNotFoundMessage = 'Штраф за цим номером не знайдено';
  static const _badRequestLookupMessage = 'Некоректний номер постанови/штрафу';
  static const _conflictPayMessage = 'Цей штраф вже оплачено або скасовано';

  final http.Client _client;
  final bool _ownsClient;
  final Future<String?> Function()? tokenProvider;

  ApiFinesRepository({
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

  FinesException _mapHttpError(
    http.Response res, {
    required _FinesEndpoint endpoint,
  }) {
    final raw = extractBackendErrorFromBytes(res.bodyBytes);
    debugPrint('Fines API error (${res.statusCode}): $raw');

    final String message;
    switch (res.statusCode) {
      case 400:
        message = endpoint == _FinesEndpoint.lookup
            ? _badRequestLookupMessage
            : _networkErrorMessage;
      case 401:
        message = _unauthorizedMessage;
      case 404:
        message = endpoint == _FinesEndpoint.lookup
            ? _lookupNotFoundMessage
            : _notFoundMessage;
      case 409:
        message = endpoint == _FinesEndpoint.pay
            ? _conflictPayMessage
            : _networkErrorMessage;
      default:
        message = _networkErrorMessage;
    }

    return FinesException(
      message,
      statusCode: res.statusCode,
      rawMessage: raw,
    );
  }

  @override
  Future<List<Fine>> getMyFines({
    FineStatus? status,
    FineType? type,
    String? licensePlate,
  }) async {
    try {
      final res = await _client
          .get(
            ApiEndpoints.finesMy(
              status: status?.apiValue,
              type: type?.apiValue,
              licensePlate: licensePlate,
            ),
            headers: await _headers(),
          )
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, endpoint: _FinesEndpoint.myFines);
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! List) {
        throw const FormatException('Fines API: expected a JSON list');
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Fine.fromJson)
          .toList();
    } on FinesException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiFinesRepository.getMyFines timeout: $e');
      throw const FinesException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiFinesRepository.getMyFines socket error: $e');
      throw const FinesException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiFinesRepository.getMyFines client error: $e');
      throw const FinesException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiFinesRepository.getMyFines error: $e');
      throw const FinesException(_networkErrorMessage);
    }
  }

  @override
  Future<Fine> lookupFineByNumber(String fineNumber) async {
    try {
      final res = await _client
          .get(
            ApiEndpoints.finesLookup(fineNumber),
            headers: await _headers(),
          )
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, endpoint: _FinesEndpoint.lookup);
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Fines API: expected a JSON object');
      }

      return Fine.fromJson(decoded);
    } on FinesException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiFinesRepository.lookupFineByNumber timeout: $e');
      throw const FinesException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiFinesRepository.lookupFineByNumber socket error: $e');
      throw const FinesException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiFinesRepository.lookupFineByNumber client error: $e');
      throw const FinesException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiFinesRepository.lookupFineByNumber error: $e');
      throw const FinesException(_networkErrorMessage);
    }
  }

  @override
  Future<Fine> getFineById(String fineId) async {
    try {
      final res = await _client
          .get(
            ApiEndpoints.fineById(fineId),
            headers: await _headers(),
          )
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, endpoint: _FinesEndpoint.byId);
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Fines API: expected a JSON object');
      }

      return Fine.fromJson(decoded);
    } on FinesException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiFinesRepository.getFineById timeout: $e');
      throw const FinesException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiFinesRepository.getFineById socket error: $e');
      throw const FinesException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiFinesRepository.getFineById client error: $e');
      throw const FinesException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiFinesRepository.getFineById error: $e');
      throw const FinesException(_networkErrorMessage);
    }
  }

  @override
  Future<FinePaymentResult> payFine(String fineId) async {
    try {
      final res = await _client
          .post(
            ApiEndpoints.finePay(fineId),
            headers: await _headers(),
          )
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, endpoint: _FinesEndpoint.pay);
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Fines API: expected a JSON object');
      }

      return FinePaymentResult.fromJson(decoded);
    } on FinesException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiFinesRepository.payFine timeout: $e');
      throw const FinesException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiFinesRepository.payFine socket error: $e');
      throw const FinesException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiFinesRepository.payFine client error: $e');
      throw const FinesException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiFinesRepository.payFine error: $e');
      throw const FinesException(_networkErrorMessage);
    }
  }

  @override
  void dispose() {
    if (_ownsClient) _client.close();
  }
}
