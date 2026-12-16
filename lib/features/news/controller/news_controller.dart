import 'package:flutter/foundation.dart';

import '../data/news_repository.dart';
import '../models/news_item.dart';

class NewsController extends ChangeNotifier {
  final NewsRepository _repository;
  bool _disposed = false;

  NewsController(this._repository);

  List<NewsItem> items = const [];
  bool isLoading = true;
  bool hasError = false;

  void _safeNotify() {
    if (_disposed) return;
    notifyListeners();
  }

  Future<void> load() async {
    isLoading = true;
    hasError = false;
    _safeNotify();

    try {
      items = await _repository.getNews();
    } catch (e, st) {
      debugPrint('NewsController.load failed: $e\n$st');
      hasError = true;
    } finally {
      isLoading = false;
      _safeNotify();
    }
  }

  Future<void> toggleSaved(NewsItem item) async {
    final saved = !item.isSaved;
    _replace(item.copyWith(isSaved: saved));
    try {
      await _repository.setSaved(item.id, saved);
    } catch (e) {
      debugPrint('NewsController.toggleSaved failed: $e');
      _replace(item);
    }
  }

  void _replace(NewsItem updated) {
    items = [for (final e in items) e.id == updated.id ? updated : e];
    _safeNotify();
  }

  @override
  void dispose() {
    _disposed = true;
    _repository.dispose();
    super.dispose();
  }
}
