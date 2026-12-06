import '../../../core/storage/token_storage.dart'; // підправ шлях
import 'api_chat_repository.dart';
import 'chat_repository.dart';
import 'mock_chat_repository.dart';

const bool _useMockChat = false;

ChatRepository createChatRepository() {
  if (_useMockChat) return MockChatRepository();
  final tokenStorage = TokenStorage();
  return ApiChatRepository(tokenProvider: tokenStorage.read);
}
