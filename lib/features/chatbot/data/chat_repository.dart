import '../models/chat_message.dart';
import '../models/quick_reply.dart';

abstract class ChatRepository {
  Future<String> getGreeting();
  Future<List<QuickReply>> getQuickReplies();
  Future<ChatMessage> sendMessage({
    required String text,
    required List<ChatMessage> history,
  });

  void dispose();
}
