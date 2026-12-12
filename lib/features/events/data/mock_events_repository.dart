import '../models/event.dart';
import 'events_repository.dart';

class MockEventsRepository implements EventsRepository {
  @override
  Future<List<Event>> getEvents({
    String? query,
    bool freeOnly = false,
    bool upcomingOnly = false,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    return List.generate(
      5,
      (i) => Event(
        id: '$i',
        title: 'Леополіс',
        venue: 'Національний драматичний театр імені Марії Заньковецької',
        dateRange: '0${2 + i} грудня 2026',
        start: DateTime(2026, 12, 2 + i, 19),
        end: DateTime(2026, 12, 2 + i, 21),
        description:
            'Ця вистава — подарунок від нашого театру Львову і людям, які тут '
            'живуть, з нагоди 770-річного ювілею.',
      ),
    );
  }

  @override
  Future<void> setSaved(String eventId, bool saved) async {}

  @override
  void dispose() {}
}
