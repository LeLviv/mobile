import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SavedEventsStorage {
  static const _key = 'saved_event_ids';

  final FlutterSecureStorage _storage;

  SavedEventsStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  Future<Set<String>> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final list = jsonDecode(raw);
      if (list is List) return list.map((e) => '$e').toSet();
    } catch (_) {}
    return {};
  }

  Future<void> setSaved(String id, bool saved) async {
    final ids = await read();
    if (saved) {
      ids.add(id);
    } else {
      ids.remove(id);
    }
    await _storage.write(key: _key, value: jsonEncode(ids.toList()));
  }

  Future<void> clear() => _storage.delete(key: _key);
}
