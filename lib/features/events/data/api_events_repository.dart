import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_endpoints.dart';
import '../models/event.dart';
import 'event_mapper.dart';
import 'events_repository.dart';

class ApiEventsRepository implements EventsRepository {
  static const _timeout = Duration(seconds: 15);

  final http.Client _client;
  final bool _ownsClient;
  final Future<String?> Function()? tokenProvider;

  ApiEventsRepository({http.Client? client, this.tokenProvider})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  Future<Map<String, String>> _headers() async {
    final token = await tokenProvider?.call();
    return {
      'Content-Type': 'application/json; charset=utf-8',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<List<Event>> getEvents({
    String? query,
    bool freeOnly = false,
    bool upcomingOnly = false,
  }) async {
    final res = await _client
        .get(
          ApiEndpoints.events(freeOnly: freeOnly, upcomingOnly: upcomingOnly),
          headers: await _headers(),
        )
        .timeout(_timeout);

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(
        'Events API error: ${res.statusCode} ${utf8.decode(res.bodyBytes)}',
      );
    }

    final json = jsonDecode(utf8.decode(res.bodyBytes));
    final content = json is Map ? json['content'] : null;
    if (content is! List) {
      throw const FormatException('Events API: "content" is missing');
    }

    final events = content
        .map((e) => EventMapper.fromJson(e as Map<String, dynamic>))
        .toList();

    final q = query?.trim().toLowerCase();
    if (q == null || q.isEmpty) return events;
    return events.where((e) => e.title.toLowerCase().contains(q)).toList();
  }

  @override
  Future<void> setSaved(String eventId, bool saved) async {}

  @override
  void dispose() {
    if (_ownsClient) _client.close();
  }
}
