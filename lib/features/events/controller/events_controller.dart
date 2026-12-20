import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/events_repository.dart';
import '../models/event.dart';
import '../models/event_topic.dart';
import '../models/events_filter.dart';

class EventsController extends ChangeNotifier {
  static const _debounce = Duration(milliseconds: 300);

  final EventsRepository _repository;
  bool _disposed = false;
  Timer? _timer;

  EventsController(this._repository);

  List<Event> _all = const [];
  String _query = '';
  EventsFilter _filter = const EventsFilter();

  bool isLoading = true;
  bool hasError = false;

  EventsFilter get filter => _filter;

  List<Event> get allEvents => _all;

  List<String> get topics {
    final result = <String>{};
    for (final e in _all) {
      final topic = EventTopics.normalize(e.category);
      if (topic != null) result.add(topic);
    }
    return result.toList()..sort();
  }

  List<Event> get events {
    final q = _query.trim().toLowerCase();
    return _all.where((e) {
      if (!_filter.matches(e)) return false;
      if (q.isEmpty) return true;
      return e.title.toLowerCase().contains(q) ||
          e.venue.toLowerCase().contains(q) ||
          (e.location ?? '').toLowerCase().contains(q);
    }).toList();
  }

  void _safeNotify() {
    if (_disposed) return;
    notifyListeners();
  }

  Future<void> load() async {
    isLoading = true;
    hasError = false;
    _safeNotify();

    try {
      _all = await _repository.getEvents();
    } catch (e, st) {
      debugPrint('EventsController.load failed: $e\n$st');
      hasError = true;
    } finally {
      isLoading = false;
      _safeNotify();
    }
  }

  void setQuery(String query) {
    _timer?.cancel();
    _timer = Timer(_debounce, () {
      _query = query;
      _safeNotify();
    });
  }

  void setFilter(EventsFilter filter) {
    _filter = filter;
    _safeNotify();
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
    _all = [for (final e in _all) e.id == updated.id ? updated : e];
    _safeNotify();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _repository.dispose();
    super.dispose();
  }
}
