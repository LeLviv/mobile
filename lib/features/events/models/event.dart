class Event {
  final String id;
  final String title;
  final String venue;
  final String dateRange;
  final DateTime start;
  final DateTime end;
  final String description;
  final String? imageUrl;
  final String? location;
  final String? category;
  final num price;
  final bool isSaved;

  const Event({
    required this.id,
    required this.title,
    required this.venue,
    required this.dateRange,
    required this.start,
    required this.end,
    required this.description,
    this.imageUrl,
    this.location,
    this.category,
    this.price = 0,
    this.isSaved = false,
  });

  Event copyWith({bool? isSaved}) => Event(
    id: id,
    title: title,
    venue: venue,
    dateRange: dateRange,
    start: start,
    end: end,
    description: description,
    imageUrl: imageUrl,
    location: location,
    category: category,
    price: price,
    isSaved: isSaved ?? this.isSaved,
  );
}
