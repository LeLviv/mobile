import 'package:flutter/foundation.dart';

import '../data/events_repository.dart';
import '../models/event.dart';

class EventsController extends ChangeNotifier {
  final EventsRepository _repository;
  bool _disposed = false;

  EventsController(this._repository);

  List<Event> events = const [];
  bool isLoading = true;
  bool hasError = false;
  String _query = '';

  void _safeNotify() {
    if (_disposed) return;
    notifyListeners();
  }

  Future<void> load() async {
    isLoading = true;
    hasError = false;
    _safeNotify();

    try {
      events = await _repository.getEvents(query: _query);
    } catch (e, st) {
      debugPrint('EventsController.load failed: $e\n$st');
      hasError = true;
    } finally {
      isLoading = false;
      _safeNotify();
    }
  }

  Future<void> search(String query) {
    _query = query;
    return load();
  }

  Future<void> toggleSaved(Event event) async {
    final saved = !event.isSaved;

    _replace(event.copyWith(isSaved: saved));
    try {
      await _repository.setSaved(event.id, saved);
    } catch (e) {
      debugPrint('EventsController.toggleSaved failed: $e');
      _replace(event);
    }
  }

  void _replace(Event updated) {
    events = [for (final e in events) e.id == updated.id ? updated : e];
    _safeNotify();
  }

  @override
  void dispose() {
    _disposed = true;
    _repository.dispose();
    super.dispose();
  }
}
