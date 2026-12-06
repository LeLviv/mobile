import '../models/chat_message.dart';
import '../models/quick_reply.dart';
import 'chat_defaults.dart';
import 'chat_repository.dart';

class MockChatRepository implements ChatRepository {
  @override
  Future<String> getGreeting() async => ChatDefaults.greeting;

  @override
  Future<List<QuickReply>> getQuickReplies() async => ChatDefaults.quickReplies;

  @override
  Future<ChatMessage> sendMessage({
    required String text,
    required List<ChatMessage> history,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    return const ChatMessage(text: 'Це тестова відповідь Лео', isUser: false);
  }

  @override
  void dispose() {}
}
