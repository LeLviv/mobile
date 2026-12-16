import '../models/news_item.dart';

abstract class NewsRepository {
  Future<List<NewsItem>> getNews();

  Future<void> setSaved(String id, bool saved);

  void dispose();
}
