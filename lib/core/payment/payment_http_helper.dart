import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'money_date_formatter.dart';

/// Per-endpoint Ukrainian error message overrides for HTTP status codes.
class PaymentHttpErrorConfig {
  final String? badRequestMessage;
  final String? unauthorizedMessage;
  final String? forbiddenMessage;
  final String? notFoundMessage;
  final String? conflictMessage;
  final String? serverErrorMessage;

  const PaymentHttpErrorConfig({
    this.badRequestMessage,
    this.unauthorizedMessage,
    this.forbiddenMessage,
    this.notFoundMessage,
    this.conflictMessage,
    this.serverErrorMessage,
  });
}

/// Shared HTTP client helper for vehicles, LeoCard, fines, and parking APIs.
///
/// Centralizes bearer auth headers, URI query building, request timeouts,
/// UTF-8 JSON decoding, and HTTP status error mapping (`400/401/403/404/409/5xx`).
class PaymentHttpHelper<E extends Exception> {
  static const defaultTimeout = Duration(seconds: 15);
  static const networkErrorMessage = "Помилка з'єднання. Спробуйте ще раз";
  static const unauthorizedErrorMessage =
      'Сесія завершилася. Увійдіть у додаток повторно';
  static const notFoundErrorMessage = 'Запис не знайдено';

  final http.Client _client;
  final bool _ownsClient;
  final Future<String?> Function()? tokenProvider;
  final String apiName;
  final Duration timeout;
  final E Function(String message, {int? statusCode, String? rawMessage})
  exceptionFactory;

  PaymentHttpHelper({
    http.Client? client,
    this.tokenProvider,
    required this.apiName,
    required this.exceptionFactory,
    this.timeout = defaultTimeout,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null;

  /// Builds an API [Uri] from [baseUrl] and [path], attaching trimmed non-empty
  /// [queryParameters] when present.
  static Uri buildUri(
    String baseUrl,
    String path, {
    Map<String, String?>? queryParameters,
  }) {
    final uri = Uri.parse('$baseUrl$path');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }

    final filtered = <String, String>{};
    for (final entry in queryParameters.entries) {
      final trimmed = entry.value?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        filtered[entry.key] = trimmed;
      }
    }

    return filtered.isEmpty ? uri : uri.replace(queryParameters: filtered);
  }

  /// Trims [value] and returns `null` when null or whitespace-only.
  static String? trimmedOrNull(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  /// Builds JSON content-type and optional Bearer authorization headers.
  Future<Map<String, String>> buildHeaders() async {
    final token = await tokenProvider?.call();
    return {
      'Content-Type': 'application/json; charset=utf-8',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Maps a non-2xx [http.Response] into the module's typed exception [E].
  E mapHttpError(
    http.Response response, {
    PaymentHttpErrorConfig errorConfig = const PaymentHttpErrorConfig(),
  }) {
    final raw = extractBackendErrorFromBytes(response.bodyBytes);
    debugPrint('$apiName error (${response.statusCode}): $raw');

    final code = response.statusCode;
    final String message;
    if (code == 400) {
      message = errorConfig.badRequestMessage ?? networkErrorMessage;
    } else if (code == 401) {
      message = errorConfig.unauthorizedMessage ?? unauthorizedErrorMessage;
    } else if (code == 403) {
      message = errorConfig.forbiddenMessage ?? networkErrorMessage;
    } else if (code == 404) {
      message = errorConfig.notFoundMessage ?? notFoundErrorMessage;
    } else if (code == 409) {
      message = errorConfig.conflictMessage ?? networkErrorMessage;
    } else if (code >= 500) {
      message = errorConfig.serverErrorMessage ?? networkErrorMessage;
    } else {
      message = networkErrorMessage;
    }

    return exceptionFactory(message, statusCode: code, rawMessage: raw);
  }

  List<T> decodeJsonList<T>(
    List<int> bodyBytes,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    final decoded = jsonDecode(utf8.decode(bodyBytes));
    if (decoded is! List) {
      throw FormatException('$apiName: expected a JSON list');
    }
    return decoded.whereType<Map<String, dynamic>>().map(fromJson).toList();
  }

  T decodeJsonObject<T>(
    List<int> bodyBytes,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    final decoded = jsonDecode(utf8.decode(bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw FormatException('$apiName: expected a JSON object');
    }
    return fromJson(decoded);
  }

  Future<List<T>> getList<T>(
    Uri uri, {
    required T Function(Map<String, dynamic> json) fromJson,
    required String operation,
    PaymentHttpErrorConfig errorConfig = const PaymentHttpErrorConfig(),
  }) {
    return _send(
      operation: operation,
      errorConfig: errorConfig,
      request: (headers) => _client.get(uri, headers: headers),
      decode: (bytes) => decodeJsonList(bytes, fromJson),
    );
  }

  Future<T> getObject<T>(
    Uri uri, {
    required T Function(Map<String, dynamic> json) fromJson,
    required String operation,
    PaymentHttpErrorConfig errorConfig = const PaymentHttpErrorConfig(),
  }) {
    return _send(
      operation: operation,
      errorConfig: errorConfig,
      request: (headers) => _client.get(uri, headers: headers),
      decode: (bytes) => decodeJsonObject(bytes, fromJson),
    );
  }

  Future<T> postObject<T>(
    Uri uri, {
    required T Function(Map<String, dynamic> json) fromJson,
    required String operation,
    Map<String, dynamic>? body,
    PaymentHttpErrorConfig errorConfig = const PaymentHttpErrorConfig(),
  }) {
    final encodedBody = body == null ? null : jsonEncode(body);
    return _send(
      operation: operation,
      errorConfig: errorConfig,
      request: (headers) =>
          _client.post(uri, headers: headers, body: encodedBody),
      decode: (bytes) => decodeJsonObject(bytes, fromJson),
    );
  }

  Future<void> delete(
    Uri uri, {
    required String operation,
    PaymentHttpErrorConfig errorConfig = const PaymentHttpErrorConfig(),
  }) {
    return _send<void>(
      operation: operation,
      errorConfig: errorConfig,
      request: (headers) => _client.delete(uri, headers: headers),
      decode: (_) {},
    );
  }

  Future<R> _send<R>({
    required String operation,
    required PaymentHttpErrorConfig errorConfig,
    required Future<http.Response> Function(Map<String, String> headers)
    request,
    required R Function(List<int> bodyBytes) decode,
  }) async {
    try {
      final res = await request(await buildHeaders()).timeout(timeout);
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw mapHttpError(res, errorConfig: errorConfig);
      }
      return decode(res.bodyBytes);
    } on E {
      rethrow;
    } on TimeoutException catch (e) {
      debugPrint('$operation timeout: $e');
      throw exceptionFactory(networkErrorMessage);
    } on SocketException catch (e) {
      debugPrint('$operation socket error: $e');
      throw exceptionFactory(networkErrorMessage);
    } on http.ClientException catch (e) {
      debugPrint('$operation client error: $e');
      throw exceptionFactory(networkErrorMessage);
    } catch (e) {
      debugPrint('$operation error: $e');
      throw exceptionFactory(networkErrorMessage);
    }
  }

  void dispose() {
    if (_ownsClient) _client.close();
  }
}
