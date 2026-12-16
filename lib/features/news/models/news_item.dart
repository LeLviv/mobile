class NewsItem {
  final String id;
  final String title;
  final String text;
  final String? body;
  final String? imageAsset;
  final String? imageUrl;
  final DateTime? publishedAt;
  final String? author;
  final bool isSaved;

  const NewsItem({
    required this.id,
    required this.title,
    required this.text,
    this.body,
    this.imageAsset,
    this.imageUrl,
    this.publishedAt,
    this.author,
    this.isSaved = false,
  });

  NewsItem copyWith({bool? isSaved}) => NewsItem(
    id: id,
    title: title,
    text: text,
    body: body,
    imageAsset: imageAsset,
    imageUrl: imageUrl,
    publishedAt: publishedAt,
    author: author,
    isSaved: isSaved ?? this.isSaved,
  );
}
