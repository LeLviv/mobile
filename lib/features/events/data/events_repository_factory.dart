import '../../../core/storage/token_storage.dart';
import 'api_events_repository.dart';
import 'events_repository.dart';
import 'mock_events_repository.dart';

const bool _useMockEvents = false;

EventsRepository createEventsRepository() {
  if (_useMockEvents) return MockEventsRepository();
  return ApiEventsRepository(tokenProvider: TokenStorage().read);
}
