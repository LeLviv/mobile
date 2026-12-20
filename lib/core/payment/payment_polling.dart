import 'package:flutter/foundation.dart';

/// Polls [fetcher] up to [maxAttempts] times with [interval] delay between
/// attempts until [isComplete] returns `true`.
///
/// Transient errors thrown by [fetcher] are caught and logged so polling can
/// continue. Returns the latest successfully fetched value once [isComplete]
/// becomes `true` or after [maxAttempts] have been exhausted, or `null` if
/// every attempt failed.
Future<T?> pollUntil<T>({
  required Future<T> Function() fetcher,
  required bool Function(T) isComplete,
  int maxAttempts = 5,
  Duration interval = const Duration(milliseconds: 1500),
}) async {
  if (maxAttempts <= 0) return null;

  T? latest;
  for (var attempt = 0; attempt < maxAttempts; attempt++) {
    try {
      final result = await fetcher();
      latest = result;
      if (isComplete(result)) {
        return result;
      }
    } catch (e) {
      debugPrint('pollUntil attempt ${attempt + 1}/$maxAttempts failed: $e');
    }

    if (attempt < maxAttempts - 1) {
      await Future<void>.delayed(interval);
    }
  }

  return latest;
}
