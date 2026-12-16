import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_config.dart';

class TokenStorage {
  static const _authTokenKeyPrefix = 'auth_token';

  final FlutterSecureStorage _storage;
  final String _authTokenKey;

  TokenStorage({FlutterSecureStorage? storage, String? baseUrl})
    : _storage = storage ?? const FlutterSecureStorage(),
      _authTokenKey = _buildKey(baseUrl ?? AppConfig.apiBaseUrl);

  static String _buildKey(String baseUrl) {
    final normalized = baseUrl
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'/+$'), '');
    if (normalized.isEmpty) return _authTokenKeyPrefix;
    final encoded = base64Url
        .encode(utf8.encode(normalized))
        .replaceAll('=', '');
    return '${_authTokenKeyPrefix}_$encoded';
  }

  // --- Auth JWT Tokens ---

  /// Saves the primary JWT access token.
  Future<void> save(String token) =>
      _storage.write(key: _authTokenKey, value: token);

  /// Reads the primary JWT access token.
  Future<String?> read() => _storage.read(key: _authTokenKey);

  /// Deletes the primary JWT access token.
  Future<void> clear() => _storage.delete(key: _authTokenKey);

  /// Checks if a valid auth token is stored.
  Future<bool> hasToken() async {
    final token = await read();
    return token != null && token.isNotEmpty;
  }

  /// Clears all stored tokens.
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  /// Returns `true` when [token] is malformed, lacks `exp`, or is expired.
  static bool isJwtExpired(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return true;
    try {
      final normalized = base64Url.normalize(parts[1]);
      final payload =
          jsonDecode(utf8.decode(base64Url.decode(normalized))) as Object?;
      if (payload is! Map<String, dynamic>) return true;
      final exp = payload['exp'];
      if (exp is! num) return true;
      final expiry = DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000);
      return DateTime.now().isAfter(expiry);
    } catch (_) {
      return true;
    }
  }
}
