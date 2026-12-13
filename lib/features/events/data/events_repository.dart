import '../models/event.dart';

abstract class EventsRepository {
  Future<List<Event>> getEvents({
    String? query,
    bool freeOnly = false,
    bool upcomingOnly = false,
  });

  Future<void> setSaved(String eventId, bool saved);

  void dispose();
}
