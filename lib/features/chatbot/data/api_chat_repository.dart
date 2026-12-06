import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/chat_message.dart';
import '../models/quick_reply.dart';
import 'chat_repository.dart';

class ApiChatRepository implements ChatRepository {
  static const _timeout = Duration(seconds: 15);

  final String baseUrl;
  final http.Client _client;
  final bool _ownsClient;
  final Future<String?> Function()? tokenProvider;

  ApiChatRepository({
    required this.baseUrl,
    http.Client? client,
    this.tokenProvider,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null;

  Future<Map<String, String>> _headers() async {
    final token = await tokenProvider?.call();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<String> getGreeting() async {
    final res = await _client
        .get(Uri.parse('$baseUrl/chat/greeting'), headers: await _headers())
        .timeout(_timeout);
    _check(res);
    return (jsonDecode(utf8.decode(res.bodyBytes)) as Map)['text'] as String;
  }

  @override
  Future<List<QuickReply>> getQuickReplies() async {
    final res = await _client
        .get(
          Uri.parse('$baseUrl/chat/quick-replies'),
          headers: await _headers(),
        )
        .timeout(_timeout);
    _check(res);
    final list = jsonDecode(utf8.decode(res.bodyBytes)) as List;
    return list
        .map((e) => QuickReply.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ChatMessage> sendMessage({
    required String text,
    required List<ChatMessage> history,
  }) async {
    final res = await _client
        .post(
          Uri.parse('$baseUrl/chat/message'),
          headers: await _headers(),
          body: jsonEncode({
            'text': text,
            'history': history.map((m) => m.toJson()).toList(),
          }),
        )
        .timeout(_timeout);
    _check(res);
    return ChatMessage.fromJson(
      jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>,
    );
  }

  @override
  void dispose() {
    if (_ownsClient) _client.close();
  }

  void _check(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Chat API error: ${res.statusCode}');
    }
  }
}
