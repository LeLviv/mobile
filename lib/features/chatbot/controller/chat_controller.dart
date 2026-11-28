import 'package:flutter/foundation.dart';
import '../../../core/constants/app_strings.dart';
import '../data/chat_repository.dart';
import '../models/chat_message.dart';
import '../models/quick_reply.dart';

class ChatController extends ChangeNotifier {
  final ChatRepository _repository;

  ChatController(this._repository);

  String? greeting;
  List<QuickReply> quickReplies = const [];
  final List<ChatMessage> messages = [];
  bool isTyping = false;

  Future<void> init() async {
    try {
      final results = await Future.wait([
        _repository.getGreeting(),
        _repository.getQuickReplies(),
      ]);
      greeting = results[0] as String;
      quickReplies = results[1] as List<QuickReply>;
    } catch (_) {
      greeting = null;
      quickReplies = const [];
    }
    notifyListeners();
  }

  Future<void> send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || isTyping) return;

    final history = List<ChatMessage>.from(messages);
    messages.add(ChatMessage(text: text, isUser: true));
    isTyping = true;
    notifyListeners();

    try {
      final reply = await _repository.sendMessage(text: text, history: history);
      messages.add(reply);
    } catch (_) {
      messages.add(
        const ChatMessage(text: AppStrings.chatError, isUser: false),
      );
    } finally {
      isTyping = false;
      notifyListeners();
    }
  }
}