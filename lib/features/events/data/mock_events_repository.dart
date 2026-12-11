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

    final all = List.generate(
      5,
      (i) => Event(
        id: '$i',
        title: 'Леополіс',
        venue: 'Національний драматичний театр імені Марії Заньковецької',
        dateRange: '02 - 30 грудня 2026',
        description:
            'Ця вистава — подарунок від нашого театру Львову і людям, які тут '
            'живуть, з нагоди 770-річного ювілею. У кожного, хто живе в ньому, '
            'є пам’ять про прекрасний Львів, яким він колись був: про свою '
            'молодість, власні та чужі рефлексії.',
      ),
    );

    final q = query?.trim().toLowerCase();
    if (q == null || q.isEmpty) return all;
    return all.where((e) => e.title.toLowerCase().contains(q)).toList();
  }

  @override
  Future<void> setSaved(String eventId, bool saved) async {}

  @override
  void dispose() {}
}
