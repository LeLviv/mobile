import 'dart:convert';

/// Formats an integer amount in kopiyok (100 kopiyok = 1 UAH) into a
/// Ukrainian UAH string (e.g. `4500` -> `"45 грн"`, `4550` -> `"45,50 грн"`).
String formatKopiyok(int kopiyok) {
  final isNegative = kopiyok < 0;
  final absKopiyok = kopiyok.abs();
  final hryvnias = absKopiyok ~/ 100;
  final remainder = absKopiyok % 100;
  final sign = isNegative ? '-' : '';

  if (remainder == 0) {
    return '$sign$hryvnias грн';
  }
  final fraction = remainder.toString().padLeft(2, '0');
  return '$sign$hryvnias,$fraction грн';
}

/// Parses an ISO-8601 UTC timestamp string into the device's local [DateTime].
DateTime parseUtcToLocal(String iso) => DateTime.parse(iso).toLocal();

/// Safely parses a nullable ISO-8601 UTC timestamp string into local [DateTime].
DateTime? tryParseUtcToLocal(String? iso) {
  if (iso == null || iso.trim().isEmpty) return null;
  return DateTime.tryParse(iso)?.toLocal();
}

/// Safely extracts a raw error message from a backend JSON response body
/// following the fallback order: `data['message'] ?? data['detail'] ?? data['error']`,
/// while also handling validation error maps or lists defensively.
String? extractBackendErrorMessage(String responseBody) {
  final trimmed = responseBody.trim();
  if (trimmed.isEmpty) return null;

  try {
    final decoded = jsonDecode(trimmed);
    return _extractFromDecoded(decoded);
  } catch (_) {
    return null;
  }
}

/// Safely decodes [bodyBytes] as UTF-8 and extracts the raw backend error message.
String? extractBackendErrorFromBytes(List<int> bodyBytes) {
  if (bodyBytes.isEmpty) return null;
  return extractBackendErrorMessage(
    utf8.decode(bodyBytes, allowMalformed: true),
  );
}

String? _extractFromDecoded(Object? decoded) {
  if (decoded is String) {
    final value = decoded.trim();
    return value.isEmpty ? null : value;
  }

  if (decoded is Map) {
    final primary = decoded['message'] ?? decoded['detail'] ?? decoded['error'];
    final extractedPrimary = _stringifyErrorValue(primary);
    if (extractedPrimary != null) {
      return extractedPrimary;
    }

    final validation = decoded['errors'] ?? decoded['fieldErrors'];
    final extractedValidation = _stringifyErrorValue(validation);
    if (extractedValidation != null) {
      return extractedValidation;
    }
    return null;
  }

  if (decoded is List) {
    return _stringifyErrorValue(decoded);
  }

  return null;
}

String? _stringifyErrorValue(Object? value) {
  if (value == null) return null;

  if (value is String) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  if (value is List) {
    final parts = <String>[];
    for (final item in value) {
      final text = _stringifyErrorItem(item);
      if (text != null && text.isNotEmpty) {
        parts.add(text);
      }
    }
    return parts.isEmpty ? null : parts.join('; ');
  }

  if (value is Map) {
    final parts = <String>[];
    for (final entry in value.entries) {
      final text = _stringifyErrorItem(entry.value);
      if (text != null && text.isNotEmpty) {
        parts.add(text);
      }
    }
    return parts.isEmpty ? null : parts.join('; ');
  }

  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

String? _stringifyErrorItem(Object? item) {
  if (item == null) return null;
  if (item is String) {
    final trimmed = item.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
  if (item is Map) {
    final candidate =
        item['defaultMessage'] ??
        item['message'] ??
        item['detail'] ??
        item['error'];
    if (candidate is String && candidate.trim().isNotEmpty) {
      return candidate.trim();
    }
  }
  return _stringifyErrorValue(item);
}
