class Event {
  final String id;
  final String title;
  final String venue;
  final String dateRange;
  final String description;
  final String? imageUrl;
  final String? location;
  final num price;
  final bool isSaved;

  const Event({
    required this.id,
    required this.title,
    required this.venue,
    required this.dateRange,
    required this.description,
    this.imageUrl,
    this.location,
    this.price = 0,
    this.isSaved = false,
  });

  Event copyWith({bool? isSaved}) => Event(
    id: id,
    title: title,
    venue: venue,
    dateRange: dateRange,
    description: description,
    imageUrl: imageUrl,
    location: location,
    price: price,
    isSaved: isSaved ?? this.isSaved,
  );
}
