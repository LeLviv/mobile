import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_endpoints.dart';
import '../models/chat_message.dart';
import '../models/quick_reply.dart';
import 'chat_defaults.dart';
import 'chat_repository.dart';

class ApiChatRepository implements ChatRepository {
  static const _timeout = Duration(seconds: 30);
  static const maxQueryLength = 500;

  final http.Client _client;
  final bool _ownsClient;
  final Future<String?> Function()? tokenProvider;

  ApiChatRepository({http.Client? client, this.tokenProvider})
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
  Future<String> getGreeting() async => ChatDefaults.greeting;

  @override
  Future<List<QuickReply>> getQuickReplies() async => ChatDefaults.quickReplies;

  @override
  Future<ChatMessage> sendMessage({
    required String text,
    required List<ChatMessage> history,
    DateTime? time,
  }) async {
    final query = text.length > maxQueryLength
        ? text.substring(0, maxQueryLength)
        : text;

    final requestTime = (time ?? DateTime.now()).toIso8601String().substring(
      0,
      16,
    );

    final res = await _client
        .post(
          ApiEndpoints.aiPlan,
          headers: await _headers(),
          body: jsonEncode({'time': requestTime, 'query': query}),
        )
        .timeout(_timeout);

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(
        'Chat API error: ${res.statusCode} ${utf8.decode(res.bodyBytes)}',
      );
    }

    final json = jsonDecode(utf8.decode(res.bodyBytes));
    final reply = json is Map ? json['reply'] : null;
    if (reply is! String || reply.trim().isEmpty) {
      throw const FormatException('Chat API: "reply" is missing or empty');
    }
    return ChatMessage(text: reply.trim(), isUser: false);
  }

  @override
  void dispose() {
    if (_ownsClient) _client.close();
  }
}
