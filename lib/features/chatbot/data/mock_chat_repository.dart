import '../models/chat_message.dart';
import '../models/quick_reply.dart';
import 'chat_repository.dart';

class MockChatRepository implements ChatRepository {
  @override
  Future<String> getGreeting() async =>
      'допоможу вам скласти план на день, заповнити форму, '
          'чи розібратися у додатку';

  @override
  Future<List<QuickReply>> getQuickReplies() async => const [
    QuickReply(id: 'weekend', text: 'Куди піти на вихідних?'),
    QuickReply(id: 'form', text: 'Допоможи заповнити форму'),
  ];

  @override
  void dispose() {}

  @override
  Future<ChatMessage> sendMessage({
    required String text,
    required List<ChatMessage> history,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    return const ChatMessage(
      text: 'Це тестова відповідь Лео',
      isUser: false,
    );
  }
}