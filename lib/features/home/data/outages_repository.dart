import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_endpoints.dart';
import '../../../core/storage/token_storage.dart';
import '../models/outage_models.dart';

class OutagesRepository {
  static const _timeout = Duration(seconds: 15);

  final http.Client _client = http.Client();
  final TokenStorage _tokens = TokenStorage();

  Future<OutageSchedule> fetch() async {
    final token = await _tokens.read();
    final res = await _client
        .get(
          ApiEndpoints.outages,
          headers: {
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        )
        .timeout(_timeout);

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Outages API error: ${res.statusCode}');
    }

    final json = jsonDecode(utf8.decode(res.bodyBytes));
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Outages API: unexpected response');
    }
    return OutageSchedule.fromJson(json);
  }

  void dispose() => _client.close();
}
