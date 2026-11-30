import 'api_chat_repository.dart';
import 'chat_repository.dart';
import 'mock_chat_repository.dart';

const bool _useMockChat = true;

ChatRepository createChatRepository() {
  if (_useMockChat) return MockChatRepository();
  return ApiChatRepository(
    baseUrl: 'https://your-backend',
  );
}