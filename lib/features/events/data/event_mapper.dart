import '../models/event.dart';
import 'event_dates.dart';

class EventMapper {
  static Event fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final start = DateTime.tryParse('${json['eventStart']}');
    if (id == null || title is! String || start == null) {
      throw const FormatException('Event: invalid id, title or eventStart');
    }
    final end = DateTime.tryParse('${json['eventEnd']}') ?? start;
    final thumbnail = json['thumbnailUrl'];

    return Event(
      id: id.toString(),
      title: title,
      venue: (json['host'] as String?) ?? '',
      dateRange: EventDates.range(start, end),
      start: start,
      end: end,
      description: (json['description'] as String?) ?? '',
      location: json['location'] as String?,
      price: (json['price'] as num?) ?? 0,
      imageUrl: thumbnail is String && thumbnail.isNotEmpty ? thumbnail : null,
    );
  }
}
