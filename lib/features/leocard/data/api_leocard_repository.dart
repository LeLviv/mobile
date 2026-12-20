import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/network/api_endpoints.dart';
import '../../../core/payment/money_date_formatter.dart';
import '../models/leocard.dart';
import '../models/leocard_topup_result.dart';
import 'leocard_repository.dart';

enum _LeocardEndpointContext { general, addCard, topup }

class ApiLeocardRepository implements LeocardRepository {
  static const _timeout = Duration(seconds: 15);
  static const _networkErrorMessage = "Помилка з'єднання. Спробуйте ще раз";
  static const _unauthorizedMessage =
      'Сесія завершилася. Увійдіть у додаток повторно';
  static const _notFoundMessage = 'Запис не знайдено';
  static const _badRequestAddCardMessage =
      'Номер картки має містити 8–19 цифр або досягнуто ліміт (макс. 5 карток)';
  static const _badRequestTopupMessage =
      'Сума поповнення має бути від 1 до 10 000 грн';
  static const _conflictAddCardMessage = 'Картку з таким номером вже додано';

  final http.Client _client;
  final bool _ownsClient;
  final Future<String?> Function()? tokenProvider;

  ApiLeocardRepository({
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

  LeocardException _mapHttpError(
    http.Response res, {
    required _LeocardEndpointContext context,
  }) {
    final raw = extractBackendErrorFromBytes(res.bodyBytes);
    debugPrint('LeoCard API error (${res.statusCode}): $raw');

    final String message;
    switch (res.statusCode) {
      case 400:
        switch (context) {
          case _LeocardEndpointContext.addCard:
            message = _badRequestAddCardMessage;
          case _LeocardEndpointContext.topup:
            message = _badRequestTopupMessage;
          case _LeocardEndpointContext.general:
            message = _networkErrorMessage;
        }
      case 401:
        message = _unauthorizedMessage;
      case 404:
        message = _notFoundMessage;
      case 409:
        message = context == _LeocardEndpointContext.addCard
            ? _conflictAddCardMessage
            : _networkErrorMessage;
      default:
        message = _networkErrorMessage;
    }

    return LeocardException(
      message,
      statusCode: res.statusCode,
      rawMessage: raw,
    );
  }

  @override
  Future<List<Leocard>> getCards() async {
    try {
      final res = await _client
          .get(ApiEndpoints.leocards, headers: await _headers())
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, context: _LeocardEndpointContext.general);
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! List) {
        throw const FormatException('LeoCard API: expected a JSON list');
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Leocard.fromJson)
          .toList();
    } on LeocardException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiLeocardRepository.getCards timeout: $e');
      throw const LeocardException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiLeocardRepository.getCards socket error: $e');
      throw const LeocardException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiLeocardRepository.getCards client error: $e');
      throw const LeocardException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiLeocardRepository.getCards error: $e');
      throw const LeocardException(_networkErrorMessage);
    }
  }

  @override
  Future<Leocard> addCard({
    required String cardNumber,
    String? label,
  }) async {
    final trimmedCardNumber = cardNumber.trim();
    final trimmedLabel = label?.trim();
    final body = jsonEncode({
      'cardNumber': trimmedCardNumber,
      'label': (trimmedLabel != null && trimmedLabel.isNotEmpty)
          ? trimmedLabel
          : null,
    });

    try {
      final res = await _client
          .post(
            ApiEndpoints.leocards,
            headers: await _headers(),
            body: body,
          )
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, context: _LeocardEndpointContext.addCard);
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('LeoCard API: expected a JSON object');
      }

      return Leocard.fromJson(decoded);
    } on LeocardException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiLeocardRepository.addCard timeout: $e');
      throw const LeocardException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiLeocardRepository.addCard socket error: $e');
      throw const LeocardException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiLeocardRepository.addCard client error: $e');
      throw const LeocardException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiLeocardRepository.addCard error: $e');
      throw const LeocardException(_networkErrorMessage);
    }
  }

  @override
  Future<void> deleteCard(String cardId) async {
    try {
      final res = await _client
          .delete(
            ApiEndpoints.leocardById(cardId),
            headers: await _headers(),
          )
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, context: _LeocardEndpointContext.general);
      }
    } on LeocardException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiLeocardRepository.deleteCard timeout: $e');
      throw const LeocardException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiLeocardRepository.deleteCard socket error: $e');
      throw const LeocardException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiLeocardRepository.deleteCard client error: $e');
      throw const LeocardException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiLeocardRepository.deleteCard error: $e');
      throw const LeocardException(_networkErrorMessage);
    }
  }

  @override
  Future<LeocardTopupResult> createTopup({
    required String cardId,
    required int amountKopiyok,
  }) async {
    final body = jsonEncode({'amountKopiyok': amountKopiyok});

    try {
      final res = await _client
          .post(
            ApiEndpoints.leocardTopups(cardId),
            headers: await _headers(),
            body: body,
          )
          .timeout(_timeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw _mapHttpError(res, context: _LeocardEndpointContext.topup);
      }

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('LeoCard API: expected a JSON object');
      }

      return LeocardTopupResult.fromJson(decoded);
    } on LeocardException {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('ApiLeocardRepository.createTopup timeout: $e');
      throw const LeocardException(_networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('ApiLeocardRepository.createTopup socket error: $e');
      throw const LeocardException(_networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('ApiLeocardRepository.createTopup client error: $e');
      throw const LeocardException(_networkErrorMessage);
    } catch (e) {
      debugPrint('ApiLeocardRepository.createTopup error: $e');
      throw const LeocardException(_networkErrorMessage);
    }
  }

  @override
  void dispose() {
    if (_ownsClient) _client.close();
  }
}
